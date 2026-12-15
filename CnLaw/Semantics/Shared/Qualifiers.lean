import CnLaw.Kernel.LegalModel
import CnLaw.Kernel.LegalModel.Attributes

namespace CnLaw.Semantics.Shared.Qualifiers
open CnLaw.LegalModel

/-- 共用的限定词身份，不在这里规定任何特定法源的含义。 -/
inductive QualifierKind where
  | foundation
  | fundamental
  | mostEssential
  deriving DecidableEq

@[legal_auxiliary "限定词保留稳定身份，复用按时点筛选有据解释的接口"]
abbrev TemporalQualifier := TemporalConcept QualifierKind

end CnLaw.Semantics.Shared.Qualifiers
