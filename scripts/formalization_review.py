"""Publish generated formalization evidence alongside the existing review pages."""
from __future__ import annotations

import argparse
from collections import defaultdict
from hashlib import sha256
from html import escape
import json
import os
from pathlib import Path
from urllib.parse import quote as urlquote
import re
import subprocess
import sys
import tomllib

from parsers import ArticleId, article_parts, parse_single_markdown

ROOT = Path(__file__).resolve().parents[1]
SNAPSHOT = Path("docs/review/formalization-preview.json")
SCHEMA = "formalization-preview/1"
LEGAL_ID = ("law", "edition", "article", "suffix")
TEMPLATE = """<!doctype html>
<html lang="{lang}">
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>{title}</title>
{style}
<main id="formalization-review">
<header class="fr-header"><div class="fr-brand"><span>LEAN-CHINA-LAW</span><h1>{title}</h1></div><nav><a href="review.html">{back}</a> <a href="{other}">{language}</a>{download}</nav></header>
<p id="review-scope"></p>
<div class="fr-columns"><aside class="fr-index"><label for="provision">{select}</label> <select id="provision"></select><div id="question-list"></div></aside><section><div id="article-panel"><div id="article-heading"></div><div id="article-status"></div><div id="statute"></div></div></section><section id="model" aria-live="polite"></section></div>
<noscript>{noscript}</noscript>
</main>
<script type="application/json" id="formalization-data">{payload}</script>
{javascript}
</html>
"""


def canonical(value):
    return json.dumps(value, ensure_ascii=False, indent=2, sort_keys=True) + "\n"


def unique_span(text, quote):
    """Reject empty/ambiguous matches, including overlapping duplicates."""
    if not quote:
        return None
    start = text.find(quote)
    if start < 0 or text.find(quote, start + 1) >= 0:
        return None
    return start, start + len(quote)


def scoped_terms(quote, entries, projections):
    """Accept only a unique full term list within an independently decoded subject."""
    terms = {entry["term"] for entry in entries}
    if len(terms) < 2 or len(terms) != len(entries) or any(not term for term in terms):
        return {}
    alternatives = "|".join(re.escape(term) for term in sorted(terms, key=lambda t: (-len(t), t)))
    delimiter = r"(?:[、，,和及与]\s*)"
    sequence = re.compile(r"(?<![^的、，,:：\s])(?P<items>(?:" + alternatives + ")" +
                          delimiter + r"(?:" + alternatives + ")" +
                          r"(?:" + delimiter + r"(?:" + alternatives + r"))*)$")
    token = re.compile(alternatives)
    candidates = []
    for projection in projections:
        subject = projection["subject"]
        scoped = unique_span(quote, subject + projection["statement"])
        if scoped is None:
            continue
        match = sequence.search(subject)
        if not match:
            continue
        hits = list(token.finditer(match["items"]))
        if len(hits) != len(terms) or {hit.group() for hit in hits} != terms:
            continue
        start = scoped[0] + match.start("items")
        candidates.append((projection["declaration"], {hit.group():
            (start + hit.start(), start + hit.end()) for hit in hits}))
    if len(candidates) != 1:
        return {}
    projection, hits = candidates[0]
    return {k: (*span, projection) for k, span in hits.items()}


def anchors_for(reading, paragraphs):
    """Use the actual enumeration entries; never split ordinary words here."""
    source = reading["source"]
    matching = [p for p in paragraphs if p["number"] == source["paragraph"]]
    if source["registration"] != "registered" or len(matching) != 1:
        return []
    p = matching[0]
    quote = source["quotation"]
    outer = unique_span(p["text"], quote)
    if outer is None:
        return []
    spans = []
    for mapping in reading.get("mappings", []):
        if mapping["target"] != reading["declaration"]:
            raise ValueError("Mapping target differs from the displayed Lean model")
        entries = mapping.get("entries", [])
        projections = [p for p in reading.get("subjectProjections", []) if p["target"] == mapping["target"]]
        scoped = scoped_terms(quote, entries, projections)
        for entry in entries:
            if mapping.get("kind") == "organizationNames":
                term = entry["term"]
                if not term or not entry["values"]:
                    continue
                # All exact mentions of the explicitly registered name in this fixed quotation.
                # For discontinuous names, link only uniquely located, ordered declared fragments.
                found = [(m.start(), m.end()) for m in re.finditer(re.escape(term), quote)]
                if not found and len(entry.get("parts", [])) > 1:
                    parts = entry["parts"]
                    slots = [unique_span(quote, part) for part in parts]
                    if ("".join(parts) == term and all(slots) and
                            all(a[1] <= b[0] for a, b in zip(slots, slots[1:]))):
                        found = slots
                for a, b in found:
                    spans.append(dict(paragraph=p["number"], start=outer[0] + a, end=outer[0] + b,
                                      term=quote[a:b], registeredTerm=term, category="organization",
                                      mapping=mapping["declaration"], values=entry["values"]))
                continue
            inferred = scoped.get(entry["term"])
            inner = inferred[:2] if inferred else unique_span(quote, entry["term"])
            if inner is None or not entry["values"]:
                continue
            start, end = (outer[0] + offset for offset in inner)
            spans.append(dict(paragraph=p["number"], start=start, end=end, term=entry["term"],
                              mapping=mapping["declaration"], values=entry["values"]))
            if mapping.get("category", "mapped") != "mapped":
                spans[-1]["category"] = mapping["category"]
            if inferred:
                spans[-1]["subjectProjection"] = inferred[2]
    return spans


def validate_review_projection(projection, depth=2):
    """Validate exported shape; do not reconstruct one from displayed type names."""
    if projection is None:
        return
    def text(value):
        return isinstance(value, str) and bool(value.strip())

    if depth < 1 or not isinstance(projection, dict):
        raise ValueError("Invalid Lean projection")
    kind = projection.get("kind")
    if kind == "structure":
        fields = projection.get("fields")
        if not isinstance(fields, list) or not fields or any(
            not isinstance(field, dict) or not all(text(field.get(k)) for k in ("name", "type", "value"))
            for field in fields
        ):
            raise ValueError("Invalid Lean projection fields")
        if len({field["name"] for field in fields}) != len(fields):
            raise ValueError("Duplicate Lean projection fields")
        for field in fields:
            validate_review_projection(field.get("projection"), depth - 1)
    elif kind in {"function", "proposition"}:
        binders = projection.get("binders")
        if not text(projection.get("result")) or not isinstance(binders, list) or any(
            not isinstance(binder, dict) or not all(text(binder.get(k)) for k in ("name", "type"))
            or not isinstance(binder.get("premise"), bool) for binder in binders
        ):
            raise ValueError("Invalid Lean projection signature")
    else:
        raise ValueError("Unknown Lean projection kind")


def validate_scope(scope):
    ai_fields = scope.get("aiFields")
    if ai_fields is not None and (not isinstance(ai_fields, list) or
                                  not all(isinstance(field, str) and field.strip() for field in ai_fields) or
                                  len(ai_fields) != len(set(ai_fields))):
        raise ValueError("Invalid compiled AI field provenance")
    for key, allowed in (
        ("scopeEffect", {"restricted", "expanded", "unchanged"}),
        ("candidateStatus", {"activeAuthoritative", "admissibleOpen", "unverified",
                             "supersededByAuthority", "counterfactual"}),
    ):
        value = scope.get(key)
        if value is not None and (not isinstance(value, str) or value not in allowed):
            raise ValueError(f"Invalid compiled {key}")
    note = scope.get("scopeNote")
    if note is not None and not isinstance(note, str):
        raise ValueError("Invalid compiled scope note")
    facets = scope.get("scopeFacets")
    if facets is not None and (not isinstance(facets, list) or not all(
            isinstance(f, dict) and all(isinstance(f.get(k), str) and f[k].strip()
                                        for k in ("label", "description")) for f in facets)):
        raise ValueError("Invalid compiled scope facets")


def display_readings(reading, paragraphs, models=None):
    validate_scope(reading)
    validate_review_projection(reading.get("reviewProjection"))
    ordered = [m for m in reading.get("mappings", []) if m["kind"] == "orderedSourceMapping"]
    if not ordered:
        return [dict(reading, anchors=anchors_for(reading, paragraphs))]
    if len(ordered) != 1 or ordered[0]["target"] != reading["declaration"]:
        raise ValueError("Ordered mapping must identify a single common legal binding")
    mapping = ordered[0]
    source = reading["source"]
    quote = source["quotation"]
    entries = mapping["entries"]
    if any(not e["term"] or not e["values"] for e in entries) or "".join(e["term"] for e in entries) != quote:
        raise ValueError("Ordered components do not reproduce the compiled quotation")
    p = next((p for p in paragraphs if p["number"] == source["paragraph"]), None)
    outer = unique_span(p["text"], quote) if p and source["registration"] == "registered" else None
    if outer is None:
        return [dict(reading, mappings=[], anchors=[])]
    cards = []
    pos = outer[0]
    for index, entry in enumerate(entries):
        validate_scope(entry)
        term = entry["term"]
        anchor = dict(paragraph=source["paragraph"], start=pos, end=pos + len(term), term=term,
                      mapping=mapping["declaration"], category=entry["category"], values=entry["values"])
        component = dict(binding=reading["declaration"], mapping=mapping["declaration"], index=index,
                         category=entry["category"], term=term, roleText=entry["explanation"],
                         valueType=entry["valueType"],
                         objectTypes=entry.get("objectTypes", []),
                         objectDefinitions=entry.get("objectDefinitions", []))
        if (review_type := entry.get("reviewType")) is not None:
            if (not isinstance(review_type, dict) or review_type.get("kind") not in {"term", "clause"}
                    or not isinstance(review_type.get("type"), str) or not review_type["type"].strip()
                    or (review_type.get("value") is not None and not isinstance(review_type["value"], str))
                    or not isinstance(review_type.get("parameters", []), list)
                    or not all(isinstance(p, str) for p in review_type.get("parameters", []))):
                raise ValueError("Invalid explicit Lean review type")
            examples = review_type.get("examples", [])
            if not isinstance(examples, list) or not all(
                    isinstance(e, dict) and all(isinstance(e.get(k), str) and e[k].strip()
                                                for k in ("summary", "statement")) for e in examples):
                raise ValueError("Invalid proof-backed review examples")
            validate_review_projection(review_type.get("projection"))
            component["reviewType"] = review_type
        cards.append(dict(reading, declaration=f'{mapping["declaration"]}:component:{index + 1}',
                          conclusion=entry["explanation"], component=component, mappings=[],
                          expectedExpression="\n".join(entry["values"]), anchors=[anchor]))
        # A component's own recorded scope replaces the enclosing statement's
        # scope as a unit. Empty default facet arrays alone are not overrides.
        if entry.get("scopeNote") is not None or entry.get("scopeFacets"):
            cards[-1].pop("scopeNote", None)
            cards[-1].pop("scopeFacets", None)
            if entry.get("scopeNote") is not None:
                cards[-1]["scopeNote"] = entry["scopeNote"]
            if entry.get("scopeFacets"):
                cards[-1]["scopeFacets"] = entry["scopeFacets"]
        # A component is a different record; do not attach provenance of an
        # enclosing sentence to generated or substituted card fields.
        cards[-1].pop("aiFields", None)
        cards[-1].pop("fieldProvenance", None)
        if entry.get("aiFields") is not None:
            cards[-1]["aiFields"] = entry["aiFields"]
        # Do not present a statement's effect or acceptance as a token's own.
        for key in ("scopeEffect", "candidateStatus"):
            cards[-1].pop(key, None)
            if entry.get(key) is not None:
                cards[-1][key] = entry[key]
        declared_options = entry.get("interpretationOptions", [])
        if declared_options and models is not None:
            if len(declared_options) != len(set(declared_options)):
                raise ValueError("Repeated interpretation option on the same source component")
            options = []
            for name in declared_options:
                option = models.get(name)
                if not option or not option.get("candidateContextType"):
                    raise ValueError(f"Interpretation {name} is not a compiled candidate")
                option_source = option["source"]
                if {k: v for k, v in option_source.items() if k != "quotation"} != {
                        k: v for k, v in source.items() if k != "quotation"}:
                    raise ValueError(f"Interpretation {name} is not bound to the same provision")
                option_span = unique_span(p["text"], option_source["quotation"])
                if not option_span or not (option_span[0] <= anchor["start"] < anchor["end"] <= option_span[1]):
                    raise ValueError(f"Interpretation {name} does not cover its selected source occurrence")
                context_type = option.get("candidateContextType")
                option_component = dict(component, valueType=option["type"],
                                        objectTypes=[context_type] if context_type else [])
                if not option_component.get("reviewType", {}).get("appliesToAlternatives", False):
                    option_component.pop("reviewType", None)
                validate_scope(option)
                validate_review_projection(option.get("reviewProjection"))
                options.append(dict(option, component=option_component, modelRevision=reading.get("modelRevision"),
                                    anchors=[dict(anchor, mapping=name, values=[option["expectedExpression"]])],
                                    interpretationLabel=option["conclusion"],
                                    sharedInterpretation=option_source["quotation"] != source["quotation"]))
            cards[-1]["alternatives"] = options
        pos = anchor["end"]
    return cards


def corpus_articles(root, wanted, mirror=None, *, replay=False):
    # Only use exact law and edition bindings with checked digests.

    versions = defaultdict(dict)
    corpus = (root / "corpus").resolve()
    for manifest in sorted(corpus.rglob("sources.json")):
        entries = json.loads(manifest.read_bytes())
        if not isinstance(entries, list):
            continue
        for item in entries:
            if not isinstance(item, dict):
                continue
            reconstruction = item.get("reconstruction") if replay else None
            if item.get("kind") != "consolidated_edition" and not reconstruction:
                continue
            key = item.get("law_id"), item.get("edition")
            if key not in wanted:
                continue
            path = (manifest.parent / item["file"]).resolve()
            if not path.is_relative_to(corpus):
                raise ValueError(f"Source outside corpus: {path}")
            raw = path.read_bytes()
            digest = sha256(raw).hexdigest()
            if digest != item["body_sha256"]:
                raise ValueError(f"Fixed source digest mismatch: {path}")
            provenance = {}
            if reconstruction:
                # Run the checked-in replay program, never a program selected by untrusted metadata.
                program = (corpus / "constitution-history" / "reconstruct.py").resolve()
                if (manifest.parent / reconstruction["program"]).resolve() != program:
                    raise ValueError(f"Unsupported historical reconstruction: {manifest}")
                year = reconstruction["year"]
                if not isinstance(year, int) or str(year) != key[1].split("-")[0]:
                    raise ValueError(f"Reconstruction year is not its registered edition: {key}")
                raw = subprocess.run([sys.executable, str(program), "--year", str(year)],
                                     check=True, capture_output=True, text=True, encoding="utf-8",
                                     env={**os.environ, "PYTHONIOENCODING": "utf-8"}).stdout.encode("utf-8")
                digest = sha256(raw).hexdigest()
                provenance = {"reconstruction": {"program": program.relative_to(root).as_posix(),
                                                  "amendment": path.relative_to(root).as_posix(),
                                                  "year": year}}
            versions[key].setdefault(digest, (path, raw, provenance))
    articles = {}
    for (law, edition), candidates in sorted(versions.items()):
        if len(candidates) != 1:
            continue
        digest, (path, raw, provenance) = next(iter(candidates.items()))
        file = path.relative_to(root).as_posix()
        for article in parse_single_markdown(law, path, file, source_bytes=raw):
            number = article.article_no
            article_id, suffix = ((str(number), 0) if isinstance(number, ArticleId) and number.dot
                                  else article_parts(number))
            paragraphs = [dict(number=str(p.para_no), text=p.text, line=p.line_no,
                               **({"items": p.items} if p.items else {})) for p in article.paragraphs]
            key = law, edition, article_id, suffix
            if key in articles:
                raise ValueError(f"Duplicate provision in pinned source: {key}")
            articles[key] = dict(file=file, sha256=digest, paragraphs=paragraphs, **provenance)
    local_manifest = root / "corpus/manifest.json"
    if local_manifest.is_file():
        for row in json.loads(local_manifest.read_bytes())["corpora"]:
            law, edition = row["id"], row.get("amended_date") or row.get("enacted_date")
            if (law, edition) not in wanted:
                continue
            path = (root / row["local_file"]).resolve()
            if not path.is_relative_to(corpus):
                raise ValueError(f"Source outside corpus: {path}")
            raw = path.read_bytes()
            digest = sha256(raw).hexdigest()
            if digest != row["sha256"]:
                raise ValueError(f"Fixed corpus digest mismatch: {path}")
            for a in parse_single_markdown(law, path, row["local_file"], source_bytes=raw):
                a_id, suffix = article_parts(a.article_no)
                articles.setdefault((law, edition, a_id, suffix),
                    dict(file=row["local_file"], sha256=digest,
                         paragraphs=[dict(number=str(p.para_no),text=p.text,line=p.line_no) for p in a.paragraphs]))
    if mirror is not None:
        from build_national_skeleton import PINNED_COMMIT, load_live_300_complete
        from generation.build_norm_verify import attach_reviewed_law_aliases, with_validity_snapshots

        index = json.loads((root / "reports/national_300_skeleton_index.json").read_bytes())["statutes"]
        national = {r["law_id"]: r for r in index}
        snapshot_rows = with_validity_snapshots(json.loads((root / "scripts/norm_verify_registrations.json").read_bytes()))["sources"]
        sources = attach_reviewed_law_aliases({r["declaration"]: r for r in snapshot_rows}, index=index, root=root)
        mirror_records = {r.mirror_path: r for r in load_live_300_complete(mirror)}
        for r in sources.values():
            law, edition = r["law"], r["edition"]
            legal_ids = {law, *r.get("law_aliases", [])}
            requested = [key for key in legal_ids if (key, edition) in wanted]
            if not requested:
                continue
            meta = national.get(law)
            if not meta or r["sha256"] != meta["sha256"] or r["effective"] != meta["effective_date"]:
                continue
            statute = mirror_records.get(meta["mirror_path"])
            if statute is None or statute.sha256 != r["sha256"]:
                raise ValueError(f"Mirror source digest mismatch for {law}")
            for a in statute.articles.values():
                number = a.article_no
                a_id, suf = ((str(number),0) if isinstance(number,ArticleId) and number.dot else article_parts(number))
                url = ("https://github.com/lexifina/china-law/blob/" + PINNED_COMMIT + "/" +
                       urlquote(a.source_file,safe="/") + "#L" + str(a.line_no))
                info = dict(file=a.source_file, url=url, sha256=statute.sha256,
                            paragraphs=[dict(number=str(p.para_no),text=p.text,line=p.line_no) for p in a.paragraphs])
                for key in requested:
                    articles.setdefault((key,edition,a_id,suf),info)
    return articles


def review_question(group, paragraph, source_ref):
    """Build a separate draft question and T01 manifests from actual anchored readings."""
    from build_review import canonical as canonical_packet, digest

    quote = paragraph["text"]
    l = group["location"]
    title = f'{l["law"]} · {l["article"]} · {l["edition"]} · {paragraph["number"]}'
    points = {}
    expanded_readings = [item for reading in group["readings"]
                         for item in [reading, *reading.get("alternatives", [])]]
    for reading in expanded_readings + group.get("norms", []):
        spans = [s for s in reading["anchors"] if s["paragraph"] == paragraph["number"]]
        source = reading["source"]
        exact_parent = source["paragraph"] == paragraph["number"]
        if reading.get("norm") and reading["norm"]["read"]:
            exact_parent = exact_parent or source["paragraph"].split(".",1)[0] == paragraph["number"]
        exact = source["registration"] == "registered" and exact_parent and (not reading.get("norm") or reading["norm"]["read"])
        full = unique_span(quote, source["quotation"]) if exact else None
        whole = None
        if full and not reading.get("sharedInterpretation") and not reading.get("syntaxNode"):
            whole = dict(start=full[0], end=full[1], term=quote[slice(*full)],
                         paragraph=paragraph["number"], mapping=reading["declaration"],
                         values=[reading["expectedExpression"]], category="norm-record" if reading.get("norm") else "whole-model")
            reading["modelReview"] = whole
        for span in spans + ([whole] if whole else []):
            anchor = dict(field="quote", start=span["start"], quote=span["term"])
            identity = [reading["declaration"], "sharedInterpretation", source] if reading.get(
                "sharedInterpretation") else [reading["declaration"], span["mapping"], anchor]
            pid = digest(canonical_packet(identity))[:24]
            evidence = [reading["type"], reading["expectedExpression"], span["values"]]
            if pid in points and reading.get("sharedInterpretation"):
                existing = points[pid]
                if existing["evidence"] != evidence or existing["point"]["prompt"] != reading["reviewQuestion"]:
                    raise ValueError("Shared interpretation has inconsistent evidence")
                point = existing["point"]
                if anchor not in point["anchors"]:
                    point["anchors"].append(anchor)
                    point["anchors"].sort(key=lambda entry: entry["start"])
            else:
                point = dict(id=pid, prompt=reading["reviewQuestion"], anchors=[anchor])
            points[pid] = dict(point=point, key=digest(canonical_packet(point)), evidence=evidence)
            span["pointId"] = pid
    if not points:
        return None
    edition = source_ref
    qid = "form-" + digest(canonical_packet([l, paragraph["number"]]))[:22]
    key = digest(canonical_packet([quote, group["source"]["sha256"], points]))[:24]
    row = dict(id=qid, key=key, edition=edition, title=title, quote=quote,
               dep="constitutional", status="open")
    manifest = dict(schema="review-points/1", demo=True, id=qid, key=key,
                    edition=edition, points=[p["point"] for p in points.values()])
    source_kind = "independently-reconstructed" if group["source"].get("reconstruction") else "independently-pinned"
    return dict(paragraph=paragraph["number"], sourceKind=source_kind, question=row, manifest=manifest,
                pointKeys={pid: p["key"] for pid, p in points.items()})


def excerpt_question(group, reading, source_ref):
    """Allow review of compiled evidence without calling it independently verified text."""
    from build_review import canonical as canonical_packet, digest

    source = reading["source"]
    text = source["quotation"]
    if reading.get("modelReview") or not text or (reading.get("norm") and not reading["norm"]["read"]):
        return None
    qid = "quote-" + digest(canonical_packet([group["location"],source["paragraph"],reading["declaration"],text]))[:24]
    pid = digest(canonical_packet([qid, reading["type"], reading["expectedExpression"], reading.get("norm")]))[:24]
    anchor = dict(field="quote",start=0,quote=text)
    point = dict(id=pid,prompt=reading["reviewQuestion"],anchors=[anchor])
    key = digest(canonical_packet([point,source_ref]))[:24]
    q = dict(id=qid,key=key,edition=source_ref,title=reading["declaration"],quote=text,
             dep="model-quotation",status="open")
    manifest = dict(schema="review-points/1",demo=True,id=qid,key=key,edition=source_ref,points=[point])
    reading["modelReview"] = dict(start=0,end=len(text),term=text,paragraph=qid,pointId=pid,
                                  mapping=reading["declaration"],values=[reading["expectedExpression"]],
                                  category="unverified-quotation")
    return dict(paragraph=qid,sourceParagraph=source["paragraph"],sourceKind="compiled-quotation",
                question=q,manifest=manifest,pointKeys={pid:digest(canonical_packet(point))})


def norm_reading(record):
    """Present a real stored Norm without turning it into a hand-written Reading."""
    f = record["fields"]
    source = {**record["location"], "registration":"registered", "edition":record["edition"],
              "quotation":f["quote"]}
    key = f'{record["snapshot"]}/{record["itemOrdinal"]}/{record["ruleOrdinal"]}'
    return dict(declaration=key, module=record["module"], source=source,
                type="CnLaw.Norm", expectedExpression=f["kind"],
                conclusion=f["what"], scopeNote=f["scope"], anchors=[], norm=record,
                reviewQuestion="这条 Norm 的结构化字段是否忠实于可核对的原文？")


def make_preview(root, packet, source_ref, mirror=None):
    if not re.fullmatch(r"[a-f0-9]{40}", source_ref):
        raise ValueError("Use the full Git commit for source links")
    wanted = {(r["source"]["law"], r["source"]["edition"]) for r in packet["readings"]}
    articles = corpus_articles(root, wanted, mirror)
    manifest = root / "corpus/manifest.json"
    catalog = root / "reports/national_300_skeleton_index.json"
    titles = {r["id"]:r["title_zh"] for r in json.loads(manifest.read_bytes())["corpora"]} if manifest.is_file() else {}
    if catalog.is_file():
        titles.update({r["law_id"]:(r.get("short_title") or r["title_zh"])
                       for r in json.loads(catalog.read_bytes())["statutes"]})
    groups = {}
    models = {r["declaration"]: r for r in packet["readings"] if r.get("candidateContextType")}
    option_refs = {ref for r in packet["readings"] for m in r.get("mappings", [])
                   if m["kind"] == "orderedSourceMapping"
                   for e in m["entries"] for ref in e.get("interpretationOptions", [])}
    for reading in packet["readings"]:
        if reading["declaration"] in option_refs:
            continue
        source = reading["source"]
        key = tuple(source[k] for k in LEGAL_ID)
        group = groups.setdefault(key, dict(
            location=dict(zip(LEGAL_ID, key)), lawTitle=titles.get(key[0],key[0]), source=articles.get(key), readings=[]))
        paragraphs = (group["source"] or {}).get("paragraphs", [])
        group["readings"].extend(display_readings(reading, paragraphs, models))
    for record in packet.get("normRecords", []):
        loc = {**record["location"], "edition":record["edition"]}
        key = tuple(loc[k] for k in LEGAL_ID)
        if key in groups:
            groups[key].setdefault("norms", []).append(norm_reading(record))
    for group in groups.values():
        paragraphs = (group["source"] or {}).get("paragraphs", [])
        group["reviewQuestions"] = [q for p in paragraphs if (q := review_question(group, p, source_ref))]
        group["reviewQuestions"].extend(q for r in group["readings"] + group.get("norms", [])
                                         if not r.get("component") and (q := excerpt_question(group, r, source_ref)))
    from export_review_comparison_examples import REVIEW_ISSUE_TYPES
    return dict(schema=SCHEMA, sourceRef=source_ref, modules=packet["modules"],
                reviewIssueTypes=REVIEW_ISSUE_TYPES,
                conclusionsStatus=packet["conclusionsStatus"], findings=packet["findings"],
                groups=sorted(groups.values(), key=lambda g: (
                    g["location"]["law"],
                    str(g["location"]["article"]).zfill(6), g["location"]["edition"])))


def attach_field_provenance(root, data):
    path = root / "docs/review/formalization-field-provenance.toml"
    if not path.is_file():
        return
    entries = {}
    for row in tomllib.loads(path.read_text(encoding="utf-8")).get("ai", []):
        key = row["module"], row["declaration"], row["field"]
        if (key in entries or row["field"] not in {"expectedExpression"}
                or not re.fullmatch(r"[a-f0-9]{40}", row["commit"])
                or not re.fullmatch(r"[a-f0-9]{64}", row["sha256"])):
            raise ValueError(f"Invalid or duplicate reviewed field provenance: {key}")
        entries[key] = row
    for group in data["groups"]:
        for reading in group["readings"]:
            # Ignore packet-supplied attribution: only the reviewed sidecar can attach a badge.
            reading.pop("fieldProvenance", None)
            field = "expectedExpression"
            row = entries.get((reading["module"], reading["declaration"], field))
            value = reading.get(field)
            if row and isinstance(value, str) and sha256(value.encode()).hexdigest() == row["sha256"]:
                reading["fieldProvenance"] = {field: {"kind": "ai", "commit": row["commit"]}}


def attach_review_validity(root, data):
    path = root / "docs/review/formalization-validity.json"
    if not path.is_file():
        return
    records = json.loads(path.read_bytes())
    editions = {(r["law"], r["edition"]): dict(r, scope="edition") for r in records["editions"]}
    for raw in data.get("compiledValidity", []):
        key = raw["law"], raw["edition"]
        row = dict(raw, scope="edition")
        if (existing := editions.get(key)) and any(
                existing[k] != row[k] for k in ("firstDay", "endDay", "endReason")):
            raise ValueError(f"Conflicting edition validity witnesses: {key}")
        editions[key] = row
    provisions = defaultdict(list)
    checked = {}
    for r in (*records["provisions"], *data.get("compiledProvisionValidity", [])):
        key = tuple(r[k] for k in LEGAL_ID), tuple(r["path"])
        if (prior := checked.get(key)) and any(prior[k] != r[k] for k in ("firstDay", "endDay", "endReason")):
            raise ValueError(f"Conflicting provision validity witnesses: {key}")
        checked[key] = r
    for (key, _), r in checked.items():
        provisions[key].append(dict(r, scope="provision"))
    registry = root / "scripts/norm_verify_registrations.json"
    registrations = {r["declaration"]:r for r in json.loads(registry.read_bytes())["sources"]} if registry.is_file() else {}
    for group in data["groups"]:
        loc = group["location"]
        edition = editions.get((loc["law"], loc["edition"]))
        if not edition:
            # A stored Norm registration proves only the recorded commencement;
            # it is not an open-ended or currently-in-force determination.
            starts = set()
            for r in group.get("norms", []):
                norm = r["norm"]
                reg = registrations.get(norm["snapshot"])
                if (reg and (reg["law"], reg["edition"], reg["sha256"]) ==
                        (norm["law"], norm["edition"], norm["fingerprint"]) and reg.get("effective")):
                    starts.add(int(reg["effective"].replace("-", "")))
            if len(starts) == 1:
                edition = dict(scope="commencement", firstDay=next(iter(starts)), endDay=None,
                               source="scripts/norm_verify_registrations.json")
        if edition:
            group["editionValidity"] = edition
        local = provisions.get(tuple(loc[k] for k in LEGAL_ID), [])
        whole = [r for r in local if not r["path"]]
        if len(whole) == 1:
            group["provisionValidity"] = whole[0]
        if partial := [r for r in local if r["path"]]:
            group["provisionValidityDetails"] = partial
    attach_retained_start(root, data, editions, provisions, data.get("compiledRetention", []))


def attach_review_items(root, data):
    """Restore exact list-item lines from the already pinned corpus text."""
    cache = {}
    corpus = (root / "corpus").resolve()
    for group in data["groups"]:
        source = group.get("source")
        if not source or not source.get("file") or source.get("url") or source.get("reconstruction"):
            continue
        file = (root / source["file"]).resolve()
        if not file.is_relative_to(corpus) or not file.is_file():
            continue
        loc = group["location"]
        key = file, source["sha256"], loc["law"]
        if key not in cache:
            raw = file.read_bytes()
            if sha256(raw).hexdigest() != source["sha256"]:
                raise ValueError(f"Review source digest mismatch: {source['file']}")
            articles = parse_single_markdown(loc["law"], file, source["file"], source_bytes=raw)
            cache[key] = {(str(a.article_no),0) if isinstance(a.article_no, ArticleId) and a.article_no.dot
                          else article_parts(a.article_no): a for a in articles}
        article = cache[key].get((loc["article"], loc["suffix"]))
        if article is None:
            continue
        paragraphs = {(str(p.para_no),p.text):p.items for p in article.paragraphs}
        for p in source.get("paragraphs", []):
            if items := paragraphs.get((p["number"],p["text"])):
                p["items"] = items


def attach_retained_start(root, data, editions, provisions, extra=()):
    path = root / "docs/review/formalization-retention.json"
    evidence = json.loads(path.read_bytes()) if path.is_file() else []
    replaced = {r["declaration"] for r in extra}
    evidence = [r for r in evidence if r["declaration"] not in replaced] + list(extra)
    aliases = {r["declaration"]:r["parent"] for r in evidence if r["kind"] == "alias"}
    source_fields = (*LEGAL_ID, "paragraph", "quotation")
    index = defaultdict(dict)

    def window_for(loc):
        candidates = provisions.get(tuple(loc[k] for k in LEGAL_ID), [])
        matching = [p for p in candidates if ".".join(map(str,p["path"])) == loc["paragraph"]]
        return max(matching, key=lambda p:len(p["path"]), default=None) or editions.get(
            (loc["law"], loc["edition"]))

    for group in (r for r in evidence if r["kind"] == "retained"):
        # Only an ISO-date family order has a chronological interpretation here.
        keys = group["familyKeys"]
        if not all(re.fullmatch(r"\d{4}-\d{2}-\d{2}", k) for k in keys):
            continue
        family = sorted(keys)
        versions = {s["edition"]:s for s in group["versions"] if s["registration"]=="registered"}
        if not versions.keys() <= set(family):
            continue
        for loc in versions.values():
            i = family.index(loc["edition"])
            j = i
            while j and family[j-1] in versions:
                j -= 1
            k = i
            while k+1 < len(family) and family[k+1] in versions:
                k += 1
            earliest = versions[family[j]]
            window = window_for(earliest)
            chain = family[j:k+1]
            windows = [dict(w, edition=edition) for edition in chain if (w := window_for(versions[edition]))]
            identity = (group["declaration"], *(loc[f] for f in source_fields))
            row = dict(edition=family[j], editions=chain, firstDay=window["firstDay"] if window else None,
                       windows=windows, model=group["declaration"])
            index[identity][canonical(row)] = row
    for group in data["groups"]:
        group.pop("provisionRetention", None)
        for r in group.get("readings", []):
            for reading in (r, *r.get("alternatives", [])):
                reading.pop("retainedStart", None)
                # Display components have a synthetic declaration; their registered
                # parent binding is the compiled caseAt alias. Candidates must have
                # their own alias or retained parent; don't inherit one from their host.
                declaration = (r.get("component", {}).get("binding") if reading is r else None)
                declaration = declaration or reading["declaration"]
                parent = aliases.get(declaration, declaration)
                loc = reading["source"]
                matches = index.get((parent, *(loc[k] for k in source_fields)), {})
                if len(matches) == 1:
                    reading["retainedStart"] = next(iter(matches.values()))
        # A retained phrase cannot establish retention of the whole article.
        # Every independently pinned paragraph must have the same full chain.
        paragraphs = (group.get("source") or {}).get("paragraphs") or []
        common = None
        for p in paragraphs:
            choices = {}
            whole = "\n".join([p["text"], *p.get("items", [])])
            for r in group.get("readings", []):
                loc, chain = r["source"], r.get("retainedStart")
                if not chain or loc["paragraph"] != p["number"] or loc["quotation"] != whole:
                    continue
                row = {k:v for k,v in chain.items() if k!="model"}
                choices[canonical(row)] = row
            common = choices if common is None else {k:v for k,v in common.items() if k in choices}
        if common and len(common)==1:
            group["provisionRetention"] = next(iter(common.values()))


def render_outputs(root=ROOT, destination=None, snapshot_path=None):
    snapshot = snapshot_path or root / SNAPSHOT
    if not snapshot.is_file():
        return
    data = json.loads(snapshot.read_bytes())
    if data.get("schema") != SCHEMA:
        raise ValueError("Unexpected formalization review snapshot schema")
    attach_field_provenance(root, data)
    attach_review_items(root, data)
    attach_review_validity(root, data)
    home = destination or root / "site"
    for en in (False, True):
        prefix = "../" if en else ""
        script = f'<script src="{prefix}assets/formalization-review.js"></script>'
        style = f'<link rel="stylesheet" href="{prefix}assets/formalization-review.css">'
        file = "formalization-review.html"
        if destination is not None:
            script = "<script>" + (root / "site/assets/formalization-review.js").read_text(encoding="utf-8") + "</script>"
            style = "<style>" + (root / "site/assets/formalization-review.css").read_text(encoding="utf-8") + "</style>"
        title = "Review legal formalizations" if en else "法律形式化复核"
        download = (' | <a href="' + prefix + 'formalization-evidence.json">JSON</a>') if destination is None else ""
        html = TEMPLATE.format(style=style, lang="en" if en else "zh-CN", prefix=prefix, title=escape(title),
            back="Review questions" if en else "复核题目", other=("../" if en else "en/") + file,
            language="中文" if en else "English", download=download, select="Provision" if en else "条文",
            noscript="Enable JavaScript to review the evidence." if en else "请启用 JavaScript 查看证据。",
            payload=canonical(data).replace("<", r"\u003c"), javascript=script)
        yield home / ("en" if en else "") / file, html
    if destination is None:
        yield home / "formalization-evidence.json", canonical(data)
        from render_zhang_formalization import render_zhang
        if (root / "docs/review/zhang-cross-review.html").is_file():
            for asset in ("formalization-cross.js", "formalization-cross.css"):
                ref = Path("assets") / asset
                yield home / ref, (root / "site" / ref).read_text(encoding="utf-8")
            for en in (False, True):
                page = (home / "en" if en else home) / "formalization-workbench.html"
                yield page, render_zhang(root, data, en)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("packet", type=Path)
    parser.add_argument("--source-ref", required=True)
    parser.add_argument("--check", action="store_true")
    parser.add_argument("--mirror", type=Path, help="verified repository-pinned national corpus checkout")
    parser.add_argument("--output", type=Path, help="write a separate generated preview snapshot")
    args = parser.parse_args()
    data = make_preview(ROOT, json.loads(args.packet.read_bytes()), args.source_ref, args.mirror)
    expected = canonical(data).encode("utf-8")
    target = args.output or ROOT / SNAPSHOT
    if args.check:
        if not target.is_file() or target.read_bytes() != expected:
            parser.error(f"{SNAPSHOT} differs; regenerate from the compiled packet")
    else:
        target.write_bytes(expected)


if __name__ == "__main__":
    main()
