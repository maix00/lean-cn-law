from pathlib import Path
import json
import unittest
import sys
from tempfile import TemporaryDirectory

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from formalization_review import ROOT, SNAPSHOT, anchors_for, attach_field_provenance, canonical, render_outputs, unique_span
from formalization_review import attach_retained_start, attach_review_validity, attach_review_items


from formalization_review import display_readings
from overlay_compiled_ordered_review import covers_quote


class InterpretationConversionTest(unittest.TestCase):
    def test_scope_is_projected_from_its_own_compiled_card(self):
        source = dict(paragraph="q", quotation="abc", registration="registered")
        parent_scope = [dict(label="parent", description="whole statement")]
        entry_scope = [dict(label="actor", description="individual criterion")]
        option_scope = [dict(label="date", description="candidate condition")]
        entries = [dict(term=x, category="kind", explanation="role", valueType="Type", values=["value"])
                   for x in "abc"]
        entries[0]["scopeFacets"] = []  # default exported array, not an override
        entries[1].update(scopeNote="component", scopeFacets=entry_scope, scopeEffect="expanded", interpretationOptions=["candidate"], aiFields=["scopeNote"])
        entries[2]["scopeFacets"] = entry_scope
        model = dict(declaration="main", source=source, scopeNote="parent", scopeFacets=parent_scope, aiFields=["conclusion"],
                     mappings=[dict(kind="orderedSourceMapping", target="main", declaration="map", entries=entries)])
        option = dict(declaration="candidate", source=source, type="Type", candidateContextType="Ctx",
                      conclusion="candidate", expectedExpression="value", scopeNote="option", scopeFacets=option_scope,
                      scopeEffect="restricted", candidateStatus="unverified", methods=["systematic"], aiFields=["methods"])
        paragraphs = [dict(number="q", text="abc")]
        legacy, scoped, facets_only = display_readings(model, paragraphs, {"candidate": option})
        self.assertEqual((legacy["scopeNote"], legacy["scopeFacets"]), ("parent", parent_scope))
        self.assertEqual((scoped["scopeNote"], scoped["scopeFacets"]), ("component", entry_scope))
        [candidate] = scoped["alternatives"]
        self.assertEqual((candidate["scopeNote"], candidate["scopeFacets"]), ("option", option_scope))
        self.assertNotIn("scopeNote", facets_only)
        self.assertEqual(facets_only["scopeFacets"], entry_scope)
        self.assertEqual(scoped["scopeEffect"], "expanded")
        self.assertEqual(scoped["aiFields"], ["scopeNote"])
        self.assertEqual(candidate["aiFields"], ["methods"])
        type_info = {"kind": "term", "type": "Instant -> Scope", "appliesToAlternatives": True}
        entries[1]["reviewType"] = type_info
        chosen = display_readings(model, paragraphs, {"candidate": option})[1]["alternatives"][0]
        self.assertEqual(chosen["component"]["reviewType"], type_info)
        entries[1]["reviewType"] = {**type_info, "appliesToAlternatives": False}
        chosen = display_readings(model, paragraphs, {"candidate": option})[1]["alternatives"][0]
        self.assertNotIn("reviewType", chosen["component"])
        self.assertNotIn("aiFields", legacy)
        self.assertNotIn("aiFields", facets_only)
        with self.assertRaisesRegex(ValueError, "Invalid compiled AI field provenance"):
            display_readings(model, paragraphs, {"candidate": dict(option, aiFields="methods")})
        self.assertNotIn("candidateStatus", scoped)
        self.assertNotIn("scopeEffect", legacy)
        self.assertEqual((candidate["methods"], candidate["scopeEffect"], candidate["candidateStatus"]),
                         (["systematic"], "restricted", "unverified"))
        with self.assertRaisesRegex(ValueError, "Invalid compiled candidateStatus"):
            display_readings(model, paragraphs, {"candidate": dict(option, candidateStatus="systematic")})
        entries[1]["scopeFacets"] = [{"label": "actor", "description": ""}]
        with self.assertRaisesRegex(ValueError, "Invalid compiled scope facets"):
            display_readings(model, paragraphs, {"candidate": option})

    def test_review_projection_preserves_compiled_fields_and_rejects_duplicates(self):
        source = dict(paragraph="q", quotation="object", registration="registered")
        field = dict(name="item", type="VerifiedKind", value="checkedItem")
        nested = dict(kind="structure", fields=[dict(field, name="key")])
        shape = dict(kind="structure", fields=[dict(field, projection=nested)])
        entry = dict(term="object", category="example", explanation="record",
                     values=["encoded"], valueType="Wrapper",
                     reviewType=dict(kind="term", type="VerifiedObject", projection=shape))
        mapping = dict(kind="orderedSourceMapping", target="decl", declaration="mapping", entries=[entry])
        reading = dict(source=source, declaration="decl", mappings=[mapping])
        paragraphs = [dict(number="q", text="object")]
        [card] = display_readings(reading, paragraphs)
        self.assertEqual(card["component"]["reviewType"]["projection"], shape)
        shape["fields"].append(field)
        with self.assertRaisesRegex(ValueError, "Duplicate Lean projection fields"):
            display_readings(reading, paragraphs)

    def test_review_type_uses_explicit_typed_anchor_not_punctuation(self):
        source = dict(paragraph="p", quotation="甲，乙。", registration="registered")
        entries = [dict(term=word, category="anything", explanation="role",
                        values=["encoded-value"], valueType="Wrapper")
                   for word in ("甲", "，", "乙", "。")]
        entries[2]["reviewType"] = {"kind": "clause", "type": "VerifiedDay → Prop"}
        entries[0]["reviewType"] = {"kind": "term", "type": "VerifiedEntity"}
        mapping = dict(kind="orderedSourceMapping", target="decl", declaration="binding", entries=entries)
        reading = dict(source=source, declaration="decl", mappings=[mapping])
        cards = display_readings(reading, [dict(number="p", text="甲，乙。")])
        self.assertEqual(cards[0]["component"]["reviewType"]["type"], "VerifiedEntity")
        self.assertEqual(cards[2]["component"]["reviewType"]["kind"], "clause")
        self.assertEqual(cards[2]["anchors"][0]["term"], "乙")
        for i in (1, 3):
            self.assertNotIn("reviewType", cards[i]["component"])
        entries[3]["reviewType"] = {"kind": "clause", "type": ""}
        with self.assertRaises(ValueError):
            display_readings(reading, [dict(number="p", text="甲，乙。")])


    def test_overlay_uses_evidence_spans_not_a_sentence_separator(self):
        pinned = [dict(number="x", text="abc!def?")]
        src = dict(paragraph="x", quotation="abc!def?")
        parts = [dict(paragraph="x", quotation="abc!"), dict(paragraph="x", quotation="def?")]
        self.assertTrue(covers_quote(src, parts, pinned))
        self.assertFalse(covers_quote(src, [{**parts[0], "quotation":"abc"}, parts[1]], pinned))

    def test_candidate_is_derived_from_exported_metadata_and_shares_card_shape(self):
        source = dict(law="fixture", edition="rev", article=9, suffix=0, paragraph="q",
                      quotation="term", registration="registered")
        entry = dict(term="term", category="arbitraryRole", explanation="source role",
                     values=["encoded value"], valueType="EncodedType", interpretationOptions=["ref"])
        mapping = dict(kind="orderedSourceMapping", target="main", declaration="mapping", entries=[entry])
        reading = dict(declaration="main", source=source, mappings=[mapping])
        candidate = dict(declaration="ref", source=source, type="ArbitraryRenderedType",
                         candidateContextType="CompiledContext", conclusion="compiled referent",
                         expectedExpression="compiled expr")
        cards = display_readings(reading, [dict(number="q", text="term")], {"ref":candidate})
        self.assertEqual(cards[0]["component"]["roleText"], "source role")
        [option] = cards[0]["alternatives"]
        self.assertEqual(option["component"]["roleText"], cards[0]["component"]["roleText"])
        self.assertEqual(option["component"]["valueType"], "ArbitraryRenderedType")
        with self.assertRaisesRegex(ValueError, "not a compiled candidate"):
            display_readings(reading, [dict(number="q", text="term")],
                             {"ref":{**candidate, "type":"LooksLikeCandidate", "candidateContextType":None}})


class FormalizationReviewTest(unittest.TestCase):
    def test_numbered_items_are_read_from_digest_checked_source(self):
        file = "corpus/constitution-history/edition-2018.txt"
        from hashlib import sha256
        digest = sha256((ROOT/file).read_bytes()).hexdigest()
        loc = {"law":"cn_01_001","edition":"2018-03-11","article":67,"suffix":0}
        first = {"number":"1","text":"全国人民代表大会常务委员会行使下列职权："}
        attach_review_items(ROOT,{"groups":[{"location":loc,"source":{
            "file":file,"sha256":digest,"paragraphs":[first]}}]})
        self.assertEqual(len(first["items"]),22)
        self.assertTrue(first["items"][0].startswith("（一）"))
        self.assertTrue(first["items"][-1].startswith("（二十二）"))

    def test_retained_start_uses_compiled_group_and_leaves_unrecorded_date_empty(self):
        data = json.loads((ROOT / SNAPSHOT).read_bytes())
        attach_review_validity(ROOT, data)
        rows = [r for g in data["groups"] for r in g["readings"]]
        retained = next(r for r in rows if r["declaration"].endswith(".cultureBinding"))
        self.assertEqual(retained["retainedStart"]["edition"], "1982-12-04")
        self.assertIsNone(retained["retainedStart"]["firstDay"])
        old = next(g for g in data["groups"] if g["location"]==
                   {"law":"cn_01_001","edition":"2004-03-14","article":119,"suffix":0})
        self.assertIn("2018-03-11", [w["edition"] for w in old["provisionRetention"]["windows"]])
        self.assertIsNone(old["provisionRetention"]["firstDay"])
        old["source"]["paragraphs"][0]["text"] += "changed"
        attach_review_validity(ROOT,data)
        self.assertNotIn("provisionRetention",old)
        separate = next(r for r in rows if r["declaration"].endswith(".autonomousManagementActionTerms"))
        self.assertNotIn("retainedStart", separate)

    def test_retention_does_not_cross_an_unlisted_intermediate_edition(self):
        loc = {"law":"test", "article":7, "suffix":0, "paragraph":"1", "quotation":"same", "registration":"registered"}
        a, omitted, b = ["2000-01-01","2005-01-01","2010-01-01"]
        row = {"declaration":"origin", "source":dict(loc,edition=b)}
        evidence = [{"kind":"retained", "declaration":"origin", "familyKeys":[a,omitted,b],
                     "versions":[dict(loc,edition=a),dict(loc,edition=b)]}]
        with TemporaryDirectory() as work:
            path=Path(work)/"docs/review/formalization-retention.json"
            path.parent.mkdir(parents=True)
            path.write_text(json.dumps(evidence),encoding="utf-8")
            attach_retained_start(Path(work),{"groups":[{"readings":[row]}]},
                                  {("test",a):{"firstDay":20000102},("test",b):{"firstDay":20100102}}, {})
        self.assertEqual(row["retainedStart"]["edition"],b)
        self.assertEqual(row["retainedStart"]["firstDay"],20100102)

    def test_replayed_articles_use_verified_base_and_amendments(self):
        from formalization_review import corpus_articles
        law, original, cutoff = "cn_01_001", "1982-12-04", "2018-03-11"
        old = [original, "1988-04-12", "1993-03-29", "1999-03-15", "2004-03-14"]
        articles = corpus_articles(ROOT, {(law, ed) for ed in [*old, cutoff]}, replay=True)
        def texts(ed):
            return [p["text"] for p in articles[law, ed, 1, 0]["paragraphs"]]
        for ed in old:
            self.assertEqual(texts(ed), texts(original))
        self.assertEqual(texts(cutoff)[0], texts(original)[0])
        self.assertIn("中国特色社会主义最本质的特征", texts(cutoff)[1])
        self.assertNotIn("中国特色社会主义最本质的特征", texts(original)[1])
        self.assertEqual(articles[law, "1993-03-29", 1, 0]["reconstruction"]["year"], 1993)
        self.assertNotIn("reconstruction", articles[law, "2004-03-14", 1, 0])

    def test_historical_overlay_adds_no_norm_and_resolves_component_retention(self):
        from formalization_review import corpus_articles
        from overlay_compiled_ordered_review import overlay
        law, early, later = "cn_01_001", "1982-12-04", "1988-04-12"
        loc = dict(law=law, edition=later, article=1, suffix=0)
        paragraph = corpus_articles(ROOT, {(law, later)}, replay=True)[law, later, 1, 0]["paragraphs"][1]
        quotation = paragraph["text"].split("。")[0] + "。"
        source = dict(loc, registration="registered", paragraph="2", quotation=quotation)
        binding = dict(kind="reading", source=source, module="test.Law", declaration="oldCase",
                       type="Prop", expectedExpression="True", reviewQuestion="Is this exact?")
        mapping = dict(kind="orderedSourceMapping", module="test.Law", declaration="mapOld",
                       target="oldCase", entries=[dict(term=quotation, category="whole", values=["True"],
                                                      valueType="Prop", explanation="Quoted")])
        retention = [dict(kind="alias", declaration="oldCase", parent="model"),
                     dict(kind="retained", declaration="model", familyKeys=[early,later],
                          versions=[dict(source, edition=early),source])]
        rows = "\n".join(["REVIEW EVIDENCE " + json.dumps(r) for r in [binding,mapping]] +
                         ["REVIEW RETENTION " + json.dumps(r) for r in retention])
        untouched = dict(location=dict(loc,edition="2018-03-11"), lawTitle="宪法",
                         readings=[], norms=[{"mock": "untouched real-snapshot stand-in"}])
        catalog = [dict(law=law,edition=early,firstDay=19821204,endDay=19880412,
                        endReason="superseded",source="validated-window"),
                   dict(law=law,edition=later,firstDay=19880412,endDay=19930329,
                        endReason="superseded",source="validated-window")]
        snapshot = overlay({"groups":[untouched],"sourceRef":"a"*40}, rows, "b"*40, root=ROOT,
                           validity=catalog)
        attach_review_validity(ROOT,snapshot)
        group = next(g for g in snapshot["groups"] if g["location"] == loc)
        self.assertEqual(group["norms"], [])
        self.assertEqual(untouched["norms"], [{"mock": "untouched real-snapshot stand-in"}])
        self.assertEqual(group["source"]["paragraphs"][1]["text"],paragraph["text"])
        self.assertEqual(group["readings"][0]["retainedStart"]["firstDay"], 19821204)
        self.assertEqual(group["editionValidity"]["firstDay"], 19880412)
        self.assertEqual(group["reviewQuestions"][0]["sourceKind"], "independently-reconstructed")
        # The retained fragment does not establish any whole-article continuation.
        self.assertNotIn("provisionRetention",group)

    def test_review_validity_uses_exact_edition_and_provision_scope(self):
        def group(law, edition, article):
            return {"location":{"law":law, "edition":edition, "article":article, "suffix":0}}
        old = group("cn_01_001", "2004-03-14", 119)
        historical = group("cn_01_001", "1993-03-29", 119)
        new = group("legislation_law", "2023-03-13", 4)
        partial_record = next(x for x in json.loads((ROOT/"docs/review/formalization-validity.json").read_bytes())["provisions"]
                              if x["law"]=="labor_dispute_interp1" and x["article"]==32)
        partial = group(partial_record["law"],partial_record["edition"],32)
        attach_review_validity(ROOT, {"groups":[old,historical,new,partial]})
        self.assertEqual(old["editionValidity"]["endDay"],20180311)
        self.assertEqual(old["editionValidity"]["endReason"],"superseded")
        self.assertNotIn("provisionValidity",old)
        self.assertNotIn("editionValidity",historical)
        self.assertEqual(new["editionValidity"]["firstDay"],20230315)
        self.assertNotIn("provisionValidity",partial)
        self.assertEqual(partial["provisionValidityDetails"][0]["path"],[1])

    def test_ai_provenance_requires_exact_field_value(self):
        data = json.loads((ROOT / SNAPSHOT).read_bytes())
        rows = [r for group in data["groups"] for r in group["readings"]]
        candidates = [r for r in rows if r["declaration"].endswith("autonomousManagementActionTerms")]
        candidate = candidates[0]
        candidate["fieldProvenance"] = {"conclusion": {"kind": "ai"}}
        attach_field_provenance(ROOT, data)
        self.assertEqual(set(candidate["fieldProvenance"]), {"expectedExpression"})
        self.assertEqual(candidate["fieldProvenance"]["expectedExpression"]["kind"], "ai")
        candidate["expectedExpression"] += "changed"
        attach_field_provenance(ROOT, data)
        self.assertNotIn("fieldProvenance", candidate)

    def test_repeated_terms_only_map_within_unique_enclosing_quote(self):
        term = "批准"
        reading = {"declaration": "A", "source": {
            "registration": "registered", "paragraph": "1", "quotation": "乙批准"},
            "mappings": [{"declaration": "Map", "target": "A",
                          "entries": [{"term": term, "values": ["actualValue"]}]}]}
        result = anchors_for(reading, [{"number": "1", "text": "甲批准、乙批准"}])
        self.assertEqual((result[0]["start"], result[0]["end"]), (5, 7))
        self.assertEqual(result[0]["values"], ["actualValue"])
        reading["source"]["quotation"] = term
        self.assertEqual(anchors_for(reading, [{"number": "1", "text": "甲批准、乙批准"}]), [])
        self.assertIsNone(unique_span("aaa", "aa"))

    def test_published_snapshot_spans_and_values(self):
        raw = (ROOT / SNAPSHOT).read_bytes()
        s = json.loads(raw)
        self.assertEqual(raw, canonical(s).encode("utf-8"))
        self.assertEqual(s["conclusionsStatus"], "not-loaded")
        count = 0
        for g in s["groups"]:
            source = g["source"] or {}
            questions = {q["paragraph"]: q for q in g["reviewQuestions"]}
            for reading in g["readings"]:
                spans = [{k: v for k, v in a.items() if k != "pointId"} for a in reading["anchors"]]
                self.assertEqual(spans, anchors_for(reading, source.get("paragraphs", [])))
                for a in reading["anchors"]:
                    self.assertTrue(a["values"])
                    q = questions[a["paragraph"]]
                    self.assertTrue(q["manifest"]["demo"])
                    self.assertEqual(q["manifest"]["schema"], "review-points/1")
                    pt = next(p for p in q["manifest"]["points"] if p["id"] == a["pointId"])
                    self.assertEqual(pt["anchors"], [{"field": "quote", "quote": a["term"], "start": a["start"]}])
                    self.assertEqual(q["question"]["quote"][a["start"]:a["end"]], a["term"])
                    count += 1
        self.assertGreater(count, 0)

    def test_constitution_election_roles_have_independent_checked_spans(self):
        snapshot = json.loads((ROOT / SNAPSHOT).read_bytes())
        group = next(g for g in snapshot["groups"] if
                     (g["location"]["article"], g["location"]["edition"]) == (111, "2018-03-11"))
        actual = next(r for r in group["readings"] if r["declaration"].endswith(".grassrootsSeats"))
        spans = {a["term"]: (a["start"], a["end"], a["values"][0].split(".")[-1])
                 for a in actual["anchors"] if a.get("subjectProjection")}
        self.assertEqual(spans, {"主任": (50, 52, "chair"), "副主任": (53, 56, "deputyChair"),
                                 "委员": (57, 59, "member")})

    def test_compiled_organization_names_and_manner_phrase(self):
        snapshot = json.loads((ROOT / SNAPSHOT).read_bytes())
        spans = [(g["location"]["article"], a) for g in snapshot["groups"]
                 for r in g["readings"] for a in r["anchors"]]
        self.assertTrue(any(n == 111 and a["term"] == "居民委员会" and
                            a.get("category") == "organization" and "prc.residents_committee" in a["values"][0]
                            for n, a in spans))
        self.assertTrue(any(n == 119 and a["term"] == "自主地管理本地方的" and
                            "Action.manage" in a["values"][0] and "Manner.autonomous" in a["values"][0]
                            for n, a in spans))

    def test_ordinary_models_and_separate_action_and_manner_are_reviewable(self):
        snapshot = json.loads((ROOT / SNAPSHOT).read_bytes())
        ordinary = 0
        for g in snapshot["groups"]:
            for r in g["readings"]:
                model = r.get("modelReview")
                if not model:
                    continue
                q = next(q for q in g["reviewQuestions"] if q["paragraph"] == model["paragraph"])
                points = {pt["id"]: pt for pt in q["manifest"]["points"]}
                self.assertIn(model["pointId"], points)
                self.assertEqual(q["question"]["quote"][model["start"]:model["end"]], r["source"]["quotation"])
                self.assertTrue(r["methods"])
                ordinary += 1
        self.assertGreater(ordinary, 0)
        group = next(g for g in snapshot["groups"] if
                     (g["location"]["article"], g["location"]["edition"]) == (119, "2018-03-11"))
        actual = {a["term"]: (a.get("category"), a["values"][0]) for r in group["readings"] for a in r["anchors"]
                  if r["declaration"].endswith(("autonomousManagementActionTerms", "autonomousManagementAdverbTerms"))}
        self.assertEqual(set(actual), {"管理", "自主地"})
        self.assertEqual(actual["管理"][0], "action")
        self.assertTrue(actual["管理"][1].endswith(".Action.manage"))
        self.assertEqual(actual["自主地"][0], "manner")
        self.assertTrue(actual["自主地"][1].endswith(".Manner.autonomous"))

    def test_actual_norms_are_distinct_from_formalizations(self):
        snapshot = json.loads((ROOT / SNAPSHOT).read_bytes())
        group = next(g for g in snapshot["groups"] if
                     (g["location"]["article"], g["location"]["edition"]) == (119, "2018-03-11"))
        records = group["norms"]
        self.assertTrue(records)
        model_keys = {r["modelReview"]["pointId"] for r in group["readings"] if r.get("modelReview")}
        norm_keys = {r["modelReview"]["pointId"] for r in records if r.get("modelReview")}
        self.assertTrue(model_keys and norm_keys)
        self.assertFalse(model_keys & norm_keys)
        for row in records:
            n = row["norm"]
            self.assertEqual(n["kind"], "norm")
            self.assertEqual(n["edition"], group["location"]["edition"])
            self.assertEqual(n["location"]["article"], 119)
            self.assertEqual(set(n["fields"]), {"kind", "who", "what", "cond", "exc", "when", "amt", "scope", "refs", "quote"})
            self.assertTrue(n["fingerprint"])

    def test_workbench_preserves_original_shell_and_uses_no_demo_opinions(self):
        from render_zhang_formalization import CROSS_DATA, material, render_zhang
        data = json.loads((ROOT / SNAPSHOT).read_bytes())
        batch, index = material(data)
        rows = [q for b in batch["batches"] for q in b["questions"]]
        self.assertEqual(len(rows), len(data["groups"]))
        self.assertEqual(set(index), {q["id"] for q in rows})
        self.assertTrue(all(b["demo"] and not b["replay"]["annotations"] for b in batch["batches"]))
        for en in (False, True):
            rendered = render_zhang(ROOT, data, en)
            self.assertIn('id="cross-review"', rendered)
            self.assertIn('class="cr-header', rendered)
            self.assertIn('id="formalization-cross-index"', rendered)
            self.assertEqual(json.loads(CROSS_DATA.search(rendered)[2]), batch)

    def test_online_and_portable_routes(self):
        live = dict(render_outputs(ROOT))
        self.assertIn(ROOT / "site/formalization-evidence.json", live)
        self.assertIn('href="../assets/formalization-review.css"',
                      live[ROOT / "site/en/formalization-review.html"])
        portable = dict(render_outputs(ROOT, Path("preview")))
        page = portable[Path("preview/formalization-review.html")]
        self.assertIn('id="formalization-data"', page)
        self.assertNotIn('src="assets/formalization-review.js"', page)
