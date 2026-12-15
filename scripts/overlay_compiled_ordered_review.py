#!/usr/bin/env python3
"""Refresh ordered bindings in a generated review snapshot from compiled Lean output.

This does not re-verify unrelated snapshots or alter stored Norms.
"""
import argparse
import json
from pathlib import Path

from formalization_review import unique_span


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


def overlay(snapshot, rows, revision):
    prefix = "REVIEW EVIDENCE "
    items = [json.loads(line[len(prefix):]) for line in rows.splitlines() if line.startswith(prefix)]
    models = {m["declaration"]: m for m in items if m["kind"] == "reading"}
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
        return tuple(source.get(k) for k in ("law", "edition", "article", "suffix"))

    def group_location(group):
        return location(group["location"])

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
        group["reviewQuestions"] = [q for p in paragraphs if
                                    (q := review_question(group, p, snapshot["sourceRef"]))]
        group["reviewQuestions"].extend(q for r in readings + group.get("norms", []) if
                                        not r.get("component") and (q := excerpt_question(group, r, snapshot["sourceRef"])))
    if not replaced or replaced != ordered.keys():
        raise ValueError("Scope of compiled ordered bindings did not match the snapshot")
    return snapshot


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("snapshot", type=Path)
    p.add_argument("lean_output", type=Path)
    p.add_argument("revision")
    p.add_argument("output", type=Path)
    a = p.parse_args()
    if len(a.revision) != 40 or any(c not in "0123456789abcdef" for c in a.revision):
        p.error("Use a full Git SHA")
    result = overlay(json.loads(a.snapshot.read_bytes()), a.lean_output.read_text(encoding="utf-8-sig"),
                     a.revision)
    a.output.write_text(json.dumps(result, ensure_ascii=False), encoding="utf-8")
