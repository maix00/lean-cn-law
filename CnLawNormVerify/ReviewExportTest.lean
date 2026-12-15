import CnLawNormVerify.ReviewExport

open Lean
namespace ReviewProjectionTest

structure Payload where
  identifier : Nat
  checked : identifier = identifier

structure Envelope where
  payload : Payload
  accepted : Nat → Prop

abbrev View := Envelope

def value : View := ⟨⟨41, rfl⟩, fun n => n > 0⟩
def invariant (n : Nat) (_premise : n > 0) : Nat := n
def proposition (n : Nat) : Prop := n > 0 → n ≠ 0
theorem claim : True := trivial

private def has (json : Json) (text : String) : Bool :=
  (json.compress.splitOn text).length > 1

#eval show MetaM Unit from do
  let record ← reviewValueProjection (mkConst ``value)
  unless has record "\"payload\"" && has record "\"identifier\"" &&
      has record "\"41\"" && has record "\"accepted\"" && !has record "\"checked\"" do
    throwError "wrong record shape: {record.compress}"
  let function ← reviewValueProjection (mkConst ``invariant)
  unless has function "\"function\"" && has function "\"premise\":true" && has function "\"result\":\"Nat\"" do
    throwError "wrong function shape: {function.compress}"
  let conditional ← reviewValueProjection (mkApp (mkConst ``proposition) (mkNatLit 2))
  unless has conditional "\"proposition\"" && has conditional "\"premise\":true" do
    throwError "wrong proposition shape: {conditional.compress}"
  unless (← reviewValueProjection (mkConst ``claim)) == Json.null do
    throwError "proof content should not be projected"

end ReviewProjectionTest
