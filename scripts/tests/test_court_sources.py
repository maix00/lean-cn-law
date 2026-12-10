"""Regression fixtures for selecting one official edition from a combined publication."""
from __future__ import annotations

import hashlib
import json
import shutil
import sys
import tempfile
import unittest
from dataclasses import replace
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from civil_sources import civil_self_scopes, verify_civil_corpus
from court_sources import OfficialSource, extract_official_text


HTML = """<div>第一条 域外广告</div><div class="txt_txt">
<p>第一条公告之外的内容</p><p>旧文结尾。</p>
<section><p>根据有关法律，制定本解释。</p><p>一、一般规定</p>
<p>第一条第一个<span>完整</span>条文。<br />继续款，包括标点；</p>
<p>（一）测试项目。</p><p>第二条 本解释自2026年6月30日起施行。</p>
<p>本解释施行后尚未终审的案件，适用本解释。</p></section>
<p>相关链接：不属于规范正文</p></div><footer>末尾索引</footer>"""
SOURCE = OfficialSource(
    url="https://www.court.gov.cn/zixun/xiangqing/1.html",
    start_marker="根据有关法律，制定本解释。",
    end_marker="本解释施行后尚未终审的案件",
)
BODY = (
    "根据有关法律，制定本解释。\n\n"
    "## 一、一般规定\n\n"
    "第一条 第一个完整条文。\n\n继续款，包括标点；\n\n"
    "（一）测试项目。\n\n第二条 本解释自2026年6月30日起施行。\n\n"
    "本解释施行后尚未终审的案件，适用本解释。\n"
)


class CourtSourcesTest(unittest.TestCase):
    def test_slice_preserves_text_and_transition_paragraph(self):
        self.assertEqual(extract_official_text(SOURCE, HTML), BODY)

    def test_pin_rejects_same_structure_with_changed_wording(self):
        pinned = replace(SOURCE, expected_text_sha256=hashlib.sha256(BODY.encode()).hexdigest())
        self.assertEqual(extract_official_text(pinned, HTML), BODY)
        with self.assertRaisesRegex(ValueError, "text drift"):
            extract_official_text(pinned, HTML.replace("适用本解释。", "不适用本解释。"))

    def test_ambiguous_and_missing_markers_fail_closed(self):
        with self.assertRaisesRegex(ValueError, "matches 2"):
            extract_official_text(replace(SOURCE, start_marker="第一条"), HTML)
        with self.assertRaisesRegex(ValueError, "matches 0"):
            extract_official_text(replace(SOURCE, end_marker="不存在的结束段"), HTML)
        scoped = replace(SOURCE, start_marker="第一条", start_occurrence=2)
        self.assertTrue(extract_official_text(scoped, HTML).startswith("第一条 第一个完整条文"))

    def test_no_fallback_to_layout_text_when_body_is_missing(self):
        with self.assertRaisesRegex(ValueError, "No official content body"):
            extract_official_text(SOURCE, HTML.replace("txt_txt", "unrelated"))

    def test_civil_self_scopes_allows_multi_keyword_ecological_punitive(self):
        scopes = civil_self_scopes()
        self.assertEqual(scopes["ecological_punitive_interp"], ["本规定", "本解释"])

    def test_verify_civil_corpus_fail_closed_guards(self):
        root = Path(__file__).resolve().parents[2]
        manifest = json.loads((root / "corpus/manifest.json").read_text(encoding="utf-8"))
        entries = manifest["corpora"]

        with self.assertRaisesRegex(ValueError, "missing from manifest"):
            verify_civil_corpus(root, [e for e in entries if e["id"] != "sale_contract_interp"])

        with self.assertRaisesRegex(ValueError, "Duplicate corpus IDs"):
            verify_civil_corpus(root, entries + [entries[-1]])

        with self.assertRaisesRegex(ValueError, "Succession"):
            verify_civil_corpus(root, [e for e in entries if e["id"] != "civil_code_succession_interp1"])

        with self.assertRaisesRegex(ValueError, "Succession"):
            verify_civil_corpus(root, entries + [{**entries[-1], "id": "civil_code_succession_interp2"}])

        mutated = [dict(e) for e in entries]
        next(e for e in mutated if e["id"] == "sale_contract_interp")["effective_date"] = "1999-01-01"
        with self.assertRaisesRegex(ValueError, "does not match pinned effective_date"):
            verify_civil_corpus(root, mutated)

        with tempfile.TemporaryDirectory() as tmp:
            tmp_root = Path(tmp)
            shutil.copytree(root / "corpus", tmp_root / "corpus")
            target_path = tmp_root / "corpus" / "civil_code_time_effect.md"
            target_path.write_text("<!-- INFO END -->\n\n第一条 已被修改。\n", encoding="utf-8")
            with self.assertRaisesRegex(ValueError, "pinned official text does not match"):
                verify_civil_corpus(tmp_root, entries)


if __name__ == "__main__":
    unittest.main()
