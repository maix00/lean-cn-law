#!/usr/bin/env python3
"""Refresh ordered bindings in a generated review snapshot from compiled Lean output.

This does not re-verify unrelated snapshots or alter stored Norms.
"""
import argparse
import json
from pathlib import Path

from formalization_review import LEGAL_ID, ROOT, corpus_articles, unique_span


def covers_quote(source, fresh, paragraphs):
    pinned = next((p["text"] for p in paragraphs if p["number"] == source["paragraph"]), None)
    old_span = unique_span(pinned, source["quotation"]) if pinned else None
    if old_span is None:
        return False
    cursor, end = old_span
    spans = sorted(span for entry in fresh
                   if (span := unique_span(pinned, entry["quotation"])) is not None)
    for left, right in spans:
        if left > cursor:
            break
        cursor = max(cursor, right)
        if cursor >= end:
            return True
    return False


def overlay(snapshot, rows, revision, *, root=ROOT, validity=None):
    prefix = "REVIEW EVIDENCE "
    items = [json.loads(line[len(prefix):]) for line in rows.splitlines() if line.startswith(prefix)]
    models = {m["declaration"]: m for m in items if m["kind"] == "reading"}
    retention_prefix = "REVIEW RETENTION "
    retention = [json.loads(line[len(retention_prefix):]) for line in rows.splitlines()
                 if line.startswith(retention_prefix)]
    if retention:
        replaced_declarations = {r["declaration"] for r in retention}
        snapshot["compiledRetention"] = [r for r in snapshot.get("compiledRetention", [])
                                         if r["declaration"] not in replaced_declarations] + retention
    if validity is not None:
        snapshot["compiledValidity"] = merge_validity(snapshot.get("compiledValidity", []), validity)
        if isinstance(validity, dict):
            snapshot["compiledProvisionValidity"] = merge_validity(
                snapshot.get("compiledProvisionValidity", []), validity.get("provisions", []), provision=True)
    ordered = {}
    for record in items:
        if record["kind"] != "orderedSourceMapping":
            continue
        target = record["target"]
        if target in ordered:
            raise ValueError(f"more than one ordered mapping for {target}")
        if target not in models:
            raise ValueError(f"{target} not exported as a compiled legal binding")
        ordered[target] = record
    from formalization_review import display_readings, review_question, excerpt_question

    def location(source):
        return tuple(source[k] for k in LEGAL_ID)

    def group_location(group):
        return location(group["location"])

    by_location = {group_location(group): group for group in snapshot["groups"]}
    syntax_prefix = "REVIEW SYNTAX "
    syntax = [json.loads(line[len(syntax_prefix):]) for line in rows.splitlines()
              if line.startswith(syntax_prefix)]
    requested = {location(models[name]["source"]) for name in ordered}
    needs_source = {key for key in requested if not by_location.get(key, {}).get("source")}
    articles = corpus_articles(root, {(k[0],k[1]) for k in needs_source}, replay=True) if needs_source else {}
    titles = {g["location"]["law"]:g["lawTitle"] for g in snapshot["groups"] if g.get("lawTitle")}
    for key in sorted(needs_source, key=lambda k: (k[0], k[1], str(k[2]), k[3])):
        if key not in articles:
            raise ValueError(f"No independently verified historical text for {key}")
        if key not in by_location:
            group = dict(location=dict(zip(LEGAL_ID, key)), lawTitle=titles.get(key[0],key[0]),
                         source=articles[key], readings=[], norms=[])
            snapshot["groups"].append(group)
            by_location[key] = group
        else:
            by_location[key]["source"] = articles[key]
    snapshot["groups"].sort(key=lambda g: (g["location"]["law"],
        str(g["location"]["article"]).zfill(6), g["location"]["edition"], g["location"]["suffix"]))

    def syntax_quote(tree):
        if "text" in tree:
            return tree["text"]
        if not tree.get("children"):
            raise ValueError("Empty compiled syntax phrase")
        if "description" in tree and (not isinstance(tree["description"], str) or not tree["description"].strip()):
            raise ValueError("Compiled syntax phrase is missing its source description")
        return "".join(syntax_quote(child) for child in tree["children"])

    syntax_by_group = {}
    for entry in syntax:
        source = entry["source"]
        key = location(source)
        group = by_location.get(key)
        if not group or source["registration"] != "registered":
            raise ValueError(f"Syntax source is not an independently pinned group: {key}")
        paragraphs = group["source"]["paragraphs"]
        text = next((p["text"] for p in paragraphs if p["number"] == source["paragraph"]), None)
        span = unique_span(text, source["quotation"]) if text else None
        if not span or syntax_quote(entry["tree"]) != source["quotation"]:
            raise ValueError(f"Syntax does not reproduce the pinned quotation: {key}")
        compiled = syntax_by_group.setdefault(key, [])
        if any(row["key"] == entry["key"] for row in compiled):
            raise ValueError(f"Duplicate compiled syntax key: {key}, {entry['key']}")
        for ref in entry["fieldUses"]:
            if ref["citing"] != source or not ref["field"]:
                raise ValueError(f"Unbound syntax field reference: {key}")
            target = ref["target"]
            if ref["policy"] == "sameEdition" and any(source[k] != target[k] for k in ("law", "edition")):
                raise ValueError(f"Mismatched same-edition reference: {key}")
        token_offset = 0
        for token in entry.get("tokens", []):
            start, end = token["span"]
            if start != token_offset or not start < end <= len(source["quotation"]):
                raise ValueError(f"Invalid compiled syntax token anchor: {key}")
            if not token.get("roles") or any(
                not isinstance(role.get(field), str) or not role[field]
                for role in token["roles"] for field in ("key", "zh", "en")
            ):
                raise ValueError(f"Invalid compiled syntax role names: {key}")
            token_offset = end
        if "tokens" in entry and token_offset != len(source["quotation"]):
            raise ValueError(f"Compiled syntax token anchors do not cover the exact quotation: {key}")
        compiled.append({**entry, "paragraphSpan": list(span)})
    for key, entries in syntax_by_group.items():
        by_location[key]["syntaxRows"] = entries

    def compiled_syntax_reviews(group, paragraphs):
        records = []
        for row in group.get("syntaxRows", []):
            source = row["source"]
            base = row["paragraphSpan"][0]
            def visit(node, start, path):
                if "text" in node:
                    return start + len(node["text"])
                end = start
                for index, child in enumerate(node["children"]):
                    end = visit(child, end, (*path, index))
                if end - start <= 1 or not node.get("description"):
                    return end
                key = row["key"] + "/" + ".".join(map(str, path))
                node["reviewKey"] = key
                term = source["quotation"][start:end]
                model = node.get("model")
                if model and node.get("examples"):
                    model = {**model, "examples": node["examples"]}
                value = model.get("value") if model else json.dumps(
                    node, ensure_ascii=False, separators=(",", ":"), sort_keys=True)
                type_ = model["type"] if model else "CnLaw.Syntax.Tree"
                anchor = dict(start=base+start, end=base+end, paragraph=source["paragraph"],
                              term=term, mapping=key, values=[value])
                records.append(dict(syntaxNode=True, syntaxModel=model, declaration=key,
                    component={"term": term}, anchors=[anchor], source={**source, "quotation": term},
                    scopeFacets=[{"label": label, "description": text} for label, text in node.get("scope", [])],
                    interpretationLabel=term, type=type_, expectedExpression=value,
                    reviewQuestion=node["description"]))
                return end
            visit(row["tree"], 0, ())
        questions = [q for paragraph in paragraphs if
                     (q := review_question({**group, "readings": records, "norms": []},
                                           paragraph, snapshot["sourceRef"]))]
        # Separate packet identity keeps the existing lexical review history intact.
        for q in questions:
            qid = "syntax-" + q["manifest"]["id"]
            q["manifest"]["id"] = qid
            q["question"]["id"] = qid
        return records, questions

    replaced = set()
    for group in snapshot["groups"]:
        candidates = {name: models[name] for name in ordered
                      if location(models[name]["source"]) == group_location(group)}
        if not candidates:
            continue
        paragraphs = (group["source"] or {}).get("paragraphs", [])
        readings = []
        old_by_name = {old["declaration"]: old for old in group["readings"]}
        for old in group["readings"]:
            target = old["declaration"]
            siblings = [r["source"] for name, r in candidates.items()
                        if r["module"] == old["module"] and
                        r["source"]["paragraph"] == old["source"]["paragraph"]]
            if target in candidates or (siblings and covers_quote(old["source"], siblings, paragraphs)):
                continue
            readings.append(old)
        for target, fresh in candidates.items():
            old = old_by_name.get(target)
            if old and old["source"] != fresh["source"]:
                raise ValueError(f"changed source identity for {target}")
            if target in replaced:
                raise ValueError(f"multiple snapshot groups for {target}")
            binding = {**(old or {}), **fresh, "mappings": [ordered[target]], "modelRevision": revision}
            for k in ("anchors", "modelReview", "fieldProvenance"):
                binding.pop(k, None)
            components = display_readings(binding, paragraphs, models)
            if not components or any(not c.get("component") for c in components):
                raise ValueError(f"cannot locate the independently pinned quotation for {target}")
            readings.extend(components)
            replaced.add(target)
        group["readings"] = readings
        if group.get("syntaxRows"):
            group["syntaxNodeReadings"], group["syntaxReviewQuestions"] = compiled_syntax_reviews(group, paragraphs)
        group["reviewQuestions"] = [q for p in paragraphs if
                                    (q := review_question(group, p, snapshot["sourceRef"]))]
        group["reviewQuestions"].extend(q for r in readings + group.get("norms", []) if
                                        not r.get("component") and (q := excerpt_question(group, r, snapshot["sourceRef"])))
    if not replaced or replaced != ordered.keys():
        raise ValueError("Scope of compiled ordered bindings did not match the snapshot")
    return snapshot


def merge_validity(old, new, *, provision=False):
    """Accept only canonical edition windows, never infer commencement from a key."""
    rows = {}
    if isinstance(new, dict):
        new = new["editions"]
    for row in (*old, *new):
        key = (row["law"], row["edition"])
        if provision:
            path = row["path"]
            if not isinstance(path, list) or any(type(i) is not int or i <= 0 for i in path):
                raise ValueError(f"Invalid compiled provision path: {path}")
            key += (str(row["article"]), row["suffix"], tuple(path))
        day, ending = row["firstDay"], row["endDay"]
        reason = row["endReason"]
        if (type(day) is not int or day < 10000101 or day > 99991231 or
                (ending is not None and (type(ending) is not int or not day < ending <= 99991231)) or
                (ending is None) != (reason is None) or
                reason not in {None, "superseded", "repealed", "expired"} or not row.get("source")):
            raise ValueError(f"Invalid compiled edition validity: {key}")
        if (prior := rows.get(key)) and any(prior[k] != row[k] for k in ("firstDay", "endDay", "endReason")):
            raise ValueError(f"Conflicting compiled edition validity: {key}")
        rows[key] = row
    return [rows[k] for k in sorted(rows)]


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("snapshot", type=Path)
    p.add_argument("lean_output", type=Path)
    p.add_argument("revision")
    p.add_argument("output", type=Path)
    p.add_argument("--validity", type=Path, help="independently sourced edition windows exported by compiled Lean")
    a = p.parse_args()
    if len(a.revision) != 40 or any(c not in "0123456789abcdef" for c in a.revision):
        p.error("Use a full Git SHA")
    result = overlay(json.loads(a.snapshot.read_bytes()), a.lean_output.read_text(encoding="utf-8-sig"),
                     a.revision, validity=json.loads(a.validity.read_bytes()) if a.validity else None)
    a.output.write_text(json.dumps(result, ensure_ascii=False), encoding="utf-8")
