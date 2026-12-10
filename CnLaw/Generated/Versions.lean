import CnLaw.Kernel.Version

/-! 由语料清单自动生成的版本及立法事件。 -/

namespace CnLaw.Generated
open Std.Time

def versions : List Version := [
  { id := "labor_contract_law", versionDate := date("2012-12-28"), effective := date("2013-07-01") },
  { id := "labor_contract_law_impl", versionDate := date("2008-09-18"), effective := date("2008-09-18") },
  { id := "income_tax_law", versionDate := date("2018-08-31"), effective := date("2019-01-01") },
  { id := "income_tax_impl", versionDate := date("2018-12-18"), effective := date("2019-01-01") },
  { id := "civil_code_succession", versionDate := date("2020-05-28"), effective := date("2021-01-01") },
  { id := "civil_code_succession_interp1", versionDate := date("2020-12-29"), effective := date("2021-01-01") },
  { id := "enterprise_bankruptcy_law", versionDate := date("2006-08-27"), effective := date("2007-06-01") },
  { id := "labor_dispute_interp1", versionDate := date("2020-12-29"), effective := date("2021-01-01") },
  { id := "labor_dispute_interp2", versionDate := date("2025-07-31"), effective := date("2025-09-01") },
  { id := "public_institution_service_reply", versionDate := date("2026-07-29"), effective := date("2026-07-30") },
  { id := "trade_union_law_interp", versionDate := date("2020-12-29"), effective := date("2021-01-01") },
  { id := "work_injury_admin_interp", versionDate := date("2014-06-18"), effective := date("2014-09-01") },
  { id := "public_institution_personnel_interp", versionDate := date("2003-08-27"), effective := date("2003-09-05") },
  { id := "civil_code_time_effect", versionDate := date("2020-12-14"), effective := date("2021-01-01") },
  { id := "civil_code_general_interp", versionDate := date("2021-12-30"), effective := date("2022-03-01") },
  { id := "civil_code_property_interp1", versionDate := date("2020-12-25"), effective := date("2021-01-01") },
  { id := "civil_code_security_interp", versionDate := date("2020-12-25"), effective := date("2021-01-01") },
  { id := "civil_code_contract_general_interp", versionDate := date("2023-05-23"), effective := date("2023-12-05") },
  { id := "civil_code_family_interp2", versionDate := date("2024-11-25"), effective := date("2025-02-01") },
  { id := "civil_code_family_interp1", versionDate := date("2020-12-25"), effective := date("2021-01-01") },
  { id := "civil_code_tort_interp1", versionDate := date("2023-12-18"), effective := date("2024-09-27") },
  { id := "civil_criminal_overlap", versionDate := date("2025-08-25"), effective := date("2026-09-22") },
  { id := "ecological_tort_interp", versionDate := date("2026-07-27"), effective := date("2026-08-15") },
  { id := "ecological_punitive_interp", versionDate := date("2026-07-27"), effective := date("2026-08-15") },
  { id := "construction_contract_interp2", versionDate := date("2026-03-17"), effective := date("2026-06-30") },
  { id := "traffic_accident_interp2", versionDate := date("2025-12-23"), effective := date("2026-06-30") },
  { id := "ip_punitive_interp", versionDate := date("2026-04-07"), effective := date("2026-05-01") },
  { id := "mineral_resources_interp", versionDate := date("2025-12-13"), effective := date("2026-02-01") },
  { id := "bride_price_rules", versionDate := date("2023-11-13"), effective := date("2024-02-01") },
  { id := "personal_injury_interp", versionDate := date("2022-02-15"), effective := date("2022-05-01") },
  { id := "online_consumer_interp1", versionDate := date("2022-02-15"), effective := date("2022-03-15") },
  { id := "facial_recognition_rules", versionDate := date("2021-06-08"), effective := date("2021-08-01") },
  { id := "construction_contract_interp1", versionDate := date("2020-12-25"), effective := date("2021-01-01") },
  { id := "civil_limitation_interp", versionDate := date("2020-12-23"), effective := date("2021-01-01") },
  { id := "sale_contract_interp", versionDate := date("2020-12-23"), effective := date("2021-01-01") },
  { id := "private_lending_interp", versionDate := date("2020-12-23"), effective := date("2021-01-01") },
  { id := "condominium_ownership_interp", versionDate := date("2020-12-23"), effective := date("2021-01-01") },
  { id := "property_service_interp", versionDate := date("2020-12-23"), effective := date("2021-01-01") },
  { id := "traffic_accident_interp1", versionDate := date("2020-12-23"), effective := date("2021-01-01") },
  { id := "labor_contract_law_2007", versionDate := date("2007-06-29"), effective := date("2008-01-01") },
  { id := "labor_contract_law_amendment_2012", versionDate := date("2012-12-28"), effective := date("2013-07-01") },
]

def events : List LawEvent := [
  { kind := .commence, effective := date("2008-01-01"), before := [], after := ["labor_contract_law_2007"], decision := none, edits := [
  ] },
  { kind := .amend, effective := date("2013-07-01"), before := ["labor_contract_law_2007"], after := ["labor_contract_law"], decision := some "labor_contract_law_amendment_2012", edits := [
    { kind := .amend, before := [{ version := "labor_contract_law_2007", article := 57, path := "" }], after := [{ version := "labor_contract_law", article := 57, path := "" }], basisItem := some 1 },
    { kind := .amend, before := [{ version := "labor_contract_law_2007", article := 63, path := "" }], after := [{ version := "labor_contract_law", article := 63, path := "" }], basisItem := some 2 },
    { kind := .amend, before := [{ version := "labor_contract_law_2007", article := 66, path := "" }], after := [{ version := "labor_contract_law", article := 66, path := "" }], basisItem := some 3 },
    { kind := .amend, before := [{ version := "labor_contract_law_2007", article := 92, path := "" }], after := [{ version := "labor_contract_law", article := 92, path := "" }], basisItem := some 4 },
  ] },
]

end CnLaw.Generated
