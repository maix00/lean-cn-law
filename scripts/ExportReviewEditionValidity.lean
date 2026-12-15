import Lean
import CnLaw.Semantics.Constitution.GeneralPrinciples.StateOrgans
import CnLaw.Semantics.Constitutional.EthnicUnity.Editions
import CnLaw.Semantics.Constitutional.Legislation.Editions
import CnLaw.Semantics.Social.LaborContract.Editions

open Lean CnLaw.Edition

private def reasonKey : EndReason → String
  | .superseded => "superseded"
  | .repealed => "repealed"
  | .expired => "expired"

private def editionRow (ref : Reference) (window : CnLaw.TemporalValidity.ProvisionWindow)
    (source : String) : Json :=
  Json.mkObj [
    ("law", toJson ref.instrument),
    ("edition", toJson ref.key),
    ("firstDay", toJson window.begins),
    ("endDay", toJson (window.ending.map Prod.fst)),
    ("endReason", toJson (window.ending.map (reasonKey ∘ Prod.snd))),
    ("source", toJson source)]

private def exportFamily [DecidableEq α] (family : Family α) (source : String) :
    List Json :=
  family.registered.filterMap fun (edition, named) => do
    let v ← family.pinnedText edition
    return editionRow named.reference v.validityWindow source

private def constitutionRows : List Json := Id.run do
  let mut rows := []
  for (edition, window, source) in CnLaw.Semantics.Constitution.constitutionEditionWindows do
    let some ref := CnLaw.Semantics.Constitution.constitutionFamily.reference? edition
      | panic! "Constitution validity window without a registered edition identity"
    rows := editionRow ref window source :: rows
  return rows.reverse

private def provisionRows (rows : List (CnLaw.LawSource.Provision × CnLaw.TemporalValidity.ProvisionWindow))
    (source : String) : List Json :=
  rows.filterMap fun (address, window) => do
    let .registered instrument := address.law | none
    let .provision _ article path := window.scope | none
    if article != address.article then none else
      let (base, suffix) := match article.extension with
        | .plain => (toJson article.base, toJson (0 : Nat))
        | .inserted n _ => (toJson article.base, toJson n)
        | .dotted digits _ => (toJson (toString article.base ++ "." ++ digits), toJson (0 : Nat))
      some <| Json.mkObj [
        ("law", toJson instrument), ("edition", toJson address.edition),
        ("article", base), ("suffix", suffix), ("path", toJson path),
        ("firstDay", toJson window.begins), ("endDay", toJson (window.ending.map Prod.fst)),
        ("endReason", toJson (window.ending.map (reasonKey ∘ Prod.snd))), ("source", toJson source)]

private def editionRows : List Json :=
  constitutionRows ++
  exportFamily CnLaw.Semantics.Constitutional.EthnicUnity.Editions.ethnicUnityFamily
    "CnLaw/Semantics/Constitutional/EthnicUnity/Editions.lean" ++
  exportFamily CnLaw.Semantics.Constitutional.Legislation.Editions.legislationFamily
    "CnLaw/Semantics/Constitutional/Legislation/Editions.lean" ++
  exportFamily CnLaw.Semantics.Social.LaborContract.Editions.laborContractFamily
    "CnLaw/Semantics/Social/LaborContract/Editions.lean"


#eval IO.println <| Json.compress <| Json.mkObj [
  ("editions", toJson editionRows),
  ("provisions", toJson <| provisionRows
    CnLaw.Semantics.Constitution.StateInstitutions.article1ContinuingProvision
    "https://www.gov.cn/gongbao/shuju/1982/gwyb198220.pdf#page=3")]
