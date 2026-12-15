import CnLaw.Kernel.LegalModel.Attributes

/-!
# 政治概念与基础关系

只给出概念身份和可复用关系，不规定任何国家的制度，也不规定人的归属。
同名概念在不同法源中的范围、事实及法律效果分别核对。
-/

namespace CnLaw.Semantics.Shared.PoliticalConcepts
open CnLaw.Organization

@[legal_auxiliary "政治思想的共享概念，不断言任何国家奉行特定主义"]
inductive Ideology where
  | socialism | socialismWithChineseCharacteristics
  deriving DecidableEq, Repr

@[legal_auxiliary "政治制度的共享概念，不规定任何国家实行何种制度"]
inductive PoliticalSystem where
  | peoplesDemocraticDictatorship | socialistSystem
  deriving DecidableEq, Repr

@[legal_auxiliary "人的集合的概念分类，不认定其成员或机构身份"]
inductive CollectiveKind where
  | socialClass | alliance
  deriving DecidableEq, Repr

@[legal_auxiliary "跨条文复用的人的集合名称，不给出成员资格或假设两地同名群体相同"]
inductive CollectiveConcept where
  | workerClass | workerPeasantAlliance
  deriving DecidableEq, Repr

@[legal_auxiliary "对概念进行分类，不认定任何人的成员资格"]
def CollectiveConcept.kind : CollectiveConcept → CollectiveKind
  | .workerClass => .socialClass
  | .workerPeasantAlliance => .alliance

/-- “国家”的通用类别键；具体国家身份及原文用词须由专题绑定。 -/
@[legal_auxiliary "可复用的国家类别，不指向任何具体国家"]
def stateOrgType : OrgType := ⟨"state"⟩

@[legal_auxiliary "标记基础限定的通用词义，不赋予权限"]
inductive BasisQualifier where
  | foundation
  deriving DecidableEq, Repr

/-- 有方向的基础关系：区分被说明对象与构成基础的对象。 -/
@[legal_auxiliary "基础关系的两端；成立依据和具体对象由专题确定"]
structure FoundationRelation (Subject Basis : Type) where
  subject : Subject
  basis : Basis
  deriving DecidableEq

/-- A political system and its ideological qualifier are distinct objects. -/
@[legal_auxiliary "制度对象与修饰它的主义；不规定任何国家的制度"]
structure IdeologicallyQualifiedSystem where
  system : PoliticalSystem
  ideology : Ideology
  deriving DecidableEq, Repr

@[legal_auxiliary "在特定组织名下赋予制度地位的共享限定"]
inductive SystemRole where
  | fundamental
  deriving DecidableEq, Repr

end CnLaw.Semantics.Shared.PoliticalConcepts
