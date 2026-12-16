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

private def constitutionRows : List Json :=
  let family := CnLaw.Semantics.Constitution.constitutionFamily
  let witnesses := CnLaw.Semantics.Constitution.constitutionEditionWindows
  family.registered.filterMap fun (edition, named) => do
    let window ← family.windowFor? witnesses named.reference
    let cited := (witnesses.find? fun w => w.edition == edition).map (·.source)
    return editionRow named.reference window (cited.getD "CnLaw/Semantics/Constitution/Editions.lean")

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


#eval
  let article := CnLaw.Semantics.Constitution.StateInstitutions.stateStatusArticle
  let cited := article.editions.head?.bind fun first =>
    (article.evidence.find? fun w => w.edition == first).map (·.source)
  IO.println <| Json.compress <| Json.mkObj [
    ("editions", toJson editionRows),
    ("provisions", toJson <| provisionRows article.continuity
      (cited.getD "CnLaw/Semantics/Constitution/Editions.lean"))]
