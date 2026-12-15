import CnLaw.Kernel.LegalModel
import CnLaw.Kernel.LegalModel.Attributes

namespace CnLaw.Semantics.Shared.Qualifiers
open CnLaw.LegalModel

/-- 共用的限定词身份，不在这里规定任何特定法源的含义。 -/
inductive QualifierKind where
  | foundation
  | fundamental
  | essential
  deriving DecidableEq

@[legal_auxiliary "限定词保留稳定身份，复用按时点筛选有据解释的接口"]
abbrev TemporalQualifier := TemporalConcept QualifierKind

/-- 程度副词的身份；最高程度不预设比较域、数值刻度或唯一最高项。 -/
inductive DegreeAdverbKind where
  | superlative
  deriving DecidableEq

@[legal_auxiliary "程度副词共用按时点查询解释的机制"]
abbrev TemporalDegreeAdverb := TemporalConcept DegreeAdverbKind

/-- 副词修饰的对象是定性限定词；如何应用仍由具体法源规定。 -/
@[legal_auxiliary "程度词与其修饰的限定词分别绑定，不把组合当作单个词"]
structure DegreeQualification where
  degree : TemporalDegreeAdverb
  qualifier : TemporalQualifier

end CnLaw.Semantics.Shared.Qualifiers
