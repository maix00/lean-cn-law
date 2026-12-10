import json
import pathlib
import sys
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))
from build_skeleton import render_versions


class VersionGenerationTests(unittest.TestCase):
    def setUp(self):
        self.manifest = json.loads((ROOT / "corpus/manifest.json").read_text(encoding="utf-8"))

    def test_real_history(self):
        result = render_versions(self.manifest)
        self.assertIn('version := "labor_contract_law_2007", article := 57', result)
        self.assertNotIn("parentLawId", result)

    def test_unknown_provision(self):
        self.manifest["events"][1]["edits"]["amend"][0]["article"] = 9999
        with self.assertRaises(ValueError):
            render_versions(self.manifest)

    def test_invalid_parent(self):
        self.manifest["corpora"][0]["parent_law_id"] = "missing"
        with self.assertRaises(ValueError):
            render_versions(self.manifest)

    def test_merge_paths(self):
        event = self.manifest["events"][1]
        event["edits"] = {"merge": [{
            "before": [{"version": "labor_contract_law_2007", "article": 14,
                        "path": "2/1"},
                       {"version": "labor_contract_law_2007", "article": 14,
                        "path": "2/2"}],
            "after": [{"version": "labor_contract_law", "article": 14,
                       "path": "2/3"}]
        }]}
        result = render_versions(self.manifest)
        self.assertIn('path := "2/3"', result)
        event["edits"]["merge"][0]["after"][0]["path"] = "2/99"
        with self.assertRaises(ValueError):
            render_versions(self.manifest)

    def test_missing_date(self):
        self.manifest["events"][1]["effective_date"] = "2012-12-28"
        with self.assertRaises(ValueError):
            render_versions(self.manifest)

if __name__ == "__main__":
    unittest.main()
