import CnLaw.Kernel.LegalModel.Attributes

/-!
# 政治概念与基础关系

只给出概念身份和可复用关系，不规定任何国家的制度，也不规定人的归属。
同名概念在不同法源中的范围、事实及法律效果分别核对。
-/

namespace CnLaw.Semantics.Shared.PoliticalConcepts
open CnLaw.Organization

@[legal_auxiliary "政治思想的共享概念，不断言任何国家奉行特定主义"]
inductive IdeologyId where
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

@[legal_auxiliary "在特定组织名下赋予制度地位的共享限定"]
inductive SystemRole where
  | fundamental | inUse
  deriving DecidableEq, Repr

/-- 具体制度有独立身份；不能用思想类别或国家名代替。 -/
@[legal_auxiliary "具体制度的标识，不把身份等同于制度类别"]
structure PoliticalSystemId where
  key : String
  deriving DecidableEq, Repr

@[legal_auxiliary "全部主义共用同一时变概念接口，直接绑定既有解释"]
abbrev Ideology := CnLaw.LegalModel.TemporalConcept IdeologyId

@[legal_auxiliary "由成员谓词表示的制度集合；不预设成员名单"]
abbrev PoliticalSystemSet := PoliticalSystemId → Prop

@[legal_auxiliary "政治制度类别的时变概念，不把类别误作某个国家某日的具体制度"]
abbrev PoliticalSystemConcept := CnLaw.LegalModel.TemporalConcept PoliticalSystem

/-- 制度归类是另一个有独立法源的模型，类型关联到所采用的解释，
    不把成员判据硬塞进通用解释结构。 -/
@[legal_auxiliary "指定解释下的制度归类模型，独立保存归类判据的法源"]
structure SystemClassification (meaning : CnLaw.LegalModel.ConceptReading) where
  criterion : CnLaw.LegalModel PoliticalSystemSet

@[legal_auxiliary "保留原集合条件并追加限定，所得集合包含在原集合中"]
def PoliticalSystemSet.restrict (family : PoliticalSystemSet) (condition : PoliticalSystemId → Prop) :
    PoliticalSystemSet :=
  fun system => family system ∧ condition system

@[legal_auxiliary "限制所得集合是原集合的子集"]
theorem PoliticalSystemSet.restrict_subset (family : PoliticalSystemSet)
    (condition : PoliticalSystemId → Prop) :
    ∀ id, family.restrict condition id → family id :=
  fun _ membership => membership.1

@[legal_auxiliary "把制度集合按其具有的主义性质筛出子集；不决定成员事实"]
structure IdeologicalSystemClass where
  category : PoliticalSystem
  requiredProperty : IdeologyId
  deriving DecidableEq, Repr

@[legal_auxiliary "制度类别的外延是满足该主义性质的制度子集"]
def IdeologicalSystemClass.members (cls : IdeologicalSystemClass) (systems : PoliticalSystemSet)
    (hasProperty : PoliticalSystemId → IdeologyId → Prop) : PoliticalSystemSet :=
  systems.restrict (fun id => hasProperty id cls.requiredProperty)

@[legal_auxiliary "筛出的制度子集包含于制度全集"]
theorem IdeologicalSystemClass.members_subset (cls : IdeologicalSystemClass) (systems : PoliticalSystemSet)
    (hasProperty : PoliticalSystemId → IdeologyId → Prop) :
    ∀ id, cls.members systems hasProperty id → systems id :=
  systems.restrict_subset _

@[legal_auxiliary "社会主义制度类：类别键用于兼容，成员由社会主义性质决定"]
def socialistSystemClass : IdeologicalSystemClass := ⟨.socialistSystem, .socialism⟩

@[legal_auxiliary "按国家与日期指向具体制度；无证据记为 none，不自动补齐"]
abbrev SystemReferenceByDate :=
  OrgId → CnLaw.TemporalValidity.Day → Option PoliticalSystemId

end CnLaw.Semantics.Shared.PoliticalConcepts
