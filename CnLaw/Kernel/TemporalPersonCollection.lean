import CnLaw.Kernel.Objects
import CnLaw.Kernel.LegalModel

namespace CnLaw.Objects
open CnLaw.LegalModel

/-- 群体身份不变；各时点的成员属性是人的谓词，不是组织或成员名单。 -/
abbrev TemporalPersonCollection (Instant CollectionId : Type) :=
  TemporalObject Instant CollectionId Unit (PersonId → Prop) CnLaw.LawSource.SourceText

/-- 只有唯一适用的记录给出成员范围。缺项或多项未决都不是空集合。 -/
def TemporalPersonCollection.membersAt [DecidableEq CollectionId]
    (collection : TemporalPersonCollection Instant CollectionId)
    (readingApplies : ConceptReading → Instant → Bool) (instant : Instant) :
    Option (PersonId → Prop) :=
  match collection.attributesAt readingApplies () instant with
  | [record] => some record.value
  | _ => none

end CnLaw.Objects
