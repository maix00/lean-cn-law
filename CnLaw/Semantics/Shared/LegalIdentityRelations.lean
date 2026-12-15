import CnLaw.Kernel.Objects
import CnLaw.Kernel.LegalModel.Attributes

/-! 国籍、组织注册是不同的关系。不给出任何国家的归属或登记认定规则。 -/
namespace CnLaw.Semantics.Shared.LegalIdentityRelations

@[legal_auxiliary "人员与国家之间的国籍关系；不预设单一国籍"]
abbrev Nationality := CnLaw.Objects.PersonId → CnLaw.Organization.OrgId → Prop

@[legal_auxiliary "组织与登记辖域之间的关系；不推定组织身份、注册地或管辖权"]
abbrev OrganizationRegistration := CnLaw.Organization.OrgId → CnLaw.Organization.OrgId → Prop

open CnLaw.LegalModel
open CnLaw.Organization (OrgId FactStatus)
open CnLaw.Objects (PersonId)

/-- 两种具体待核事实；它们可出现在条件性结论，不由调用方改写为任意命题。 -/
inductive IdentityRequirement where
  | organizationRegistration (organization jurisdiction : OrgId)
  | nationality (person : PersonId) (country : OrgId)
  deriving DecidableEq

def IdentityRequirement.holds (registration : OrganizationRegistration) (nationality : Nationality) :
    IdentityRequirement → Prop
  | .organizationRegistration organization jurisdiction => registration organization jurisdiction
  | .nationality person country => nationality person country

/-- 记录是对一个主体、一个辖域和一段时间的证据。
    不同国家的国籍记录独立，不推定国籍唯一。 -/
@[legal_auxiliary "个人国籍与组织登记各自保留按时点的肯定、否定及证据"]
structure IdentityHistory (Instant Source : Type) where
  nationality : List (TemporalProperty Instant PersonId OrgId Bool Source)
  registration : List (TemporalProperty Instant OrgId OrgId Bool Source)

@[legal_auxiliary "缺项或冲突都不能替代明确否定"]
def identityFactStatus : Option Bool → FactStatus
  | some true => .established
  | some false => .negated
  | none => .undetermined

@[legal_auxiliary "国籍查询复用时变对象；按个人、国家和事实时间核对"]
def IdentityHistory.nationalityAt (history : IdentityHistory Instant Source)
    (readingApplies : CnLaw.Interpretation.Reading Source → Instant → Bool)
    (person : PersonId) (country : OrgId) (instant : Instant) : FactStatus :=
  let object : TemporalObject Instant PersonId OrgId Bool Source := ⟨person, [], history.nationality⟩
  identityFactStatus (object.uniqueAttributeAt readingApplies country instant)

@[legal_auxiliary "登记查询复用时变对象；按组织、登记辖域和事实时间核对"]
def IdentityHistory.registrationAt (history : IdentityHistory Instant Source)
    (readingApplies : CnLaw.Interpretation.Reading Source → Instant → Bool)
    (org : OrgId) (jurisdiction : OrgId) (instant : Instant) : FactStatus :=
  let object : TemporalObject Instant OrgId OrgId Bool Source := ⟨org, [], history.registration⟩
  identityFactStatus (object.uniqueAttributeAt readingApplies jurisdiction instant)

@[legal_auxiliary "人的身份属性名称，不等同于自然人的标识或任何群体成员资格"]
inductive PersonStatusKind where
  | worker | peasant
  deriving DecidableEq

@[legal_auxiliary "身份名称稳定，其解释与依据按时点查询"]
abbrev TemporalPersonStatus := TemporalConcept PersonStatusKind

/-- 身份证据是人的时变属性，和群体的成员谓词是不同类型。 -/
abbrev PersonStatusRecord (Instant : Type) :=
  TemporalProperty Instant PersonId PersonStatusKind Bool CnLaw.LawSource.SourceText

@[legal_auxiliary "读取该人该时点的身份记录；缺项或冲突不视为否定"]
def TemporalPersonStatus.statusAt (status : TemporalPersonStatus)
    (records : List (PersonStatusRecord Instant))
    (readingApplies : ConceptReading → Instant → Bool)
    (person : PersonId) (instant : Instant) : FactStatus :=
  identityFactStatus (TemporalProperty.uniqueValueAt records readingApplies person status.id instant)

@[legal_auxiliary "在同一时点合并两个已知的成员范围；未知范围不是空集合"]
def unionPersonRangesAt (left right : Instant → Option (PersonId → Prop))
    (instant : Instant) : Option (PersonId → Prop) := do
  let first ← left instant
  let second ← right instant
  pure (fun person => first person ∨ second person)

example (right : Nat → Option (PersonId → Prop)) (instant : Nat) :
    unionPersonRangesAt (fun _ => none) right instant = none := rfl

-- 合成回归数据，不断言任何现实身份或国籍。
private def identityHistoryFixture : IdentityHistory CnLaw.TemporalValidity.Day Nat :=
  let older := PropertyPeriod.ofDays 20000101 (some 20010101)
  let newer := PropertyPeriod.ofDays 20010101 (some 20020101)
  { nationality := [
      ⟨⟨"person"⟩, ⟨"country"⟩, true, older, .recorded 1⟩,
      ⟨⟨"person"⟩, ⟨"country"⟩, false, newer, .recorded 2⟩]
    registration := [
      ⟨⟨"org"⟩, ⟨"country"⟩, false, older, .recorded 3⟩,
      ⟨⟨"org"⟩, ⟨"country"⟩, true, newer, .recorded 4⟩] }

example : identityHistoryFixture.nationalityAt (fun _ _ => false) ⟨"person"⟩ ⟨"country"⟩
    20000101 = .established := by decide
example : identityHistoryFixture.nationalityAt (fun _ _ => false) ⟨"person"⟩ ⟨"country"⟩
    20010101 = .negated := by decide
example : identityHistoryFixture.nationalityAt (fun _ _ => false) ⟨"person"⟩ ⟨"country"⟩
    20020101 = .undetermined := by decide
example : identityHistoryFixture.registrationAt (fun _ _ => false) ⟨"org"⟩ ⟨"country"⟩
    20000101 = .negated := by decide
example : identityHistoryFixture.registrationAt (fun _ _ => false) ⟨"org"⟩ ⟨"country"⟩
    20010101 = .established := by decide
example : identityHistoryFixture.registrationAt (fun _ _ => false) ⟨"org"⟩ ⟨"country"⟩
    19991231 = .undetermined := by decide
example : identityHistoryFixture.registrationAt (fun _ _ => false) ⟨"org"⟩ ⟨"other-jurisdiction"⟩
    20010101 = .undetermined := by decide
example :
    let conflict := { identityHistoryFixture with nationality :=
      ⟨⟨"person"⟩, ⟨"country"⟩, false, PropertyPeriod.ofDays 20000101 none, .recorded 5⟩ ::
        identityHistoryFixture.nationality }
    conflict.nationalityAt (fun _ _ => false) ⟨"person"⟩ ⟨"country"⟩ 20000101 = .undetermined :=
  by decide

end CnLaw.Semantics.Shared.LegalIdentityRelations
