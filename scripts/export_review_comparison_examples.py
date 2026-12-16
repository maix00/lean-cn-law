#!/usr/bin/env python3
"""Generate legal-model review evidence from compiled attributes and actual checks."""
from __future__ import annotations

import argparse
from collections import defaultdict
from hashlib import sha256
from html import escape
import json
from pathlib import Path
import re
import subprocess
import sys
import tempfile

from generation.build_norm_verify import conclusions_fresh
from parsers import ArticleId, article_parts, parse_single_markdown
from sync_registry import discover_cnlaw_modules

ROOT = Path(__file__).resolve().parents[1]
BUILD = ROOT / "build"
REPORT = ROOT / "reports/norm_verify_article_conclusions.json"
PREFIX = "REVIEW EVIDENCE "
PRINTED_HEADING = re.compile(r"^第[一二三四五六七八九十百零〇0-9]+[编章节]\s+\S")
LOCATION = ("law", "edition", "article", "suffix")
SCHEMA = "norm-semantics-review-evidence/2"


def dump(value: dict) -> str:
    return json.dumps(value, ensure_ascii=False, indent=2, sort_keys=True) + "\n"


def compiled_models(modules: list[str]) -> list[dict]:
    if not modules:
        raise ValueError("No Semantics modules selected")
    for module in modules:
        if not re.fullmatch(r"CnLaw\.Semantics(?:\.[A-Za-z_][A-Za-z_0-9]*)+", module):
            raise ValueError(f"Invalid module name: {module}")
    rows = []
    for start in range(0, len(modules), 32):
        batch = modules[start:start + 32]
        subprocess.run(["lake", "build", "+CnLawNormVerify.ReviewExport", *("+" + m for m in batch)],
                       cwd=ROOT, check=True)
        selected = ", ".join("`" + name for name in batch)
        with tempfile.TemporaryDirectory() as tmp:
            driver = Path(tmp) / "ReviewEvidence.lean"
            driver.write_text("import CnLawNormVerify.ReviewExport\n" +
                              "".join(f"import {m}\n" for m in batch) +
                              f"#eval exportReviewEvidence #[{selected}]\n", encoding="utf-8")
            result = subprocess.run(["lake", "env", "lean", "-DmaxHeartbeats=1000000", str(driver)], cwd=ROOT, capture_output=True)
            output = result.stdout.decode("utf-8")
            if result.returncode:
                raise RuntimeError(output + result.stderr.decode("utf-8", errors="replace"))
        rows.extend(json.loads(line[len(PREFIX):]) for line in output.splitlines() if line.startswith(PREFIX))
    if not rows:
        raise ValueError("Compiled discovery produced no review evidence")
    return sorted(rows, key=lambda r: (r["module"], r["declaration"], r["kind"]))


def compiled_norm_records(readings: list[dict], root: Path = ROOT) -> list[dict]:
    """Read the real typed Norm values for exactly the registered law/edition pairs."""
    from generation.build_norm_verify import with_validity_snapshots

    wanted = {(r["source"]["law"], r["source"]["edition"], r["source"]["article"], r["source"]["suffix"])
              for r in readings if r["source"]["registration"] == "registered"}
    scopes = {(law, edition) for law, edition, _, _ in wanted}
    reg = json.loads((root / "scripts/norm_verify_registrations.json").read_bytes())
    sources = with_validity_snapshots(reg)["sources"]
    rows = []
    for source in sources:
        if (source["law"], source["edition"]) not in scopes:
            continue
        args = [source[k] for k in ("statute", "fingerprint", "items")]
        if not all(re.fullmatch(r"[A-Za-z_][A-Za-z_0-9]*(?:\.[A-Za-z_][A-Za-z_0-9]*)+", n) for n in args):
            raise ValueError("Unexpected registered Norm declaration")
        imports = sorted(set(n.rsplit(".", 1)[0] for n in args))
        labels = " ".join(json.dumps(source[k], ensure_ascii=False)
                          for k in ("declaration", "law", "edition", "effective", "sha256"))
        subprocess.run(["lake", "build", "+CnLawNormVerify.ReviewExport", *("+" + m for m in imports)],
                       cwd=root, check=True)
        with tempfile.TemporaryDirectory() as tmp:
            driver = Path(tmp) / "ReviewNorms.lean"
            driver.write_text("import CnLawNormVerify.ReviewExport\n" +
                              "".join(f"import {m}\n" for m in imports) +
                              f"#eval exportReviewNorms {labels} {' '.join(args)}\n",
                              encoding="utf-8")
            result = subprocess.run(["lake", "env", "lean", str(driver)], cwd=root, capture_output=True)
            output = result.stdout.decode("utf-8")
            if result.returncode:
                raise RuntimeError(output + result.stderr.decode("utf-8", errors="replace"))
        for line in output.splitlines():
            if not line.startswith("REVIEW NORM "):
                continue
            record = json.loads(line[len("REVIEW NORM "):])
            loc = record["location"]
            if (record["law"], record["edition"], loc["article"], loc["suffix"]) in wanted:
                rows.append({**record, "module": source["items"].rsplit(".", 1)[0]})
    return rows


def heading_intrusions(root: Path) -> list[dict]:
    """Audit the unchanged independently pinned article parser input/output."""
    corpus = root / "corpus"
    rows = []
    for manifest in sorted(corpus.rglob("sources.json")):
        sources = json.loads(manifest.read_text(encoding="utf-8"))
        if not isinstance(sources, list):
            continue
        for source in sources:
            if not isinstance(source, dict) or source.get("kind") != "consolidated_edition":
                continue
            if not all(source.get(k) for k in ("law_id", "edition", "file", "body_sha256")):
                continue
            path = (manifest.parent / source["file"]).resolve()
            if not path.is_relative_to(corpus.resolve()):
                raise ValueError(f"Source outside corpus: {path}")
            raw = path.read_bytes()
            if sha256(raw).hexdigest() != source["body_sha256"]:
                raise ValueError(f"Independent source digest mismatch: {path}")
            file = path.relative_to(root).as_posix()
            for article in parse_single_markdown(source["law_id"], path, file, source_bytes=raw):
                number = article.article_no
                article_id, suffix = ((str(number), 0) if isinstance(number, ArticleId) and number.dot
                                      else article_parts(number))
                for paragraph in article.paragraphs:
                    if PRINTED_HEADING.match(paragraph.text.strip()):
                        rows.append({
                            "kind": "source.heading-in-article-body", "layer": "source-parser",
                            "status": "observed", "law": source["law_id"], "edition": source["edition"],
                            "article": article_id, "suffix": suffix, "paragraph": str(paragraph.para_no),
                            "file": file, "line": paragraph.line_no, "heading": paragraph.text,
                            "sourceSha256": source["body_sha256"],
                            "question": "原文独立章节标题是否被解析成上一条的正文？",
                        })
    return rows


# Stable diagnostic kinds used by exports as well as the manual evidence form.
COMPARISON_FINDING_FIELDS = (
        ("normExtractionReview", "norm.record-diagnostic", "norm-review"),
        ("definiteOmissions", "semantics.definite-omission", "semantics"),
        ("uncheckedRecords", "coverage.unchecked-norm-record", "coverage"),
        ("unmappedSourceSpans", "coverage.unmapped-source", "coverage"),
        ("ambiguousSourceSpans", "alignment.ambiguous-source", "alignment"),
        ("unverifiedSourceSpans", "coverage.unverified-span", "coverage"),
        ("deferredOmissions", "review.approved-deferral", "review"),
)
REVIEW_ISSUE_TYPES = [
    {"kind": kind, "layer": layer, "reportField": field}
    for field, kind, layer in COMPARISON_FINDING_FIELDS
] + [
    {"kind": "source.heading-in-article-body", "layer": "source-parser"},
    {"kind": "alignment.unresolved-mapping", "layer": "alignment"},
    {"kind": "alignment.model-without-coverage-row", "layer": "alignment"},
    {"kind": "coverage.evidence-not-established", "layer": "coverage"},
]


def compile_findings(report: dict, readings: list[dict]) -> list[dict]:
    findings = []
    for row in report["articles"]:
        location = {k: row[k] for k in LOCATION}
        for field, kind, layer in COMPARISON_FINDING_FIELDS:
            for evidence in row.get(field) or []:
                findings.append({"kind": kind, "layer": layer, "location": location,
                                 "reportField": field, "evidence": evidence, "status": row["status"]})
        if row.get("unresolvedMappingLocation"):
            findings.append({"kind": "alignment.unresolved-mapping", "layer": "alignment",
                             "location": location, "status": "pending"})
        if row["status"] not in {"complete", "partial"} or not row.get("readableRecords"):
            findings.append({"kind": "coverage.evidence-not-established", "layer": "coverage",
                             "location": location, "status": row["status"],
                             "readableRecords": row.get("readableRecords", False)})
    seen = {tuple(row[k] for k in LOCATION) for row in report["articles"]}
    for model in readings:
        p = model["source"]
        if p["registration"] != "registered" or tuple(p[k] for k in LOCATION) not in seen:
            findings.append({"kind": "alignment.model-without-coverage-row", "layer": "alignment",
                             "location": p, "declaration": model["declaration"], "status": "pending"})
    return findings


def build(modules: list[str], report: dict | None, *, root: Path = ROOT, models_from=compiled_models) -> dict:
    if report is not None and (report.get("schema") != 1 or report.get("selection") != "discovered"
                               or not isinstance(report.get("articles"), list)):
        raise ValueError("Expected a complete discovered NormVerify conclusions artifact")
    rows = models_from(modules)
    readings = [r for r in rows if r["kind"] == "reading"]
    mappings = defaultdict(list)
    subjects = defaultdict(list)
    for m in rows:
        if m["kind"] in {"enumerationMapping", "organizationNames", "orderedSourceMapping"}:
            mappings[m["target"]].append(m)
        if m["kind"] == "subjectProjection":
            subjects[m["target"]].append(m)
    for r in readings:
        r["mappings"] = mappings[r["declaration"]]
        if subjects[r["declaration"]]:
            r["subjectProjections"] = subjects[r["declaration"]]
        r["association"] = "unlinked"
    conclusions = compile_findings(report, readings) if report else []
    return {"schema": SCHEMA, "generatedBy": Path(__file__).name, "modules": modules,
            "conclusionsStatus": "verified-artifact" if report else "not-loaded",
            "conclusionsFingerprint": report["inputFingerprint"] if report else None,
            "conclusionsRevision": report["revision"] if report else None,
            "readings": readings, "findings": heading_intrusions(root) + conclusions,
            "coveragePolicy": "Existing detectors only; pending evidence and candidate findings are not confirmed errors."}


def render_html(packet: dict) -> str:
    out = ['<!doctype html><html lang="zh-CN"><meta charset="utf-8">',
           '<meta name="viewport" content="width=device-width,initial-scale=1">',
           '<title>法律形式化复核</title>',
           '<style>body{max-width:65rem;margin:1rem auto;padding:0 1rem;font:1rem/1.55 system-ui}'
           'article{border-top:1px solid #888;padding:1rem 0}pre{white-space:pre-wrap;overflow-wrap:anywhere}</style>',
           '<main><h1>法律形式化复核</h1><p>待核和发现不等于已审。此页不保存或提交意见。</p>',
           f'<h2>机器发现（{len(packet["findings"])}）</h2>']
    for f in packet["findings"]:
        location = f.get("location", f)
        tag = " / ".join(str(location.get(k, "")) for k in LOCATION)
        out.append(f'<article><h3>{escape(f["kind"])}：{escape(tag)}</h3>'
                   f'<p>{escape(str(f.get("question", f.get("status", ""))))}</p>'
                   f'<details><summary>查看实际证据</summary><pre>{escape(dump(f))}</pre></details></article>')
    out.append(f'<h2>实际 Semantics 读法（{len(packet["readings"])}）</h2>')
    for r in packet["readings"]:
        source = r["source"]
        tag = " / ".join(str(source.get(k, "")) for k in LOCATION)
        out.append(f'<article><h3>{escape(tag)} · {escape(source["paragraph"])}</h3>'
                   f'<p><b>原文：</b>{escape(source["quotation"])}</p>'
                   f'<p><b>读法：</b>{escape(r["conclusion"])}</p><p>{escape(r["scopeNote"])}</p>'
                   f'<p><b>待核：</b>{escape(r["reviewQuestion"])}</p>'
                   f'<details><summary>Lean 声明、类型与映射</summary>'
                   f'<pre>{escape(r["declaration"])} : {escape(r["type"])}\n'
                   f'{escape(r["expectedExpression"])}\n{escape(dump(r["mappings"]))}</pre></details></article>')
    return "\n".join(out + ["</main></html>"]) + "\n"


def output_file(path: Path, data: str, *, check: bool) -> None:
    target = path.resolve()
    if not target.is_relative_to(BUILD.resolve()):
        raise ValueError("Review packets are generated only under the ignored build directory")
    expected = data.encode("utf-8")
    if check:
        if not target.is_file() or target.read_bytes() != expected:
            raise ValueError(f"Generated artifact differs; regenerate it: {path}")
    else:
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_bytes(expected)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("-o", "--output", type=Path, default=BUILD / "norm-semantics-review.json")
    parser.add_argument("--html", type=Path)
    parser.add_argument("--conclusions", type=Path, help="use a verified generated NormVerify report")
    parser.add_argument("--source-and-model-only", action="store_true",
                        help="explicitly omit Norm conclusions from this diagnostic run")
    parser.add_argument("--include-stored-norms", action="store_true",
                        help="export compiled stored Norm records independently of conclusions")
    parser.add_argument("--module", action="append", help="limit compiled readings for a local smoke check only")
    parser.add_argument("--check", action="store_true", help="verify generated bytes without writing")
    args = parser.parse_args()
    report = args.conclusions or REPORT
    if not args.source_and_model_only:
        inputs = ["CnLaw", "CnLawNormVerify", "CnLawNational", "corpus", "scripts", "lakefile.toml", "lean-toolchain"]
        if subprocess.run(["git", "diff", "--quiet", "HEAD", "--", *inputs], cwd=ROOT).returncode:
            parser.error("commit the effective detector inputs before verifying a conclusions fingerprint")
    if args.source_and_model_only and args.conclusions is not None:
        parser.error("choose explicit source/model-only or a Norm conclusions artifact")
    if not args.source_and_model_only and not conclusions_fresh(report):
        if args.conclusions is not None or args.check:
            parser.error("NormVerify conclusions are stale; regenerate before export")
        report = BUILD / "review-norm-conclusions.json"
        if not conclusions_fresh(report):
            BUILD.mkdir(exist_ok=True)
            subprocess.run([sys.executable, "scripts/build_norm_verify.py", "--report",
                            "--conclusions-output", str(report)], cwd=ROOT, check=True)
        if not conclusions_fresh(report):
            parser.error("generated NormVerify conclusions are stale")
    modules = [m for m in discover_cnlaw_modules(ROOT) if m.startswith("CnLaw.Semantics.")]
    if args.module:
        if not set(args.module) <= set(modules):
            parser.error("requested module is absent from the Semantics inventory")
        modules = args.module
    data = None if args.source_and_model_only else json.loads(report.read_text(encoding="utf-8"))
    packet = build(sorted(set(modules)), data)
    if args.include_stored_norms:
        packet["normRecords"] = compiled_norm_records(packet["readings"])
    output_file(args.output, dump(packet), check=args.check)
    if args.html:
        output_file(args.html, render_html(packet), check=args.check)
    print(f'{len(packet["readings"])} compiled readings, {len(packet["findings"])} reported findings/states')


if __name__ == "__main__":
    main()
