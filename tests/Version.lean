import CnLaw.Generated.Versions

open CnLaw Std.Time

private def ids := ["labor_contract_law_2007", "labor_contract_law"]
private def activeIds (d : PlainDate) :=
  (versionsAt Generated.versions Generated.events ids d).map (·.id)

example : activeIds (date("2007-12-31")) = [] := by decide +kernel
example : activeIds (date("2013-06-30")) = ["labor_contract_law_2007"] := by decide +kernel
example : activeIds (date("2013-07-01")) = ["labor_contract_law"] := by decide +kernel

example : successors Generated.events ⟨"labor_contract_law_2007", 57, ""⟩ =
    [⟨"labor_contract_law", 57, ""⟩] := by decide +kernel

example : predecessors Generated.events ⟨"labor_contract_law", 57, ""⟩ =
    [⟨"labor_contract_law_2007", 57, ""⟩] := by decide +kernel

private def oldA : Version := ⟨"a", date("2000-01-01"), date("2000-01-01")⟩
private def oldB : Version := ⟨"b", date("2000-01-01"), date("2000-01-01")⟩
private def mergeEvent : LawEvent :=
  { kind := .amend, effective := date("2020-01-01"), before := ["a", "b"], after := ["c"],
    edits := [{ kind := .merge, before := [⟨"a", 1, "2"⟩, ⟨"b", 2, "1/2"⟩], after := [⟨"c", 3, ""⟩] }] }
example : predecessors [mergeEvent] ⟨"c", 3, ""⟩ =
    [⟨"a", 1, "2"⟩, ⟨"b", 2, "1/2"⟩] := by decide +kernel
example : oldA.statusAt [mergeEvent] (date("2020-01-01")) = .amended := by decide +kernel
example : oldB.statusAt [mergeEvent] (date("2019-12-31")) = .inForce := by decide +kernel
example : oldA.statusAt [{ kind := .repeal, before := ["a"], effective := date("2020-01-01") }]
    (date("2020-01-01")) = .repealed := by decide +kernel
example : oldA.statusAt [{ kind := .expire, before := ["a"], effective := date("2020-01-01") }]
    (date("2020-01-01")) = .expired := by decide +kernel
