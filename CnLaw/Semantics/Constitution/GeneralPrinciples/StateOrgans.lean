import CnLaw.Kernel.TemporalPersonCollection
import CnLaw.Semantics.Constitution.StateInstitutions.Organizations
import CnLaw.Semantics.Constitution.StateInstitutions.LocalOrgans.Organization
import CnLaw.Semantics.Shared.ActionVocabulary
import CnLaw.Semantics.Shared.PoliticalConcepts
import CnLaw.Semantics.Shared.LegalIdentityRelations
import CnLaw.Semantics.Shared.StateOrganizations
import CnLaw.Semantics.Shared.Qualifiers

/-!
# 宪法序言、第1—3、29条：政治组织、国家机关的一般分类与武装力量

政治组织的身份不等于国家机关或具体国家职权。序言的原文见证按2018固定正文的
无编号序言段定位；全国结构化抽取尚未覆盖这些段，不冒充 Norm 对照通过。
第2、3条的一般组织和监督关系复用各机关定义，个案产生、负责或监督事实另查。
-/

namespace CnLaw.Semantics.Constitution.StateInstitutions
open CnLaw CnLaw.Organization CnLaw.Semantics.OrganizationAuthority
open CnLaw.Semantics.Constitution.LocalOrgans
open CnLaw.Semantics.Shared.StateOrganizations (PRC)
open CnLaw.Semantics.Shared.Qualifiers (QualifierKind DegreeAdverbKind TemporalQualifier TemporalDegreeAdverb DegreeQualification)

/-! ## 第1条第2款：中国共产党的指称 -/

@[legal_model] def communistPartyId : OrgId := ⟨"cn-cpc"⟩

/-! ## 序言第10、6段：具名统一战线组织和历史叙述中的人民解放军 -/

/-- 序言中的具名组织身份；历史或政治性叙述不形式化为个别强制权限。 -/
@[legal_model] def politicalConsultativeConferenceId : OrgId := ⟨"cn-cppcc"⟩

@[legal_model] def politicalConsultativeConferenceIdentity : LegalModel OrgId :=
  ⟨{ source := constitutionFamily.source .amended2018 ArticleId.body "10" "社会主义的建设事业必须依靠工人、农民和知识分子，团结一切可以团结的力量。在长期的革命、建设、改革过程中，已经结成由中国共产党领导的，有各民主党派和各人民团体参加的，包括全体社会主义劳动者、社会主义事业的建设者、拥护社会主义的爱国者、拥护祖国统一和致力于中华民族伟大复兴的爱国者的广泛的爱国统一战线，这个统一战线将继续巩固和发展。中国人民政治协商会议是有广泛代表性的统一战线组织，过去发挥了重要的历史作用，今后在国家政治生活、社会生活和对外友好活动中，在进行社会主义现代化建设、维护国家的统一和团结的斗争中，将进一步发挥它的重要作用。中国共产党领导的多党合作和政治协商制度将长期存在和发展。"
     methods := [.literal]
     conclusion := "序言明文指称中国人民政治协商会议。"
     scopeNote := "2018年固定正文序言的相应段；全国Norm暂无此定位，不据历史叙述认定个案权限。" }, politicalConsultativeConferenceId⟩

@[legal_model, legal_organization] def politicalConsultativeConferenceNames : IdentityNames politicalConsultativeConferenceIdentity :=
  ⟨["中国人民政治协商会议"], by decide, by decide, by decide, false, []⟩

/-- 序言中的具名组织身份；历史或政治性叙述不形式化为个别强制权限。 -/
@[legal_model] def peoplesLiberationArmyId : OrgId := ⟨"cn-pla"⟩

@[legal_model] def peoplesLiberationArmyIdentity : LegalModel OrgId :=
  ⟨{ source := constitutionFamily.source .amended2018 ArticleId.body "6" "中华人民共和国成立以后，我国社会逐步实现了由新民主主义到社会主义的过渡。生产资料私有制的社会主义改造已经完成，人剥削人的制度已经消灭，社会主义制度已经确立。工人阶级领导的、以工农联盟为基础的人民民主专政，实质上即无产阶级专政，得到巩固和发展。中国人民和中国人民解放军战胜了帝国主义、霸权主义的侵略、破坏和武装挑衅，维护了国家的独立和安全，增强了国防。经济建设取得了重大的成就，独立的、比较完整的社会主义工业体系已经基本形成，农业生产显著提高。教育、科学、文化等事业有了很大的发展，社会主义思想教育取得了明显的成效。广大人民的生活有了较大的改善。"
     methods := [.literal]
     conclusion := "序言明文指称中国人民解放军。"
     scopeNote := "2018年固定正文序言的相应段；全国Norm暂无此定位，不据历史叙述认定个案权限。" }, peoplesLiberationArmyId⟩

@[legal_model, legal_organization] def peoplesLiberationArmyNames : IdentityNames peoplesLiberationArmyIdentity :=
  ⟨["中国人民解放军"], by decide, by decide, by decide, false, []⟩

/-! ## 第2条第2款：共同的国家权力机关指称 -/

/-- 区别全国人大这一具名机关和地方各级人大的机关类别。 -/
@[legal_model] def statePowerOrganRefs : List OrgRef :=
  [.organization npcOrgId,.organizationType localCongressType]

@[legal_model] def statePowerOrganRefsBinding : LegalModel (List OrgRef) :=
  ⟨{ source := constitutionFamily.source .amended2018 2 "2" "人民行使国家权力的机关是全国人民代表大会和地方各级人民代表大会。"
     methods := [.literal,.systematic]
     conclusion := "本款所称人民行使国家权力的机关是全国人大和地方各级人大。"
     scopeNote := "机关相同与实际行权条件分开。"
     supporting := [⟨npcIdentity.reading.source,.relatedProvision,"全国人大身份。 "⟩,
      ⟨localCongressClass.reading.source,.relatedProvision,"地方人大类别。 "⟩] }, statePowerOrganRefs⟩

@[legal_model] def statePowerOrganRefsMapping : LegalModel.EnumerationMapping statePowerOrganRefsBinding :=
  { entries := [("全国人民代表大会",[.organization npcOrgId]),("地方各级人民代表大会",[.organizationType localCongressType])] }

/-! ## 第3条第3款：由人大产生、负责和受监督的机关类别 -/

@[legal_model] def congressAccountableClasses : List OrgType :=
  [stateAdministrativeType,supervisionType,peopleCourtType,peopleProcuratorateType]

@[legal_model] def congressAccountableClassesBinding : LegalModel (List OrgType) :=
  ⟨{ source := constitutionFamily.source .amended2018 3 "3" "国家行政机关、监察机关、审判机关、检察机关都由人民代表大会产生，对它负责，受它监督。"
     methods := [.literal,.systematic]
     conclusion := "四类机关由相应人大产生、对其负责、受其监督。"
     scopeNote := "不将负责、监督和具体任免权限混同；具体对应层级由有关条文及组织法律确定。" }, congressAccountableClasses⟩

@[legal_model] def congressAccountableClassesMapping : LegalModel.EnumerationMapping congressAccountableClassesBinding :=
  { entries := [("国家行政机关",[stateAdministrativeType]),("监察机关",[supervisionType]),
    ("审判机关",[peopleCourtType]),("检察机关",[peopleProcuratorateType])] }

/-! ## 第29条：国家的武装力量类别 -/

/-- 不把武装力量这一宪法概念等同于某一个具名组织或具体行动指令。 -/
@[legal_model] def armedForcesType : OrgType := ⟨"prc.armed_forces"⟩

@[legal_model] def armedForcesIdentity : LegalModel OrgType :=
  ⟨{ source := constitutionFamily.source .amended2018 29 "1" "中华人民共和国的武装力量属于人民。它的任务是巩固国防，抵抗侵略，保卫祖国，保卫人民的和平劳动，参加国家建设事业，努力为人民服务。"
     methods := [.literal]
     conclusion := "武装力量属于人民，是本条概括的组织类别。"
     scopeNote := "不从此条推出某具体单位、具体行动或个人权限。" }, armedForcesType⟩

@[legal_model, legal_organization] def armedForcesNames : IdentityNames armedForcesIdentity :=
  ⟨["中华人民共和国的武装力量","武装力量"], by decide, by decide, by decide, false, []⟩

example : statePowerOrganRefs.contains (.organization npcOrgId) = true := by decide
example : statePowerOrganRefs.contains (.organization stateCouncilOrgId) = false := by decide
example : communistPartyId ≠ politicalConsultativeConferenceId := by decide


/-! ## 第1、2、3条的基本原则
这些是宪法对国家性质、权力来源和组织制度的规范性表述，不把政治原则
变成自动裁判或直接的机关职权。具体组织权限和行使权利的法定程序须由
相应条文、配套法律以及外部事实另行证明。 -/

open CnLaw.LegalModel
open CnLaw.Objects (PersonId TemporalPersonCollection PropertyAttribution PropertyCoordination)
open CnLaw.Semantics.Shared.LegalIdentityRelations (TemporalPersonStatus unionPersonRangesAt)
open CnLaw.Semantics.Shared.ActionVocabulary (Action TemporalAction)
open CnLaw.Semantics.Shared.PoliticalConcepts

@[legal_model] def prcOrgId : OrgId := PRC.id

open CnLaw.TemporalValidity (Day ProvisionWindow)

/-- 第1款、第二款首末句在1982宪法历次修正中沿用，边界取自统一版本数据。 -/
@[legal_auxiliary "第1条保留条文自原版施行日起连续沿用；不包括2018新增的中句"]
def article1RetainedWindow : ProvisionWindow :=
  ⟨enacted1982Window.scope, enacted1982Window.begins, edition2018.ending⟩

private def article1RetainedEditions : List Edition :=
  [.enacted1982, .amended1988, .amended1993, .amended1999, .amended2004, .amended2018]

/-- 条号身份连续，不等于整条措辞从未修正。给条文状态栏使用，不能覆盖分句的施行日。 -/
@[legal_auxiliary "1982宪法第一条在历次修正中沿用该条号；2018新句另有独立窗口"]
def article1ContinuingProvision :
    List (CnLaw.LawSource.Provision × ProvisionWindow) :=
  article1RetainedEditions.map fun edition =>
    let address := (constitutionFamily.source edition 1 "" "" (by cases edition <;> decide)).provision
    (address, { article1RetainedWindow with
      scope := .provision "constitution-history/edition-1982.txt" 1 [] })

private def readingsOfRetainedArticle1 (paragraph : String) (reading : ConceptReading) :
    List ConceptReading :=
  article1RetainedEditions.map fun edition =>
    { reading with source := constitutionFamily.source edition 1 paragraph reading.source.quotation (by cases edition <;> decide) }

@[legal_auxiliary "2018年版第二款完整文本的效力；新增中句不溯及旧版"]
def article1Paragraph2Window : ProvisionWindow := edition2018.validityWindow

@[legal_auxiliary "三句共用的概念解释及其法源效力查询，不提供默认解释"]
structure Article1SystemFacts where
  systems : PoliticalSystemSet
  readings : IdeologyId → List ConceptReading
  classifications : (id : IdeologyId) → (reading : ConceptReading) → List (SystemClassification reading)
  validity : CnLaw.LawSource.Provision → Option ProvisionWindow
  systemAttributes : List (TemporalProperty Day OrgId SystemRole PoliticalSystemId CnLaw.LawSource.SourceText)
  fundamentalSystemSets :
    List (TemporalProperty Day OrgId SystemRole PoliticalSystemSet CnLaw.LawSource.SourceText)

@[legal_auxiliary "把稳定的主义身份与输入的法源解释组成同一时变对象"]
def Article1SystemFacts.ideology (facts : Article1SystemFacts) (id : IdeologyId) : Ideology :=
  ⟨id, facts.readings id⟩

@[legal_auxiliary "按日导出全部适用的概念含义；不选择其中一个"]
def Article1SystemFacts.meaningsAt (facts : Article1SystemFacts) (id : IdeologyId) (day : Day) :
    List ConceptReading :=
  (facts.ideology id).meaningAt facts.validity day

@[legal_auxiliary "在单条归类判据下取得一个集合，不把按日查询的结果列表当作制度类型"]
def Article1SystemFacts.systemsUnder (facts : Article1SystemFacts) (criterion : LegalModel PoliticalSystemSet) :
    PoliticalSystemId → Prop :=
  facts.systems.restrict criterion.expected

@[legal_auxiliary "归类判据本身的法源也必须在该日有效；不能借用概念解释的效力"]
def Article1SystemFacts.systemsForReadingAt (facts : Article1SystemFacts) (id : IdeologyId)
    (reading : ConceptReading) (day : Day) : List (LegalModel PoliticalSystemSet) :=
  ((facts.classifications id reading).map SystemClassification.criterion).filterMap fun criterion =>
    if sourceInForce facts.validity day criterion.reading.source then
      some ⟨criterion.reading, facts.systemsUnder criterion⟩
    else none

@[legal_auxiliary "按日分别返回每条解释所支撑的制度集合，不合并、不继承旧判据"]
def Article1SystemFacts.socialistSystems (facts : Article1SystemFacts) (day : Day) :
    List (LegalModel PoliticalSystemSet) :=
  (facts.meaningsAt .socialism day).flatMap (fun reading => facts.systemsForReadingAt .socialism reading day)

@[legal_auxiliary "仅当含义和有法源的判据都能唯一确定时取得一个集合"]
def Article1SystemFacts.uniqueSystemsAt (facts : Article1SystemFacts) (id : IdeologyId) (day : Day) :
    Option PoliticalSystemSet :=
  match facts.meaningsAt id day with
  | [reading] =>
    match facts.systemsForReadingAt id reading day with
    | [criterion] => some criterion.expected
    | _ => none
  | _ => none

@[legal_auxiliary "以同一个组织身份查询指定角色的制度，区分根本属性与当时所行制度"]
def Article1SystemFacts.systemForRoleAt (facts : Article1SystemFacts) (role : SystemRole)
    (day : Day) : Option PoliticalSystemId :=
  let object : TemporalObject Day OrgId SystemRole PoliticalSystemId CnLaw.LawSource.SourceText :=
    ⟨prcOrgId, [], facts.systemAttributes⟩
  object.uniqueSourceVerifiedAttributeAt facts.validity role day

@[legal_auxiliary "旧版历史示例的候选交集；不用于末句禁令的限缩对象判定"]
def Article1SystemFacts.chineseSystemSetAt (facts : Article1SystemFacts) (day : Day) :
    Option PoliticalSystemSet := do
  let system ← facts.systemForRoleAt .inUse day
  let socialist ← facts.uniqueSystemsAt .socialism day
  let chinese ← facts.uniqueSystemsAt .socialismWithChineseCharacteristics day
  return fun candidate => candidate = system ∧ socialist candidate ∧ chinese candidate

@[legal_auxiliary "制度身份与同日含义的成员关系；证据不完整时不能给出肯定判断"]
def Article1SystemFacts.chineseSystemAt (facts : Article1SystemFacts) (day : Day)
    (system : PoliticalSystemId) : Prop :=
  ∃ members : PoliticalSystemSet, facts.chineseSystemSetAt day = some members ∧ members system

/-! ### 第1条第1款：同一国家主体的四项性质 -/

/-- 只用于兼容整款 Norm 投影；逐项记录不使用这个联合类型。 -/
@[legal_model, legal_non_action] inductive StateNatureProperty where
  | leadership (group : CollectiveConcept) (act : Action)
  | basedOn (relation : FoundationRelation OrgId CollectiveConcept) (qualifier : BasisQualifier)
  | politicalSystem (system : PoliticalSystem)
  | ideology (ideology : IdeologyId)
  deriving DecidableEq

@[legal_model, legal_non_action] inductive StatePrinciple where
  | stateNatureProperty (property : StateNatureProperty)
  | socialistFundamentalSystem | partyLeadershipCharacteristic (party : OrgId)
  | allPowerToPeople | democraticCentralism
  | centralUnifiedLeadership | localInitiative | localEnthusiasm
  deriving DecidableEq

@[legal_model, legal_non_action] structure StateNatureComponent where
  binding : ReviewTypeBinding

private def stateNatureReading : ConceptReading :=
  { aiFields := [.conclusion, .scopeNote, .methods, .externalFacts]
    source := constitutionFamily.source .amended2018 1 "1" "中华人民共和国是工人阶级领导的、以工农联盟为基础的人民民主专政的社会主义国家。"
    methods := [.literal]
    conclusion := "中华人民共和国是国家；工人阶级领导、工农联盟为基础、人民民主专政制度、社会主义性质共同标记同一国家。"
    scopeNote := "工人阶级和工农联盟是人的集合，不作机构识别；本款不直接授予任何机关具体职权。" }

private def stateNatureReadings := readingsOfRetainedArticle1 "1" stateNatureReading

@[legal_auxiliary "本款指称工人阶级，但不确定任何人的成员资格"]
def workerClass : TemporalPersonCollection Day CollectiveConcept :=
  ⟨.workerClass, stateNatureReadings, []⟩

@[legal_auxiliary "本款指称工农联盟，但不假定它是两个成员集合的并集"]
def workerPeasantAlliance : TemporalPersonCollection Day CollectiveConcept :=
  ⟨.workerPeasantAlliance, stateNatureReadings, []⟩

@[legal_auxiliary "工人作为人的身份属性；本款没有给出完整认定标准"]
def workerStatus : TemporalPersonStatus :=
  ⟨.worker, stateNatureReadings⟩

@[legal_auxiliary "工人身份限定此处指称的阶级，不设身份与成员资格等价"]
def workerClassQualifier :
    PropertyAttribution CollectiveConcept TemporalPersonStatus :=
  ⟨workerClass.id, workerStatus⟩

@[legal_auxiliary "农民是人的时变身份；本款没有给出完整认定标准"]
def peasantStatus : TemporalPersonStatus := ⟨.peasant, stateNatureReadings⟩

@[legal_auxiliary "工、农是两类参与方；联盟的成员集合独立，不定义为两类的并集"]
structure WorkerPeasantAllianceModel where
  workers : TemporalPersonStatus
  peasants : TemporalPersonStatus
  alliance : TemporalPersonCollection Day CollectiveConcept

@[legal_auxiliary "同一条文下两个身份概念与联盟的绑定"]
def workerPeasantAllianceModel : WorkerPeasantAllianceModel :=
  ⟨workerStatus, peasantStatus, workerPeasantAlliance⟩

@[legal_auxiliary "只计算已知的同日工农候选范围，不填充联盟成员"]
def workerPeasantCandidatesAt
    (range : TemporalPersonStatus → Day → Option (PersonId → Prop)) (day : Day) :
    Option (PersonId → Prop) :=
  unionPersonRangesAt (range workerPeasantAllianceModel.workers)
    (range workerPeasantAllianceModel.peasants) day

theorem workerPeasantCandidatesAt_of_known
    (range : TemporalPersonStatus → Day → Option (PersonId → Prop)) (day : Day)
    (workers peasants : PersonId → Prop)
    (hw : range workerStatus day = some workers) (hp : range peasantStatus day = some peasants) :
    workerPeasantCandidatesAt range day = some (fun person => workers person ∨ peasants person) := by
  simp [workerPeasantCandidatesAt, workerPeasantAllianceModel, unionPersonRangesAt, hw, hp]

@[legal_model] def workerPeasantFoundation :
    FoundationRelation OrgId (TemporalPersonCollection Day CollectiveConcept) :=
  ⟨PRC.id, workerPeasantAllianceModel.alliance⟩

@[legal_auxiliary "只记录本版宪法表述的属性适用期间，不把版本生效日当作国家成立日"]
def prcStateNaturePeriod : PropertyPeriod Day :=
  PropertyPeriod.ofDays article1RetainedWindow.begins (edition2018.ending.map Prod.fst)

@[legal_auxiliary "该款指称人民民主专政这个制度概念，不要求给出某日的具体制度标识"]
def peoplesDemocraticDictatorshipConcept : PoliticalSystemConcept :=
  ⟨.peoplesDemocraticDictatorship, stateNatureReadings⟩

private abbrev StateNatureRecord (Value : Type) :=
  TemporalProperty Day OrgId _root_.Unit Value CnLaw.LawSource.SourceText

private def recordStateNature (value : Value) : StateNatureRecord Value :=
  ⟨PRC.id, (), value, prcStateNaturePeriod,
    .recorded (constitutionFamily.source .enacted1982 1 "1" stateNatureReading.source.quotation)⟩

@[legal_auxiliary "国家类别记录，独立于四项性质"]
def prcStateCategory := recordStateNature stateOrgType
@[legal_auxiliary "工人阶级语境中的领导动作；与其他领导用法共享动作标识"]
def workerLeadershipAction : TemporalAction := ⟨.lead, stateNatureReadings⟩

@[legal_auxiliary "领导性质记录：领导者与动作"]
def prcLeadership := recordStateNature (workerClass, workerLeadershipAction)
@[legal_auxiliary "基础性质记录：对象与构成基础的人的集合"]
def prcFoundation := recordStateNature workerPeasantFoundation
@[legal_auxiliary "制度性质记录"]
def prcPoliticalSystem := recordStateNature peoplesDemocraticDictatorshipConcept.id
@[legal_auxiliary "主义性质记录：身份固定，含义另按时点和法源查阅"]
def prcIdeology := recordStateNature IdeologyId.socialism

/-- 整款的结构化值。各字段复用既有记录，不重复建立对象、性质或法源。 -/
structure Article1StateNatureAssertion where
  organization : TemporalOrganization
  category : OrgType
  leadership : TemporalPersonCollection Day CollectiveConcept × TemporalAction
  foundation : FoundationRelation OrgId (TemporalPersonCollection Day CollectiveConcept)
  politicalSystem : PoliticalSystem
  ideology : IdeologyId
  validity : ProvisionWindow

@[legal_auxiliary "整款声明的主体、类别、四项性质与留存效力；同一个值供前端和 Norm 投影使用"]
def article1StateNatureAssertion : Article1StateNatureAssertion :=
  ⟨PRC, prcStateCategory.value, prcLeadership.value, prcFoundation.value,
    prcPoliticalSystem.value, prcIdeology.value, article1RetainedWindow⟩

/-- 按法律时点查询整款值；只把版别窗口通过法律日历投影，不替群体补造时点事实。 -/
@[legal_auxiliary "法源只给到日；调用方选择具体时点类型与法律日历"]
def article1StateNatureAtInstant (clock : CnLaw.TemporalValidity.EditionClock Instant)
    (instant : Instant) : Option Article1StateNatureAssertion :=
  if article1StateNatureAssertion.validity.statusAtInstant clock instant = .inForce then
    some article1StateNatureAssertion
  else none

example : (article1StateNatureAtInstant (⟨Prod.fst⟩ :
    CnLaw.TemporalValidity.EditionClock (Day × Nat)) (19821203, 23)).isNone = true := by decide
example : (article1StateNatureAtInstant (⟨Prod.fst⟩ :
    CnLaw.TemporalValidity.EditionClock (Day × Nat)) (19821204, 0)).isSome = true := by decide

@[legal_model] def constitutionalStateNature : LegalModel (List StatePrinciple) :=
  ⟨stateNatureReading, [
    .stateNatureProperty (.leadership article1StateNatureAssertion.leadership.1.id
      article1StateNatureAssertion.leadership.2.id),
    .stateNatureProperty (.basedOn ⟨article1StateNatureAssertion.foundation.subject,
      article1StateNatureAssertion.foundation.basis.id⟩ .foundation),
    .stateNatureProperty (.politicalSystem article1StateNatureAssertion.politicalSystem),
    .stateNatureProperty (.ideology article1StateNatureAssertion.ideology)]⟩

/-- 现有组织名称接口的两个只读视图，沿用整款的同一个 Reading，
不新增独立引文、解释或生效日期。 -/
@[legal_model] def prcIdentityView : LegalModel OrgId :=
  ⟨constitutionalStateNature.reading, prcOrgId⟩

@[legal_model, legal_organization] def prcIdentityNames : IdentityNames prcIdentityView :=
  ⟨["中华人民共和国"], by decide, by decide, by decide, true, []⟩

@[legal_model] def stateOrgTypeView : LegalModel OrgType :=
  ⟨constitutionalStateNature.reading, stateOrgType⟩

@[legal_model, legal_organization] def stateOrgTypeNames : IdentityNames stateOrgTypeView :=
  ⟨["国家"], by decide, by decide, by decide, false, []⟩

@[legal_auxiliary "第1款按日解释所需的上下文"]
structure Article1StateNatureContext where
  concepts : Article1SystemFacts
  followsMeaning : Day → OrgId → ConceptReading → Prop

/-- 查询同一组织在指定时点有据的性质。记录仍归条文所有，组织身份不复制。 -/
@[legal_auxiliary "从时变组织按日查询本款登记的原值"]
def stateNaturePropertyAt (organization : TemporalOrganization)
    (record : StateNatureRecord Value) (day : Day) : Option Value :=
  match (organization.withEvidence [] [record]).attributesAt (fun _ _ => false) () day with
  | [entry] => some entry.value
  | _ => none

@[legal_auxiliary "国家类别和四项性质都在该时点归于同一个组织"]
def hasRecordedStateNature (organization : TemporalOrganization) (day : Day) : Prop :=
  (stateNaturePropertyAt organization prcStateCategory day).isSome = true ∧
  (stateNaturePropertyAt organization prcLeadership day).isSome = true ∧
  (stateNaturePropertyAt organization prcFoundation day).isSome = true ∧
  (stateNaturePropertyAt organization prcPoliticalSystem day).isSome = true ∧
  (stateNaturePropertyAt organization prcIdeology day).isSome = true

@[legal_auxiliary "原文直接记载四项性质；不以另行选择主义的解释为前提"]
def stateNatureOn (day : Day) : Prop :=
  hasRecordedStateNature PRC day

@[legal_auxiliary "任何有据的当日解释都可单独核验；不要求它是唯一解释"]
def stateNatureUnder (context : Article1StateNatureContext) (interpretation : ConceptReading)
    (day : Day) : Prop :=
  stateNatureOn day ∧ interpretation ∈ context.concepts.meaningsAt prcIdeology.value day ∧
    context.followsMeaning day PRC.id interpretation

example (context : Article1StateNatureContext) (a b : ConceptReading) (day : Day)
    (recorded : stateNatureOn day)
    (readings : context.concepts.meaningsAt prcIdeology.value day = [a,b])
    (first : context.followsMeaning day PRC.id a) (second : context.followsMeaning day PRC.id b) :
    stateNatureUnder context a day ∧ stateNatureUnder context b day :=
  ⟨⟨recorded, by simp [readings], first⟩, ⟨recorded, by simp [readings], second⟩⟩

example : prcOrgId = (⟨"cn-prc"⟩ : OrgId) := rfl
example : hasRecordedStateNature PRC 20180311 := by unfold hasRecordedStateNature; decide
example : hasRecordedStateNature PRC 19821204 := by unfold hasRecordedStateNature; decide
example : ¬ hasRecordedStateNature PRC 19821203 := by unfold hasRecordedStateNature; decide
example (other : TemporalOrganization) (different : other.id ≠ PRC.id) (day : Day) :
    ¬ hasRecordedStateNature other day := by
  intro has
  have missing : stateNaturePropertyAt other prcStateCategory day = none := by
    simp [stateNaturePropertyAt, TemporalOrganization.withEvidence, TemporalObject.attributesAt,
      TemporalProperty.entriesAt, prcStateCategory, recordStateNature, Ne.symm different]
  simpa [missing] using has.1

example : stateNaturePropertyAt PRC prcIdeology 19821204 = some .socialism := by decide
example : stateNaturePropertyAt PRC prcIdeology 19821203 = none := by decide

@[legal_model] def constitutionalStateNatureInForce :
    LegalModel (Article1StateNatureContext → Prop) :=
  ⟨constitutionalStateNature.reading, fun _ =>
    ∀ day, article1RetainedWindow.statusAt day = .inForce → stateNatureOn day⟩

@[legal_auxiliary "按适用时点解释第1款中作为国家性质的基础关系"]
def foundationQualifier : TemporalQualifier :=
  ⟨.foundation, stateNatureReadings⟩

@[legal_auxiliary "领导性质修饰中华人民共和国"]
def workerLeadershipAttribution : PropertyAttribution OrgId (TemporalPersonCollection Day CollectiveConcept × TemporalAction) :=
  ⟨prcLeadership.subject, prcLeadership.value⟩

@[legal_auxiliary "基础性质修饰中华人民共和国"]
def workerPeasantBasisAttribution : PropertyAttribution OrgId (FoundationRelation OrgId (TemporalPersonCollection Day CollectiveConcept)) :=
  ⟨prcFoundation.subject, prcFoundation.value⟩

@[legal_auxiliary "制度性质修饰中华人民共和国"]
def peoplesDemocraticSystemAttribution : PropertyAttribution OrgId PoliticalSystem :=
  ⟨prcPoliticalSystem.subject, prcPoliticalSystem.value⟩

@[legal_auxiliary "并列领导与基础性质，保留两者各自的类型和顺序"]
def leadershipBasisCoordination :
    PropertyCoordination OrgId (TemporalPersonCollection Day CollectiveConcept × TemporalAction) (FoundationRelation OrgId (TemporalPersonCollection Day CollectiveConcept)) :=
  ⟨PRC.id, prcLeadership.value, prcFoundation.value⟩

def constitutionalStateNatureComponents :
    OrderedSourceMapping constitutionalStateNature StateNatureComponent :=
  { components := [
      ⟨"中华人民共和国", "organization", "引用共享国家对象。类别和四项性质由本款绑定；本款不认定国家成立日期。", ⟨.term PRC⟩, [], [.conclusion, .scopeFacets]⟩,
      ⟨"是", "relation", "将国家类别和四项性质赋予同一个可按时点查询的国家对象。", ⟨.term hasRecordedStateNature⟩, [], [.conclusion, .scopeFacets]⟩,
      ⟨"工人", "qualifier", "以工人身份限定此处所指的阶级。第一款不把工人身份直接等同于阶级成员资格。", ⟨.term workerClassQualifier⟩, [], [.conclusion, .scopeFacets]⟩,
      ⟨"阶级", "collective", "这里指工人阶级，是时变的人的集合，不是组织。本款不登记具体成员。", ⟨.term workerClass⟩, [], [.conclusion, .scopeFacets]⟩,
      ⟨"领导", "action", "工人阶级的领导动作；保留同一动作标识并绑定本款解释。", ⟨.term workerLeadershipAction⟩, [], [.conclusion, .scopeFacets]⟩,
      ⟨"的", "modification", "把工人阶级领导标记为同一国家的性质。", ⟨.term workerLeadershipAttribution⟩, [], [.conclusion, .scopeFacets]⟩,
      ⟨"、", "coordination", "构成并列关系：连接领导性质和基础性质，两项指向同一主体。", ⟨.term leadershipBasisCoordination⟩, [], [.conclusion, .scopeFacets]⟩,
      ⟨"以", "relation", "引出「以……为基础」的关系，后接作为基础的对象。", ⟨.term workerPeasantFoundation⟩, [], [.conclusion, .scopeFacets]⟩,
      ⟨"工", "qualifier", "指工人，复用「工人阶级」中的同一个时变身份。", ⟨.term workerStatus⟩, [], [.conclusion, .scopeFacets]⟩,
      ⟨"农", "qualifier", "指农民，复用时变个人身份；本款不规定具体认定标准。", ⟨.term peasantStatus⟩, [], [.conclusion, .scopeFacets]⟩,
      ⟨"联盟", "collective", "连接工、农两类；联盟是独立的时变人的集合，不等于两类人的并集。", ⟨.termWithExamples workerPeasantAllianceModel [
        ⟨"若同一时点两类人的范围都有依据，可以算出候选人的并集；这不是联盟成员结论。",
          _, workerPeasantCandidatesAt_of_known⟩]⟩, [], [.conclusion, .scopeFacets]⟩,
      ⟨"为", "relation", "与「以」配对，连接工农联盟和基础限定。", ⟨.term workerPeasantFoundation⟩, [], [.conclusion, .scopeFacets]⟩,
      ⟨"基础", "qualifier", "限定工农联盟与国家的基础关系；按时点读取本款解释。", ⟨.term foundationQualifier⟩, [], [.conclusion, .scopeFacets]⟩,
      ⟨"的", "modification", "把工农联盟为基础标记为同一国家的性质。", ⟨.term workerPeasantBasisAttribution⟩, [], [.conclusion, .scopeFacets]⟩,
      ⟨"人民民主专政", "system", "对象类别是政治制度。", ⟨.term peoplesDemocraticDictatorshipConcept⟩, [], [.conclusion, .scopeFacets]⟩,
      ⟨"的", "modification", "把人民民主专政制度标记为同一国家的性质。", ⟨.term peoplesDemocraticSystemAttribution⟩, [], [.conclusion, .scopeFacets]⟩,
      ⟨"社会主义", "ideology", "第四项国家性质引用同一时变社会主义概念；具体含义按日期及法源取得。", ⟨.termInContext (fun (context : Article1SystemFacts) => context.ideology .socialism)⟩, [], [.conclusion, .scopeFacets]⟩,
      ⟨"国家", "organizationType", "组织类别标签，不是另一组织，也不是第五项性质。", ⟨.term stateOrgType⟩, [], [.conclusion, .scopeFacets]⟩,
      ⟨"。", "punctuation", "以同一国家为主体的整款声明：一个组织类别和四项性质。", ⟨.term article1StateNatureAssertion⟩,
        [⟨"主体与类别", "声明只归于共享中华人民共和国对象；国家是它的组织类别，不是另一组织或第五项性质。"⟩,
         ⟨"领导与基础", "工人阶级的领导与以工农联盟为基础并列，均指向同一国家；两者是人的集合，不据本款认定具体成员。"⟩,
         ⟨"政治制度与主义", "人民民主专政是政治制度性质；社会主义是主义性质。概念身份与按时点所采的具体解释分开。"⟩,
         ⟨"时间与边界", "法律日历只用于选用留存的规范文本，不据日期补造具体时刻、国家成立日、成员名单或机关职权。"⟩], [.conclusion, .scopeFacets]⟩] }

/-- 兼容既有以整句为单位的覆盖与 Norm 投影。这里不重复登记词项：
    整句键由经证明逐字等于法源的定序片段导出。 -/
@[legal_model] def constitutionalStateNatureMapping : EnumerationMapping constitutionalStateNature :=
  { entries := [(String.join (constitutionalStateNatureComponents.components.dropLast.map SourceComponent.text),
      constitutionalStateNature.expected)] }

/-- 对照从 Norm 取得的完整谓语；必须与定序映射逐字一致才产生模型值。 -/
@[legal_auxiliary "比较器的逐字解码，不另作法律判断"] def decodeStateNatureStatement (text : String) : Option (List StatePrinciple) :=
  let statement := String.join
    ((constitutionalStateNatureComponents.components.drop 1).dropLast.map SourceComponent.text)
  if text == statement then some constitutionalStateNature.expected else none

@[norm_projection] def constitutionalStateNatureProjection : EnumerationProjection constitutionalStateNature :=
  { relation := .composition, actor := "中华人民共和国", prerequisites := [], auditModelOmissions := true
    decode := decodeStateNatureStatement }

example : constitutionalStateNature.expected.length = 4 := by decide
example : workerPeasantFoundation.subject = PRC.id ∧
    workerPeasantFoundation.basis.id = workerPeasantAlliance.id := by decide
example : workerPeasantFoundation.basis.id ≠ workerClass.id := by decide
example : workerClass.id.kind ≠ workerPeasantAlliance.id.kind := by decide
example (day : Day) : workerClass.membersAt (fun _ _ => true) day = none := rfl
example (day : Day) : workerPeasantAlliance.membersAt (fun _ _ => true) day = none := rfl

-- 身份证据只影响身份查询，不能凭此填充阶级成员记录。
example (source : CnLaw.LawSource.SourceText) (day : Day) :
    workerStatus.statusAt [⟨⟨"example"⟩, .worker, true, ⟨fun _ => true⟩, .recorded source⟩]
      (fun _ _ => false) ⟨"example"⟩ day = .established ∧
    workerClass.membersAt (fun _ _ => true) day = none := ⟨rfl, rfl⟩

example (day : Day) :
    workerStatus.statusAt [] (fun _ _ => true) ⟨"example"⟩ day = .undetermined := rfl

-- Test inputs, not attributed to the Constitution: even time points within one day may differ.
private def membershipFixture
    (source : CnLaw.LawSource.SourceText) : TemporalPersonCollection (Nat × Nat) CollectiveConcept :=
  ⟨.workerClass, [], [
    ⟨.workerClass, (), fun p => p.key = "example", ⟨fun t => t == (1, 9)⟩, .recorded source⟩,
    ⟨.workerClass, (), fun _ => False, ⟨fun t => t == (1, 10)⟩, .recorded source⟩]⟩

example (source : CnLaw.LawSource.SourceText) :
    (membershipFixture source).membersAt (fun _ _ => false) (1, 9) = some (fun p => p.key = "example") ∧
    (membershipFixture source).membersAt (fun _ _ => false) (1, 10) = some (fun _ => False) ∧
    (membershipFixture source).membersAt (fun _ _ => false) (1, 11) = none :=
  ⟨rfl, rfl, rfl⟩

example (source : CnLaw.LawSource.SourceText) :
    let fixture := membershipFixture source
    TemporalPersonCollection.membersAt {fixture with attributes := fixture.attributes ++ fixture.attributes}
      (fun _ _ => false) (1, 9) = none := rfl

example : decodeStateNatureStatement
    "是工人阶级领导的、以工农联盟为基础的人民民主专政的社会主义国家" =
      some constitutionalStateNature.expected := by decide
example : decodeStateNatureStatement
    "是工人阶级领导的、以工农联盟为基础的社会主义国家" = none := by decide
example : decodeStateNatureStatement
    "是工农联盟领导的、以工人阶级为基础的人民民主专政的社会主义国家" = none := by decide

@[legal_model, legal_non_action] inductive FundamentalSystemSubject where
  | organization | person deriving DecidableEq

@[legal_model, legal_non_action] structure StateSystemAttribute where
  state : OrgId
  role : SystemRole
  admissibleClass : IdeologicalSystemClass
  deriving DecidableEq

@[legal_auxiliary "仅对效力范围内的日期量化"]
def article1OnEffectiveDays (assertion : Day → Prop) : Prop :=
  ∀ day, article1RetainedWindow.statusAt day = .inForce → assertion day

@[legal_auxiliary "具名制度与按日给出的根本制度集合分别建模；不把任何单项制度自动升格为全集"]
def Article1SystemFacts.fundamentalSetOn (facts : Article1SystemFacts) (day : Day) :
    Option PoliticalSystemSet :=
  let object : TemporalObject Day OrgId SystemRole PoliticalSystemSet CnLaw.LawSource.SourceText :=
    ⟨prcOrgId, [], facts.fundamentalSystemSets⟩
  match object.sourceVerifiedAttributesAt facts.validity .fundamental day with
  | [entry] => some entry.value
  | _ => none

@[legal_auxiliary "两个制度集合以相等建模；不把集合与其一个成员等同"]
def systemSetsEqual (socialist fundamental : PoliticalSystemSet) : Prop :=
  socialist = fundamental

@[legal_auxiliary "左侧成员条件仅来自所选解释的归类判据，不附加未绑定法源的范围"]
def fundamentalComparisonSet (systems : PoliticalSystemSet) (reading : ConceptReading)
    (classification : SystemClassification reading) : PoliticalSystemId → Prop :=
  systems.restrict classification.criterion.expected

@[legal_auxiliary "确切的概念解释和与其对应的归类判据，不默认任何解释"]
abbrev FundamentalSystemReadingChoice := SelectedReading SystemClassification

@[legal_auxiliary "两个集合按日取值；具体解释也可以依法源在不同时点变化"]
structure FundamentalSystemStatementInputs where
  facts : Article1SystemFacts
  choiceAt : Day → Option FundamentalSystemReadingChoice
  chineseChoiceAt : Day → Option FundamentalSystemReadingChoice := fun _ => none

@[legal_auxiliary "明示选择；只核所选解释及依该解释建立的归类判据，不要求其他解释消失"]
def Article1SystemFacts.selectedSystemsAt (facts : Article1SystemFacts) (concept : IdeologyId)
    (choiceAt : Day → Option FundamentalSystemReadingChoice) (day : Day) (members : PoliticalSystemSet) : Prop :=
  ∃ choice : FundamentalSystemReadingChoice,
    choiceAt day = some choice ∧
    choice.reading ∈ facts.meaningsAt concept day ∧
    choice.classification ∈ facts.classifications concept choice.reading ∧
    sourceInForce facts.validity day choice.classification.criterion.reading.source = true ∧
    members = fundamentalComparisonSet facts.systems choice.reading choice.classification

-- 另一条有效解释不阻止逐一采用明确选择的候选。
example (facts : Article1SystemFacts) (day : Day) (chosen : FundamentalSystemReadingChoice)
    (other : ConceptReading)
    (two : facts.meaningsAt .socialismWithChineseCharacteristics day = [other, chosen.reading])
    (criterion : chosen.classification ∈ facts.classifications .socialismWithChineseCharacteristics chosen.reading)
    (active : sourceInForce facts.validity day chosen.classification.criterion.reading.source = true) :
    facts.selectedSystemsAt .socialismWithChineseCharacteristics (fun _ => some chosen) day
      (fundamentalComparisonSet facts.systems chosen.reading chosen.classification) :=
  ⟨chosen, rfl, by simp [two], criterion, active, rfl⟩

@[legal_auxiliary "同一时点选定一种有效的社会主义解释和归类判据；供款首和款末共同使用"]
def FundamentalSystemStatementInputs.socialistSystemSetAt (inputs : FundamentalSystemStatementInputs)
    (day : Day) (members : PoliticalSystemSet) : Prop :=
  inputs.facts.selectedSystemsAt .socialism inputs.choiceAt day members

@[legal_auxiliary "以共用的当日社会主义制度集合，与根本制度集合比较"]
def fundamentalSystemAt (inputs : FundamentalSystemStatementInputs) (day : Day) : Prop :=
  article1RetainedWindow.statusAt day = .inForce ∧
  ∃ socialist fundamental : PoliticalSystemSet,
    inputs.socialistSystemSetAt day socialist ∧
    inputs.facts.fundamentalSetOn day = some fundamental ∧
    systemSetsEqual socialist fundamental

@[legal_auxiliary "第一句的效力范围限定"]
def fundamentalSystemMembership (inputs : FundamentalSystemStatementInputs) : Prop :=
  article1OnEffectiveDays (fundamentalSystemAt inputs)

/-- 由两集合相等推出根本地位；前提必须是匹配当日所选解释的成员资格。 -/
@[legal_auxiliary "已知一项制度满足当日选定解释的判据时，首句的相等推出其根本地位"]
theorem fundamentalSetMemberOfSelectedReading
    (inputs : FundamentalSystemStatementInputs) (day : Day) (system : PoliticalSystemId)
    (provisionHolds : fundamentalSystemAt inputs day) (choice : FundamentalSystemReadingChoice)
    (selected : inputs.choiceAt day = some choice)
    (member : fundamentalComparisonSet inputs.facts.systems choice.reading choice.classification system) :
    ∃ fundamental, inputs.facts.fundamentalSetOn day = some fundamental ∧ fundamental system := by
  obtain ⟨_, _, fundamental, ⟨actual, chosen, _, _, _, rfl⟩, recorded, equalSets⟩ := provisionHolds
  have same : actual = choice := Option.some.inj (chosen.symm.trans selected)
  subst actual
  exact ⟨fundamental, recorded, equalSets ▸ member⟩

/-- 若两个当日判据都确认这项具名制度，按日指代形成单元素集合。 -/
@[legal_auxiliary "当日中国特色社会主义制度是具名制度，单元素集合还需两项当日归类证据"]
theorem chineseSystemSetAtSingleton (facts : Article1SystemFacts) (day : Day)
    (system : PoliticalSystemId) (socialist chinese : PoliticalSystemSet)
    (identity : facts.systemForRoleAt .inUse day = some system)
    (socialistCriterion : facts.uniqueSystemsAt .socialism day = some socialist)
    (chineseCriterion : facts.uniqueSystemsAt .socialismWithChineseCharacteristics day = some chinese)
    (socialistMember : socialist system) (chineseMember : chinese system) :
    facts.chineseSystemSetAt day = some (fun candidate => candidate = system) := by
  unfold Article1SystemFacts.chineseSystemSetAt
  rw [identity, socialistCriterion, chineseCriterion]
  change some (fun candidate : PoliticalSystemId => candidate = system ∧ socialist candidate ∧ chinese candidate) = some (fun candidate => candidate = system)
  congr 1
  funext candidate
  apply propext
  constructor
  · intro member
    exact member.1
  · intro same
    subst candidate
    exact ⟨rfl, socialistMember, chineseMember⟩

/-- 示例推论：只有当首句左侧选择精确的按日指代，右侧才随集合相等成为单元素集合。 -/
@[legal_auxiliary "在所选左侧等于按日指代的集合时，把首句接到单元素结论"]
theorem fundamentalSetIsDatedChineseSingleton
    (inputs : FundamentalSystemStatementInputs) (day : Day) (system : PoliticalSystemId)
    (sentence : fundamentalSystemAt inputs day) (choice : FundamentalSystemReadingChoice)
    (chosen : inputs.choiceAt day = some choice)
    (readingIsDated : inputs.facts.chineseSystemSetAt day = some
      (fundamentalComparisonSet inputs.facts.systems choice.reading choice.classification))
    (socialist chinese : PoliticalSystemSet)
    (identity : inputs.facts.systemForRoleAt .inUse day = some system)
    (socialistCriterion : inputs.facts.uniqueSystemsAt .socialism day = some socialist)
    (chineseCriterion : inputs.facts.uniqueSystemsAt .socialismWithChineseCharacteristics day = some chinese)
    (socialistMember : socialist system) (chineseMember : chinese system) :
    inputs.facts.fundamentalSetOn day = some (fun candidate => candidate = system) := by
  obtain ⟨_, _, fundamental, ⟨actual, actualChosen, _, _, _, rfl⟩, recorded, equalSets⟩ := sentence
  have same : actual = choice := Option.some.inj (actualChosen.symm.trans chosen)
  subst actual
  have asSingleton := chineseSystemSetAtSingleton inputs.facts day system socialist chinese
    identity socialistCriterion chineseCriterion socialistMember chineseMember
  have leftIsSingleton := Option.some.inj (readingIsDated.symm.trans asSingleton)
  change fundamentalComparisonSet inputs.facts.systems choice.reading choice.classification =
    fundamental at equalSets
  simpa [equalSets.symm.trans leftIsSingleton] using recorded

/-- 历史解释汇集参考日前、核对范围内确曾实行的制度；
    这不是把本版宪法适用于过去的事件。 -/
@[legal_auxiliary "历史集合从过去的具名制度事实产生，日期范围必须显式给出"]
def historicalChineseSystems (facts : Article1SystemFacts) (withinHistory : Day → Prop)
    (cutoff : Day) : PoliticalSystemSet :=
  fun system => ∃ prior, prior < cutoff ∧ withinHistory prior ∧ facts.chineseSystemAt prior system

@[legal_auxiliary "选定的解释如果把左侧读作历史制度集合，则其中已核实的制度属于参考日的根本制度集合"]
theorem historicalChineseSystemIsFundamental
    (inputs : FundamentalSystemStatementInputs) (cutoff prior : Day) (system : PoliticalSystemId)
    (withinHistory : Day → Prop) (choice : FundamentalSystemReadingChoice)
    (sentence : fundamentalSystemAt inputs cutoff)
    (chosen : inputs.choiceAt cutoff = some choice)
    (historicalReading : fundamentalComparisonSet inputs.facts.systems choice.reading choice.classification =
      historicalChineseSystems inputs.facts withinHistory cutoff)
    (earlier : prior < cutoff) (inScope : withinHistory prior)
    (historicalSystem : inputs.facts.chineseSystemAt prior system) :
    ∃ fundamental, inputs.facts.fundamentalSetOn cutoff = some fundamental ∧ fundamental system := by
  apply fundamentalSetMemberOfSelectedReading inputs cutoff system sentence choice chosen
  rw [historicalReading]
  exact ⟨prior, earlier, inScope, historicalSystem⟩

example (inputs : FundamentalSystemStatementInputs) (day : Day)
    (missing : inputs.choiceAt day = none) : ¬ fundamentalSystemAt inputs day := by
  simp [fundamentalSystemAt, FundamentalSystemStatementInputs.socialistSystemSetAt, Article1SystemFacts.selectedSystemsAt, missing]

example (inputs : FundamentalSystemStatementInputs) (day : Day)
    (missing : inputs.facts.fundamentalSetOn day = none) : ¬ fundamentalSystemAt inputs day := by
  simp [fundamentalSystemAt, FundamentalSystemStatementInputs.socialistSystemSetAt, Article1SystemFacts.selectedSystemsAt, missing]

@[legal_auxiliary "最本质特征与具体领导关系的对应；不涉及是否有特定职权"]
def isLeadershipFeature (feature : Option (OrgId × Action)) (leader : OrgId) (act : Action) : Prop :=
  feature = some (leader, act)

private def partyLeadershipReading : CnLaw.Interpretation.Reading CnLaw.LawSource.SourceText :=
  {
    aiFields := [.conclusion, .scopeNote, .methods, .externalFacts]
    source := constitutionFamily.source .amended2018 1 "2" "中国共产党领导是中国特色社会主义最本质的特征。"
    methods := [.literal],conclusion := "中国共产党领导是中国特色社会主义最本质的特征。"
    scopeNote := "使用既有具名政治组织身份；不产生本条未具体列明的国家职权。" }

@[legal_auxiliary "中国共产党语境中的领导动作；不从动作标识推定具体职权"]
def partyLeadershipAction : TemporalAction := ⟨.lead, [partyLeadershipReading]⟩

@[legal_model, legal_non_action] inductive Article1ProtectionTarget where
  | socialistClass | chineseSystemAtDate
  deriving DecidableEq

@[legal_auxiliary "同款新增中句是该项限缩候选的必要语境；不是把前句结论强加给末句"]
def protectionReadingContext : RequiredEditionContext :=
  ⟨partyLeadershipReading.source, article1Paragraph2Window⟩

@[legal_auxiliary "限缩读法复用所选社会主义判据；只有两项归类均确认才生成单元素集合"]
def FundamentalSystemStatementInputs.selectsDatedChineseSystemAt
    (inputs : FundamentalSystemStatementInputs) (day : Day) (members : PoliticalSystemSet) : Prop :=
  protectionReadingContext.activeOn day = true ∧
  ∃ (system : PoliticalSystemId) (socialist chinese : PoliticalSystemSet),
    inputs.facts.systemForRoleAt .inUse day = some system ∧
    inputs.socialistSystemSetAt day socialist ∧
    inputs.facts.selectedSystemsAt .socialismWithChineseCharacteristics inputs.chineseChoiceAt day chinese ∧
    socialist system ∧ chinese system ∧ members = (fun candidate => candidate = system)

example (inputs : FundamentalSystemStatementInputs) (day : Day) (members : PoliticalSystemSet)
    (selected : inputs.selectsDatedChineseSystemAt day members) : ∃ id, members id := by
  obtain ⟨_, system, _, _, _, _, _, _, _, rfl⟩ := selected
  exact ⟨system, rfl⟩

example (inputs : FundamentalSystemStatementInputs) (day : Day)
    (system : PoliticalSystemId) (socialist chinese : PoliticalSystemSet)
    (identity : inputs.facts.systemForRoleAt .inUse day = some system)
    (selected : inputs.socialistSystemSetAt day socialist)
    (cc : inputs.facts.selectedSystemsAt .socialismWithChineseCharacteristics inputs.chineseChoiceAt day chinese)
    (sourceInForce : protectionReadingContext.activeOn day = true)
    (inSocialist : socialist system) (inChinese : chinese system) :
    inputs.selectsDatedChineseSystemAt day (fun candidate => candidate = system) :=
  ⟨sourceInForce, system, socialist, chinese, identity, selected, cc, inSocialist, inChinese, rfl⟩

example (inputs : FundamentalSystemStatementInputs) (members : PoliticalSystemSet) :
    ¬ inputs.selectsDatedChineseSystemAt 20180310 members := by
  intro selected
  exact (by decide : protectionReadingContext.activeOn 20180310 ≠ true) selected.1

example : protectionReadingContext.activeOn 20180311 = true := by decide

example (inputs : FundamentalSystemStatementInputs) (day : Day) (members : PoliticalSystemSet)
    (missing : inputs.facts.systemForRoleAt .inUse day = none) :
    ¬ inputs.selectsDatedChineseSystemAt day members := by
  simp [FundamentalSystemStatementInputs.selectsDatedChineseSystemAt, missing]

@[legal_auxiliary "两种行为对象解释都按日获得成员集合，不将缺证解释为空集合"]
def Article1ProtectionTarget.selectsSystemsAt (reading : Article1ProtectionTarget)
    (inputs : FundamentalSystemStatementInputs) (day : Day) (members : PoliticalSystemSet) : Prop :=
  match reading with
  | .socialistClass => inputs.socialistSystemSetAt day members
  | .chineseSystemAtDate => inputs.selectsDatedChineseSystemAt day members

@[legal_auxiliary "明确有可用的成员集合并且对象属于它"]
def Article1ProtectionTarget.includes (reading : Article1ProtectionTarget)
    (inputs : FundamentalSystemStatementInputs) (day : Day) (system : PoliticalSystemId) : Prop :=
  ∃ members : PoliticalSystemSet, reading.selectsSystemsAt inputs day members ∧ members system

-- 只要给出同一个当日解释选择，款首和款末的一般读法就没有第二套制度范围。
example (inputs : FundamentalSystemStatementInputs) (day : Day) :
    fundamentalSystemAt inputs day ↔
      article1RetainedWindow.statusAt day = .inForce ∧
      ∃ socialist fundamental : PoliticalSystemSet,
        Article1ProtectionTarget.socialistClass.selectsSystemsAt inputs day socialist ∧
        inputs.facts.fundamentalSetOn day = some fundamental ∧ socialist = fundamental :=
  Iff.rfl

/-- 行为主体是具体的组织或个人，不是两个类别标签。 -/
@[legal_model] abbrev SystemProhibitionActor := OrgId ⊕ CnLaw.Objects.PersonId

@[legal_model, legal_non_action] structure ProhibitedSystemAct where
  actor : SystemProhibitionActor
  state : OrgId
  action : Action
  target : IdeologicalSystemClass
  deriving DecidableEq

@[legal_model, legal_non_action] structure SystemProhibitionRule where
  normState : OrgId
  action : Action
  systemKind : IdeologicalSystemClass
  deriving DecidableEq

@[legal_model] def SystemProhibitionRule.forActor (rule : SystemProhibitionRule)
    (actor : SystemProhibitionActor) : ProhibitedSystemAct :=
  ⟨actor, rule.normState, rule.action, rule.systemKind⟩

@[legal_model] def SystemProhibitionRule.forEveryEligibleActor (rule : SystemProhibitionRule)
    (eligible : SystemProhibitionActor → Prop) (prohibited : ProhibitedSystemAct → Prop) : Prop :=
  ∀ actor : SystemProhibitionActor, eligible actor → prohibited (rule.forActor actor)

/-- 对规则所指的行为给出全称范围，不断言该行为实际发生。 -/
@[legal_model] def SystemProhibitionRule.forEveryActor (rule : SystemProhibitionRule)
    (prohibited : ProhibitedSystemAct → Prop) : Prop :=
  ∀ actor : SystemProhibitionActor, prohibited (rule.forActor actor)

/-- 可逐句对照的结构描述；时间条件另由同一个效力对象保存。 -/
@[legal_model, legal_non_action] inductive Article1Paragraph2Statement where
  | fundamentalSystem (designation : StateSystemAttribute)
  | essentialCharacteristic (leader : OrgId) (act : Action)
  | prohibition (rule : SystemProhibitionRule)
  deriving DecidableEq

open CnLaw.Semantics.Shared.LegalIdentityRelations

/-- 是否加上两个候选主体条件可独立选择，不以国籍或登记推定适用地域。 -/
@[legal_model, legal_non_action] structure Article1ActorScope where
  requireChinaRegistration : Bool
  requireChineseNationality : Bool

@[legal_auxiliary "受限解释只检验该主体分支对应的条件"]
def Article1ActorScope.eligible (scope : Article1ActorScope)
    (registration : OrganizationRegistration) (nationality : Nationality) :
    SystemProhibitionActor → Prop
  | .inl organization => scope.requireChinaRegistration = true → registration organization prcOrgId
  | .inr person => scope.requireChineseNationality = true → nationality person prcOrgId

@[legal_auxiliary "主体身份和法源保持原类型，事实取自国籍、登记的时变记录"]
structure Article1ActorEvidence where
  history : IdentityHistory Day CnLaw.LawSource.SourceText
  validity : CnLaw.LawSource.Provision → Option ProvisionWindow

@[legal_auxiliary "只有受限解释才检查相应身份属性；无证据与明确否定分开"]
def Article1ActorScope.evidenceAt (scope : Article1ActorScope) (evidence : Article1ActorEvidence)
    (day : Day) : SystemProhibitionActor → FactStatus :=
  let applies := fun (reading : ConceptReading) onDay => sourceInForce evidence.validity onDay reading.source
  fun actor =>
    match actor with
    | .inl org =>
      if scope.requireChinaRegistration then evidence.history.registrationAt applies org prcOrgId day
      else .established
    | .inr person =>
      if scope.requireChineseNationality then evidence.history.nationalityAt applies person prcOrgId day
      else .established

@[legal_auxiliary "未知属性保留为具体待核事实，不接收可以任意设成真的命题"]
def Article1ActorScope.conditionAt (scope : Article1ActorScope) (evidence : Article1ActorEvidence)
    (day : Day) (actor : SystemProhibitionActor) : ScopeCondition IdentityRequirement :=
  match scope.evidenceAt evidence day actor with
  | .established => .established
  | .negated => .excluded
  | .undetermined =>
    .requires (match actor with
      | .inl organization => .organizationRegistration organization PRC.id
      | .inr person => .nationality person PRC.id)

/-- 特征以主义身份为主体，限定与特征值分开。 -/
@[legal_auxiliary "主义的时变属性；不把主义身份替换成具体制度身份"]
abbrev IdeologyFeature :=
  TemporalProperty Day IdeologyId (DegreeAdverbKind × QualifierKind) (OrgId × Action) CnLaw.LawSource.SourceText

@[legal_model, legal_non_action] inductive Article1Paragraph2Component where
  | classifiedSystemFamily (value : IdeologicalSystemClass)
  | setMembershipCriterion (family : IdeologicalSystemClass)
      (extension : PoliticalSystemSet → (PoliticalSystemId → IdeologyId → Prop) → PoliticalSystemSet)
  | organization (id : OrgId)
  | stateOrganization (state : TemporalOrganization)
  | ideology (value : IdeologyId)
  | action (value : TemporalAction)
  | subjectClass (value : FundamentalSystemSubject)
  | predication (statement : Article1Paragraph2Statement)
  | possessive (attribution : PropertyAttribution OrgId StateSystemAttribute)
  | fundamentalRole (role : SystemRole)
  | systemAttribution (designation : StateSystemAttribute) (window : ProvisionWindow)
      (formula : FundamentalSystemStatementInputs → Prop)
  | systemAttribute (designation : StateSystemAttribute)
  | ideologyFeature (value : IdeologyFeature)
  | degreeAdverb (value : TemporalDegreeAdverb)
  | essentialQualifier (value : TemporalQualifier)
  | featureQualification (attribution : PropertyAttribution IdeologyFeature DegreeQualification)
  | universalScope (window : ProvisionWindow) (formula : FundamentalSystemStatementInputs → Article1ProtectionTarget →
      Article1ActorScope → (Day → OrganizationRegistration) → (Day → Nationality) →
      (Day → SystemProhibitionActor → Action → PoliticalSystemId → Prop) → Prop)
  | disjunction (left right : FundamentalSystemSubject)
  | prohibitiveForce (rule : SystemProhibitionRule)
  | sentenceEnd

private def socialistFundamentalReading : CnLaw.Interpretation.Reading CnLaw.LawSource.SourceText :=
  {
    aiFields := [.conclusion, .scopeNote, .methods, .externalFacts]
    source := constitutionFamily.source .amended2018 1 "2" "社会主义制度是中华人民共和国的根本制度。"
    methods := [.literal],conclusion := "社会主义制度为国家根本制度。"
    scopeNote := "制度性质为宪法规范表述，不定义任何具体组织或制裁。" }

private def systemProhibitionReading : CnLaw.Interpretation.Reading CnLaw.LawSource.SourceText :=
  {
    aiFields := [.conclusion, .scopeNote, .methods, .externalFacts]
    source := constitutionFamily.source .amended2018 1 "2" "禁止任何组织或者个人破坏社会主义制度。"
    methods := [.literal],conclusion := "任何组织或者个人均不得破坏社会主义制度。"
    scopeNote := "是否构成具体破坏及法律责任须另依法源认定。"
    externalFacts := ["具体行为及适用法律的破坏行为认定。"] }

@[legal_auxiliary "破坏动作绑定宪法第1条第2款；具体行为是否构成破坏另依法认定"]
def systemUnderminingAction : TemporalAction :=
  ⟨.undermine, readingsOfRetainedArticle1 "2" systemProhibitionReading⟩

@[legal_model] def prcFundamentalSystemAttribute : StateSystemAttribute :=
  ⟨prcOrgId, .fundamental, socialistSystemClass⟩

@[legal_model] def fundamentalSystemStatement : LegalModel Article1Paragraph2Statement :=
  ⟨socialistFundamentalReading, .fundamentalSystem prcFundamentalSystemAttribute⟩

@[legal_model] def partyLeadershipStatement : LegalModel Article1Paragraph2Statement :=
  ⟨partyLeadershipReading, .essentialCharacteristic communistPartyId partyLeadershipAction.id⟩

@[legal_model] def prcSystemProhibitionRule : SystemProhibitionRule :=
  ⟨PRC.id, systemUnderminingAction.id, prcFundamentalSystemAttribute.admissibleClass⟩

example : workerLeadershipAction.id = partyLeadershipAction.id := rfl
example : prcSystemProhibitionRule.normState = PRC.id := rfl
example : prcSystemProhibitionRule.action = systemUnderminingAction.id := rfl
example : (systemUnderminingAction.meaningAt (fun _ => none) 20180311).isEmpty = true := rfl
private def constitutionEffectFor (provision : CnLaw.LawSource.Provision) : Option ProvisionWindow :=
  (constitutionEditionWindows.find? fun row =>
    (constitutionFamily.reference? row.1).any fun ref =>
      provision.law == .registered ref.instrument && provision.edition == ref.key).map (·.2.1)

example : (systemUnderminingAction.meaningAt constitutionEffectFor 19821203).isEmpty = true := by decide
example : (systemUnderminingAction.meaningAt constitutionEffectFor 19821204).length = 1 := by decide
example : (systemUnderminingAction.meaningAt constitutionEffectFor 20180311).length = 1 := by decide

@[legal_model] def fundamentalSystemProhibition : LegalModel Article1Paragraph2Statement :=
  ⟨systemProhibitionReading, .prohibition prcSystemProhibitionRule⟩

/-- 第二款的三句是同一法源下的整体；分句视图保留各自的 Norm 定位。 -/
@[legal_model] def constitutionalArticle1Paragraph2 : LegalModel (List Article1Paragraph2Statement) :=
  ⟨{ source := constitutionFamily.source .amended2018 1 "2"
       (fundamentalSystemStatement.quotation ++ partyLeadershipStatement.quotation ++
         fundamentalSystemProhibition.quotation)
     methods := [.literal]
     conclusion := "本款同时陈述制度地位、领导特征和保护该制度的禁止规范。"
     scopeNote := "三句的法源和模型共同登记；本款不据此认定具体行为或制裁。" },
    [fundamentalSystemStatement.expected, partyLeadershipStatement.expected, fundamentalSystemProhibition.expected]⟩

example : constitutionalArticle1Paragraph2.quotation =
    fundamentalSystemStatement.quotation ++ partyLeadershipStatement.quotation ++
      fundamentalSystemProhibition.quotation := rfl

@[legal_model] def constitutionalArticle1Paragraph2Mapping : EnumerationMapping constitutionalArticle1Paragraph2 :=
  { entries := [(constitutionalArticle1Paragraph2.quotation, constitutionalArticle1Paragraph2.expected)] }

@[legal_model] def article1Paragraph2Validity : LegalModel ProvisionWindow :=
  ⟨constitutionalArticle1Paragraph2.reading, article1Paragraph2Window⟩

open CnLaw.Semantics.Shared.LegalIdentityRelations
open CnLaw.Interpretation (Candidate)

@[legal_model, legal_non_action] structure SystemProhibitionCase where
  conduct : ProhibitedSystemAct
  day : Day
  evidence : Article1ActorEvidence

/-- 只固定规范来自哪一国家及行为类型；行为是否实际发生须独立认定。 -/
@[legal_model] private def isSystemProtectionCase (c : SystemProhibitionCase) : Prop :=
  article1RetainedWindow.statusAt c.day = .inForce ∧
    c.conduct.state = prcSystemProhibitionRule.normState ∧ c.conduct.action = systemUnderminingAction.id ∧
    c.conduct.target = prcFundamentalSystemAttribute.admissibleClass

@[legal_model] private def personDomain (restricted : Bool) (c : SystemProhibitionCase) : Prop :=
  match c.conduct.actor with
  | .inl _ => False
  | .inr person => ((Article1ActorScope.mk false restricted).conditionAt c.evidence c.day (.inr person)).establishedP

@[legal_model] private def organizationDomain (restricted : Bool) (c : SystemProhibitionCase) : Prop :=
  match c.conduct.actor with
  | .inl org => ((Article1ActorScope.mk restricted false).conditionAt c.evidence c.day (.inl org)).establishedP
  | .inr _ => False

@[legal_auxiliary "由定序映射登记的竞争解释，不是独立的 Norm 对照"] def allPersonsScope : LegalModel (Candidate SystemProhibitionCase) :=
  ⟨{ fundamentalSystemProhibition.reading with
      conclusion := "所有个人"
      aiFields := [.conclusion, .scopeNote, .methods, .scopeEffect, .assumptions]
      scopeNote := "不要求中国国籍；也不单凭本款判断个案管辖。"
      assumptions := ["竞合候选，未由有权解释确认；仅审查变化的这一维度。"] },
    { id := "art1.2.person.all"
      provisionId := "cn_01_001:2018-03-11:1:2"
      methods := [.literal,.systematic]
      basis := {
        kind := .statutoryText
        sourceTitle := "中华人民共和国宪法第1条第2款"
        scopeNote := "此处仅据条文提出竞争读法，不作为有权解释。" }
      status := .unverified
      applies := personDomain false
      holds := fun c => personDomain false c ∧ isSystemProtectionCase c }⟩

@[legal_auxiliary "由定序映射登记的竞争解释，不是独立的 Norm 对照"] def chineseNationalsScope : LegalModel (Candidate SystemProhibitionCase) :=
  ⟨{ fundamentalSystemProhibition.reading with
      conclusion := "具有中国国籍的个人"
      aiFields := [.conclusion, .scopeNote, .methods, .scopeEffect, .assumptions]
      scopeEffect := some .restricted
      methods := [.literal, .systematic]
      scopeNote := "按行为日核对中国国籍。没有当日依据时保留条件，不按无国籍处理；候选未采纳。"
      assumptions := ["竞合候选，未由有权解释确认；仅审查变化的这一维度。"] },
    { id := "art1.2.person.chinese-nationality"
      provisionId := "cn_01_001:2018-03-11:1:2"
      methods := [.literal,.systematic]
      basis := {
        kind := .statutoryText
        sourceTitle := "中华人民共和国宪法第1条第2款"
        scopeNote := "此处仅据条文提出竞争读法，不作为有权解释。" }
      status := .unverified
      applies := personDomain true
      holds := fun c => personDomain true c ∧ isSystemProtectionCase c }⟩

@[legal_auxiliary "由定序映射登记的竞争解释，不是独立的 Norm 对照"] def allOrganizationsScope : LegalModel (Candidate SystemProhibitionCase) :=
  ⟨{ fundamentalSystemProhibition.reading with
      conclusion := "所有组织"
      aiFields := [.conclusion, .scopeNote, .methods, .scopeEffect, .assumptions]
      scopeNote := "不以在中国注册为主体条件。"
      assumptions := ["竞合候选，未由有权解释确认；仅审查变化的这一维度。"] },
    { id := "art1.2.organization.all"
      provisionId := "cn_01_001:2018-03-11:1:2"
      methods := [.literal,.systematic]
      basis := {
        kind := .statutoryText
        sourceTitle := "中华人民共和国宪法第1条第2款"
        scopeNote := "此处仅据条文提出竞争读法，不作为有权解释。" }
      status := .unverified
      applies := organizationDomain false
      holds := fun c => organizationDomain false c ∧ isSystemProtectionCase c }⟩

@[legal_auxiliary "由定序映射登记的竞争解释，不是独立的 Norm 对照"] def chinaRegisteredOrganizationsScope : LegalModel (Candidate SystemProhibitionCase) :=
  ⟨{ fundamentalSystemProhibition.reading with
      conclusion := "在中国注册的组织"
      aiFields := [.conclusion, .scopeNote, .methods, .scopeEffect, .assumptions]
      scopeEffect := some .restricted
      methods := [.literal, .systematic]
      scopeNote := "按行为日核对在中国的登记。找不到当日依据不等于未注册；登记不直接决定管辖权。"
      assumptions := ["竞合候选，未由有权解释确认；仅审查变化的这一维度。"] },
    { id := "art1.2.organization.china-registered"
      provisionId := "cn_01_001:2018-03-11:1:2"
      methods := [.literal,.systematic]
      basis := {
        kind := .statutoryText
        sourceTitle := "中华人民共和国宪法第1条第2款"
        scopeNote := "此处仅据条文提出竞争读法，不作为有权解释。" }
      status := .unverified
      applies := organizationDomain true
      holds := fun c => organizationDomain true c ∧ isSystemProtectionCase c }⟩

@[legal_auxiliary "第三句的按日判断：逐日量化适用的主体及行为对象"]
def article1ProhibitionOn (inputs : FundamentalSystemStatementInputs) (reading : Article1ProtectionTarget)
    (eligible : Day → SystemProhibitionActor → Prop)
    (prohibited : Day → SystemProhibitionActor → Action → PoliticalSystemId → Prop)
    (day : Day) : Prop :=
  article1RetainedWindow.statusAt day = .inForce ∧
  ∃ members : PoliticalSystemSet, reading.selectsSystemsAt inputs day members ∧
    ∀ actor : SystemProhibitionActor, eligible day actor →
      ∀ system, members system → prohibited day actor prcSystemProhibitionRule.action system

@[legal_auxiliary "第三句的效力范围限定"]
def article1ProhibitionForScope (inputs : FundamentalSystemStatementInputs) (reading : Article1ProtectionTarget)
    (scope : Article1ActorScope) (registration : Day → OrganizationRegistration)
    (nationality : Day → Nationality)
    (prohibited : Day → SystemProhibitionActor → Action → PoliticalSystemId → Prop) : Prop :=
  article1OnEffectiveDays (article1ProhibitionOn inputs reading
    (fun day => scope.eligible (registration day) (nationality day)) prohibited)

@[legal_auxiliary "第三句按日判断的事实及解释输入；缺项不会变成任意命题"]
structure Article1ProhibitionInputs where
  interpretation : FundamentalSystemStatementInputs
  reading : Article1ProtectionTarget
  scope : Article1ActorScope
  evidence : Article1ActorEvidence

/-- 具体行为的适用范围；未核条件不等同于适用或不适用。 -/
@[legal_auxiliary "按行为日核对主体、所选解释及具体制度"]
def Article1ProhibitionInputs.appliesTo (inputs : Article1ProhibitionInputs)
    (day : Day) (actor : SystemProhibitionActor) (action : Action) (system : PoliticalSystemId) :
    ConditionalApplicability IdentityRequirement :=
  ⟨article1RetainedWindow.statusAt day = .inForce ∧
    action = prcSystemProhibitionRule.action ∧
    inputs.reading.includes inputs.interpretation day system,
    inputs.scope.conditionAt inputs.evidence day actor⟩

/-- 用明确的法律日历核对日精度法源，事实记录仍按真实查询时点筛选。 -/
private def article1PropertiesAtInstant
    (entries : List (TemporalProperty Instant Subject Key Value CnLaw.LawSource.SourceText))
    (instant : Instant) : List (TemporalProperty Day Subject Key Value CnLaw.LawSource.SourceText) :=
  (entries.filter (fun entry => entry.period.contains instant)).map fun entry =>
    ⟨entry.subject, entry.key, entry.value, ⟨fun _ => true⟩, entry.basis⟩

/-- 时点查询的证据和解释输入；日历投影只用于法源效力，并不折叠日内事实。 -/
structure Article1InstantInputs (Instant : Type) where
  clock : CnLaw.TemporalValidity.EditionClock Instant
  systems : PoliticalSystemSet
  readings : IdeologyId → List ConceptReading
  classifications : (id : IdeologyId) → (reading : ConceptReading) → List (SystemClassification reading)
  validity : CnLaw.LawSource.Provision → Option ProvisionWindow
  systemAttributes : List (TemporalProperty Instant OrgId SystemRole PoliticalSystemId CnLaw.LawSource.SourceText)
  fundamentalSystemSets : List (TemporalProperty Instant OrgId SystemRole PoliticalSystemSet CnLaw.LawSource.SourceText)
  choiceAt : Instant → Option FundamentalSystemReadingChoice
  chineseChoiceAt : Instant → Option FundamentalSystemReadingChoice
  actorHistory : IdentityHistory Instant CnLaw.LawSource.SourceText
  actorValidity : CnLaw.LawSource.Provision → Option ProvisionWindow

/-- 以下适配结果只用于同一次内部查询，不是把一点的事实扩展成整日事实。 -/
private def Article1InstantInputs.interpretationAt (inputs : Article1InstantInputs Instant)
    (instant : Instant) : FundamentalSystemStatementInputs :=
  { facts := {
      systems := inputs.systems
      readings := inputs.readings
      classifications := inputs.classifications
      validity := inputs.validity
      systemAttributes := article1PropertiesAtInstant inputs.systemAttributes instant
      fundamentalSystemSets := article1PropertiesAtInstant inputs.fundamentalSystemSets instant }
    choiceAt := fun _ => inputs.choiceAt instant
    chineseChoiceAt := fun _ => inputs.chineseChoiceAt instant }

/-- 在实际时点核对款首的制度集合；相关成文法仍按所给法律日历判定效力。 -/
def Article1InstantInputs.fundamentalAt (inputs : Article1InstantInputs Instant) (instant : Instant) : Prop :=
  fundamentalSystemAt (inputs.interpretationAt instant) (inputs.clock.legalDay instant)

/-- 查询行为发生时的制度、国籍和登记；同一法律日内也可能得到不同结论。 -/
def Article1InstantInputs.prohibitionAppliesAt (inputs : Article1InstantInputs Instant)
    (instant : Instant) (reading : Article1ProtectionTarget) (scope : Article1ActorScope)
    (actor : SystemProhibitionActor) (action : Action) (system : PoliticalSystemId) :
    ConditionalApplicability IdentityRequirement :=
  let daily : Article1ProhibitionInputs :=
    { interpretation := inputs.interpretationAt instant
      reading := reading
      scope := scope
      evidence := {
        history := {
          nationality := article1PropertiesAtInstant inputs.actorHistory.nationality instant
          registration := article1PropertiesAtInstant inputs.actorHistory.registration instant }
        validity := inputs.actorValidity } }
  daily.appliesTo (inputs.clock.legalDay instant) actor action system

/-- 宪法分句的全称规范在真实时点解释；并不把个案的「待核」视为规范例外。 -/
structure Article1InstantProhibitionFormulaContext (Instant : Type) where
  inputs : Article1InstantInputs Instant
  reading : Article1ProtectionTarget
  scope : Article1ActorScope
  registration : Instant → OrganizationRegistration
  nationality : Instant → Nationality
  prohibited : Instant → SystemProhibitionActor → Action → PoliticalSystemId → Prop

def Article1InstantProhibitionFormulaContext.holdsAt
    (context : Article1InstantProhibitionFormulaContext Instant) (instant : Instant) : Prop :=
  article1ProhibitionOn (context.inputs.interpretationAt instant) context.reading
    (fun _ => context.scope.eligible (context.registration instant) (context.nationality instant))
    (fun _ => context.prohibited instant) (context.inputs.clock.legalDay instant)

example (entries : List (TemporalProperty (Day × Nat) OrgId SystemRole PoliticalSystemId CnLaw.LawSource.SourceText))
    (entry : TemporalProperty (Day × Nat) OrgId SystemRole PoliticalSystemId CnLaw.LawSource.SourceText)
    (day : Day) (hEntries : entries = [entry])
    (hFirst : entry.period.contains (day, 1) = true)
    (hSecond : entry.period.contains (day, 2) = false) :
    (article1PropertiesAtInstant entries (day, 1)).length = 1 ∧
    article1PropertiesAtInstant entries (day, 2) = [] := by
  simp [article1PropertiesAtInstant, hEntries, hFirst, hSecond]

-- 合成日内事实，仅检验查询精度，不登记任何真实国籍事实。
private def article1InstantTestInputs : Article1InstantInputs (Day × Nat) where
  clock := ⟨Prod.fst⟩
  systems := fun _ => False
  readings := fun _ => []
  classifications := fun _ _ => []
  validity := fun _ => none
  systemAttributes := []
  fundamentalSystemSets := []
  choiceAt := fun _ => none
  chineseChoiceAt := fun _ => none
  actorHistory :=
    let actor : PersonId := ⟨"synthetic-person"⟩
    let label := PropertyBasis.recorded systemProhibitionReading.source
    ⟨[⟨actor, PRC.id, true, ⟨fun t => t.2 == 1⟩, label⟩,
      ⟨actor, PRC.id, false, ⟨fun t => t.2 == 2⟩, label⟩], []⟩
  actorValidity := fun _ => none

example :
    let decideAt instant := (article1InstantTestInputs.prohibitionAppliesAt instant .socialistClass
      ⟨false, true⟩ (.inr ⟨"synthetic-person"⟩) .undermine ⟨"synthetic-system"⟩).identityCondition
    decideAt (20180311, 1) = .established ∧ decideAt (20180311, 2) = .excluded :=
  ⟨rfl, rfl⟩

/-- 整句命题查询所需的具名关系，和个案的有据适用查询分开。 -/
structure Article1ProhibitionFormulaContext where
  interpretation : FundamentalSystemStatementInputs
  reading : Article1ProtectionTarget
  scope : Article1ActorScope
  registration : Day → OrganizationRegistration
  nationality : Day → Nationality
  prohibited : Day → SystemProhibitionActor → Action → PoliticalSystemId → Prop

def Article1ProhibitionFormulaContext.holdsOn (c : Article1ProhibitionFormulaContext) (day : Day) : Prop :=
  article1ProhibitionOn c.interpretation c.reading
    (fun t => c.scope.eligible (c.registration t) (c.nationality t)) c.prohibited day

example (inputs : Article1ProhibitionInputs) (day : Day) (actor : SystemProhibitionActor)
    (action : Action) (system : PoliticalSystemId) (outside : article1RetainedWindow.statusAt day ≠ .inForce) :
    ¬ (inputs.appliesTo day actor action system).established := fun h => outside h.1.1

example (inputs : Article1ProhibitionInputs) (day : Day) (actor : SystemProhibitionActor)
    (action : Action) (system : PoliticalSystemId)
    (missing : ∀ members, ¬ inputs.reading.selectsSystemsAt inputs.interpretation day members) :
    ¬ (inputs.appliesTo day actor action system).established := by
  rintro ⟨⟨_, _, members, selected, _⟩, _⟩
  exact missing members selected

example (e : Article1ActorEvidence) (day : Day) (actor : SystemProhibitionActor) :
    (Article1ActorScope.mk false false).evidenceAt e day actor = .established := by
  cases actor <;> rfl

example (scope : Article1ActorScope) (e : Article1ActorEvidence) (day : Day) (person : PersonId)
    (missing : scope.evidenceAt e day (.inr person) = .undetermined) :
    scope.conditionAt e day (.inr person) = .requires (.nationality person PRC.id) := by
  simp [Article1ActorScope.conditionAt, missing]

example (scope : Article1ActorScope) (e : Article1ActorEvidence) (day : Day) (org : OrgId)
    (missing : scope.evidenceAt e day (.inl org) = .undetermined) :
    scope.conditionAt e day (.inl org) = .requires (.organizationRegistration org PRC.id) := by
  simp [Article1ActorScope.conditionAt, missing]

example (scope : Article1ActorScope) (e : Article1ActorEvidence) (day : Day)
    (actor : SystemProhibitionActor) (opposite : scope.evidenceAt e day actor = .negated) :
    ¬ (scope.conditionAt e day actor).establishedP := by
  simp [Article1ActorScope.conditionAt, opposite, ScopeCondition.establishedP]

example (scope : Article1ActorScope) (registration : OrganizationRegistration) (nationality : Nationality)
    (org : OrgId) (restricted : scope.requireChinaRegistration = true) :
    scope.eligible registration nationality (.inl org) ↔ registration org prcOrgId := by
  simp [Article1ActorScope.eligible, restricted]

example (scope : Article1ActorScope) (registration : OrganizationRegistration) (nationality : Nationality)
    (person : CnLaw.Objects.PersonId) (restricted : scope.requireChineseNationality = true) :
    scope.eligible registration nationality (.inr person) ↔ nationality person prcOrgId := by
  simp [Article1ActorScope.eligible, restricted]

/-- 复核只改变对象范围，不复制制度定义；窗口外不适用本版候选。 -/
@[legal_model, legal_non_action] structure Article1ProtectionTargetCase where
  interpretation : FundamentalSystemStatementInputs
  day : Day
  target : PoliticalSystemId

@[legal_auxiliary "改变所指范围时共用同一个候选判断公式"]
def targetScope (reading : Article1ProtectionTarget) (c : Article1ProtectionTargetCase) : Prop :=
  article1RetainedWindow.statusAt c.day = .inForce ∧ reading.includes c.interpretation c.day c.target

@[legal_auxiliary "两种受保护对象解释都来自第三句；没有默认选择"]
def protectionTargetCandidate (tag conclusion note : String) (reading : Article1ProtectionTarget) :
    LegalModel (Candidate Article1ProtectionTargetCase) :=
  ⟨{ fundamentalSystemProhibition.reading with
      conclusion := conclusion
      aiFields := [.conclusion, .scopeNote, .methods, .scopeEffect, .assumptions]
      scopeNote := note
      assumptions := ["竞争解释，未由有权解释确认；只改变行为对象的指代。"] },
    { id := tag
      provisionId := "cn_01_001:2018-03-11:1:2"
      methods := [.literal, .systematic]
      basis := { kind := .statutoryText, sourceTitle := "中华人民共和国宪法第1条第2款" }
      status := .unverified
      applies := targetScope reading
      holds := targetScope reading }⟩

@[legal_auxiliary "由定序映射登记的竞争解释，不是独立的 Norm 对照"] def generalSocialistSystemScope : LegalModel (Candidate Article1ProtectionTargetCase) :=
  protectionTargetCandidate "art1.2.system.general" "社会主义制度集合中的任何制度"
    "沿用首句同一个按时点选择的社会主义解释和归类判据；每个选择单独判断，不限定为中国当时的一项制度。" .socialistClass

@[legal_auxiliary "由定序映射登记的竞争解释，不是独立的 Norm 对照"] def datedChineseCharacteristicSystemScope : LegalModel (Candidate Article1ProtectionTargetCase) :=
  let candidate := protectionTargetCandidate "art1.2.system.chinese-characteristics-at-date"
    "行为日的中国特色社会主义制度"
    "把同款2018年新增中句作为此限缩读法的体系解释依据，不表示中句已明定限缩。须另证行为日实行的制度及两项归类。" .chineseSystemAtDate
  { candidate with reading := { candidate.reading with
      methods := [.systematic]
      scopeEffect := some .restricted
      supporting := [⟨protectionReadingContext.source, .relatedProvision,
        "2018年新增中句提供同款解释语境；不独立证明末句应当限缩。"⟩] } }

@[legal_model, legal_non_action] inductive Article1Paragraph2ReviewComponent where
  | ordinary (value : Article1Paragraph2Component)
  | typed (value : Article1Paragraph2Component) (binding : ReviewTypeBinding)
  | alternatives (value : Article1Paragraph2Component)
      (first second : LegalModel (Candidate SystemProhibitionCase))
  | targetAlternatives (value : Article1Paragraph2Component)
      (general atDate : LegalModel (Candidate Article1ProtectionTargetCase))

example : article1Paragraph2Validity.expected = edition2018.validityWindow := rfl
example : article1Paragraph2Window.statusAt 20180310 = .notYetInForce := by decide
example : article1Paragraph2Window.statusAt 20180311 = .inForce := by decide
example (facts : Article1SystemFacts) (day : Day) (system : PoliticalSystemId)
    (missing : facts.systemForRoleAt .inUse day = none) :
    ¬ facts.chineseSystemAt day system := by
  simp [Article1SystemFacts.chineseSystemAt, Article1SystemFacts.chineseSystemSetAt, missing]

example (facts : Article1SystemFacts) (day : Day)
    (unknown : facts.meaningsAt .socialism day = []) :
    facts.uniqueSystemsAt .socialism day = none := by
  simp [Article1SystemFacts.uniqueSystemsAt, unknown]

example (facts : Article1SystemFacts) (day : Day) (left right : ConceptReading)
    (competing : facts.meaningsAt .socialism day = [left, right]) :
    facts.uniqueSystemsAt .socialism day = none := by
  simp [Article1SystemFacts.uniqueSystemsAt, competing]

example (facts : Article1SystemFacts) (day : Day) (reading : ConceptReading)
    (one : facts.meaningsAt .socialism day = [reading])
    (missing : facts.classifications .socialism reading = []) :
    facts.uniqueSystemsAt .socialism day = none := by
  simp [Article1SystemFacts.uniqueSystemsAt, Article1SystemFacts.systemsForReadingAt, one, missing]

example (inputs : FundamentalSystemStatementInputs) (day : Day) (reading : Article1ProtectionTarget)
    (missing : ∀ members, ¬ reading.selectsSystemsAt inputs day members)
    (eligible : Day → SystemProhibitionActor → Prop)
    (prohibited : Day → SystemProhibitionActor → Action → PoliticalSystemId → Prop) :
    ¬ article1ProhibitionOn inputs reading eligible prohibited day := by
  rintro ⟨_, members, selected, _⟩
  exact missing members selected

-- 即使两种解释同时有效，每次明确选定一种，款首与款末仍得到同一个集合。
example (first second : FundamentalSystemStatementInputs) (day : Day)
    (left right : PoliticalSystemSet)
    (firstSelected : first.socialistSystemSetAt day left)
    (secondSelected : second.socialistSystemSetAt day right) :
    Article1ProtectionTarget.socialistClass.selectsSystemsAt first day left ∧
    Article1ProtectionTarget.socialistClass.selectsSystemsAt second day right :=
  ⟨firstSelected, secondSelected⟩

@[legal_auxiliary "以第2款首句的解释确定根本制度限定词的语义"]
def fundamentalQualifier : TemporalQualifier :=
  ⟨.fundamental, readingsOfRetainedArticle1 "2" fundamentalSystemStatement.reading⟩

@[legal_auxiliary "本质性限定的是特征；其具体含义由第2款第二句的解释给出"]
def essentialQualifier : TemporalQualifier :=
  ⟨.essential, [partyLeadershipStatement.reading]⟩

@[legal_auxiliary "最是修饰本质性的程度副词，不指定数值刻度或唯一最高项"]
def superlativeAdverb : TemporalDegreeAdverb :=
  ⟨.superlative, [partyLeadershipStatement.reading]⟩

@[legal_auxiliary "同一法源下由程度副词与本质性限定组合而成"]
def essentialFeatureQualification : DegreeQualification :=
  ⟨superlativeAdverb, essentialQualifier⟩

@[legal_auxiliary "把最本质这一限定实际用于中国特色社会主义的特征；党的领导是属性值"]
def partyLeadershipFeature : IdeologyFeature :=
  { subject := .socialismWithChineseCharacteristics
    key := (essentialFeatureQualification.degree.id, essentialFeatureQualification.qualifier.id)
    value := (communistPartyId, partyLeadershipAction.id)
    period := PropertyPeriod.ofDays edition2018.firstDay (edition2018.ending.map Prod.fst)
    basis := .interpreted partyLeadershipReading }

/-- 第1条的属性视图：复用既有概念的身份和解释，属性仍用内核的 TemporalProperty。 -/
@[legal_auxiliary "同一时变主义对象包含解释与有据属性，不替换通用 Ideology 接口"]
abbrev Article1IdeologyObject :=
  TemporalObject Day IdeologyId (DegreeAdverbKind × QualifierKind) (OrgId × Action) CnLaw.LawSource.SourceText

@[legal_auxiliary "在同一概念上装载本条给出的属性，不复制概念解释"]
def Article1SystemFacts.ideologyObject (facts : Article1SystemFacts) (id : IdeologyId) :
    Article1IdeologyObject :=
  let concept := facts.ideology id
  ⟨concept.id, concept.readings, [partyLeadershipFeature].filter (fun p => p.subject == concept.id)⟩

@[legal_auxiliary "表示「的」连接的是限定词和特征，而非整个句子的关系"]
def essentialFeatureAttribution : PropertyAttribution IdeologyFeature DegreeQualification :=
  ⟨partyLeadershipFeature, essentialFeatureQualification⟩

@[legal_auxiliary "从对象取其有据的时变属性；记录型依据也必须在查询日有效"]
def Article1IdeologyObject.featuresAt (object : Article1IdeologyObject)
    (validity : CnLaw.LawSource.Provision → Option ProvisionWindow)
    (key : DegreeAdverbKind × QualifierKind) (day : Day) : List IdeologyFeature :=
  object.sourceVerifiedAttributesAt validity key day

@[legal_auxiliary "直接从该主义对象查最本质特征；缺少有效记录不推出否定"]
def Article1IdeologyObject.leadershipStatusAt (object : Article1IdeologyObject)
    (validity : CnLaw.LawSource.Provision → Option ProvisionWindow) (day : Day) : FactStatus :=
  if article1Paragraph2Window.statusAt day == .inForce &&
      object.id == partyLeadershipFeature.subject &&
      (object.featuresAt validity partyLeadershipFeature.key day).any
        (fun feature => feature.value == (communistPartyId, partyLeadershipAction.id))
  then .established else .undetermined

@[legal_auxiliary "第二句从同一个中国特色社会主义对象查询，不接收另传的属性清单或具体制度"]
def leadershipEssentialOn (facts : Article1SystemFacts) (day : Day) : Prop :=
  (facts.ideologyObject .socialismWithChineseCharacteristics).leadershipStatusAt facts.validity day = .established

/-- 新增中句的属性记录仅有日精度法源，不在日期上擅填具体时刻。 -/
def Article1InstantInputs.leadershipEssentialAt (inputs : Article1InstantInputs Instant)
    (instant : Instant) : Prop :=
  leadershipEssentialOn (inputs.interpretationAt instant).facts (inputs.clock.legalDay instant)

example (facts : Article1SystemFacts) (id : IdeologyId) :
    (facts.ideologyObject id).id = (facts.ideology id).id ∧
    (facts.ideologyObject id).readings = (facts.ideology id).readings := ⟨rfl, rfl⟩
example (facts : Article1SystemFacts) :
    (facts.ideologyObject .socialismWithChineseCharacteristics).attributes = [partyLeadershipFeature] := rfl
example (facts : Article1SystemFacts) :
    (facts.ideologyObject .socialism).attributes = [] := rfl
example : partyLeadershipFeature.subject = .socialismWithChineseCharacteristics := rfl
example : partyLeadershipFeature.key = (.superlative, .essential) := rfl

private def featureFixture : Article1IdeologyObject :=
  ⟨.socialismWithChineseCharacteristics, [], [partyLeadershipFeature]⟩

example : featureFixture.leadershipStatusAt constitutionEffectFor 20180311 = .established := by decide
example : featureFixture.leadershipStatusAt constitutionEffectFor 20180310 = .undetermined := by decide
example : featureFixture.leadershipStatusAt (fun _ => none) 20180311 = .undetermined := by decide
example : Article1IdeologyObject.leadershipStatusAt ({featureFixture with attributes := []})
    constitutionEffectFor 20180311 = .undetermined := by decide
example : Article1IdeologyObject.leadershipStatusAt ({featureFixture with id := .socialism})
    constitutionEffectFor 20180311 = .undetermined := by decide
example : Article1IdeologyObject.leadershipStatusAt ({featureFixture with attributes := [{partyLeadershipFeature with subject := .socialism}]})
    constitutionEffectFor 20180311 = .undetermined := by decide
example : Article1IdeologyObject.leadershipStatusAt ({featureFixture with attributes := [{partyLeadershipFeature with key := (.superlative, .fundamental)}]})
    constitutionEffectFor 20180311 = .undetermined := by decide
example : Article1IdeologyObject.leadershipStatusAt ({featureFixture with attributes := [{partyLeadershipFeature with basis := .recorded partyLeadershipReading.source}]})
    (fun _ => none) 20180311 = .undetermined := by decide
example : Article1IdeologyObject.leadershipStatusAt ({featureFixture with attributes := [partyLeadershipFeature,
    {partyLeadershipFeature with value := (PRC.id, partyLeadershipAction.id)}]})
    constitutionEffectFor 20180311 = .established := by decide

example : essentialFeatureQualification.degree.id = .superlative := rfl
example : essentialFeatureQualification.qualifier.id = .essential := rfl

-- 三个词的解释都不能从缺省的法源效力推断。
example : foundationQualifier.meaningAt (fun _ => none) 20180311 = [] := rfl
example : fundamentalQualifier.meaningAt (fun _ => none) 20180311 = [] := rfl
example : essentialQualifier.meaningAt (fun _ => none) 20180311 = [] := rfl
example : superlativeAdverb.meaningAt (fun _ => none) 20180311 = [] := rfl
example : (foundationQualifier.meaningAt constitutionEffectFor 19821204).length = 1 := by decide
example : (fundamentalQualifier.meaningAt constitutionEffectFor 19821203).length = 0 := by decide
example : (fundamentalQualifier.meaningAt constitutionEffectFor 19821204).length = 1 := by decide
example : (fundamentalQualifier.meaningAt constitutionEffectFor 20180311).length = 1 := by decide
example :
    (essentialQualifier.meaningAt (fun _ => some edition2018.validityWindow) 20180311).length = 1 := by decide

private def fundamentalSentenceScope : List ReviewScopeFacet := [
  ⟨"主体", "中华人民共和国；只讨论该国的根本制度属性。"⟩,
  ⟨"制度范围", "按行为或查询日明示选定社会主义的解释和归类判据，比较该集合与根本制度集合。"⟩,
  ⟨"必要依据", "该日的概念解释、归类判据与根本制度记录均须有有效法源；缺一不作确定判断。"⟩]

private def leadershipSentenceScope : List ReviewScopeFacet := [
  ⟨"对象", "同一时变的中国特色社会主义概念，不要求输入某一具体制度。"⟩,
  ⟨"性质", "中国共产党领导这一属性值，受「最本质」限定；不推定具体职权。"⟩,
  ⟨"必要依据", "同款新增中句须在该时点有效；无有效属性记录不视为否定。"⟩]

private def prohibitionScope (hasRestrictiveContext : Bool) : List ReviewScopeFacet := [
  ⟨"主体", "按所选主体解释核对行为日的组织登记或个人国籍；一般读法不要求这两项。"⟩,
  ⟨"行为", "仅评价「破坏」；是否有具体破坏事实及法律责任须另核。"⟩,
  ⟨"制度范围", if hasRestrictiveContext then
      "一般读法复用款首所选制度集合。限缩候选另需同款新增中句，及行为日具体制度和两项所选归类的证据。"
    else "与款首共用同一时点所选制度集合；本版没有登记限缩所需的同版语境。"⟩,
  ⟨"未核条件", "待核登记、国籍或制度证据不是已成立，也不推出许可。"⟩]

def fundamentalSystemComponents :
    OrderedSourceMapping fundamentalSystemStatement Article1Paragraph2ReviewComponent :=
  { components := [
    ⟨"社会主义", "setCriterion", "词项表示时变概念对象；按日期另查既有通用解释，不把查询结果当作词项的类型。", .typed (.ideology .socialism) (.termInContext (fun (context : Article1SystemFacts) => context.ideology .socialism)), [], [.conclusion, .scopeFacets]⟩,
    ⟨"制度", "system", "按所选解释绑定的制度归类判据取得左侧集合；右侧也是制度集合。", .typed (.classifiedSystemFamily socialistSystemClass) (.termInContext (fun (systems : PoliticalSystemSet) (reading : ConceptReading) (classification : SystemClassification reading) => fundamentalComparisonSet systems reading classification)), [], [.conclusion, .scopeFacets]⟩,
    ⟨"是", "relation", "在该句的沿用效力范围内逐日比较：按当日所选解释得到的社会主义制度集合，与根本制度集合相等。",
      .typed (.systemAttribution prcFundamentalSystemAttribute article1RetainedWindow fundamentalSystemMembership)
        (.termWithExamples systemSetsEqual [
          ⟨"若所选解释只指当天有据识别的中国特色社会主义制度 S，左侧是单元素集合 {S}，右侧根本制度集合也就是 {S}。",
            _, fundamentalSetIsDatedChineseSingleton⟩,
          ⟨"若所选解释指参考日前、在核对范围内曾实行的全部中国特色社会主义制度，则其中每项都属于参考日的根本制度集合；不表示本版宪法追溯生效。",
            _, historicalChineseSystemIsFundamental⟩]), [], [.conclusion, .scopeFacets]⟩,
    ⟨"中华人民共和国", "organization", "与第1款引用同一个共享国家对象。", .typed (.stateOrganization PRC) (.term PRC), [], [.conclusion, .scopeFacets]⟩,
    ⟨"的", "modification", "将根本制度属性归于中华人民共和国。", .typed
      (.possessive ⟨PRC.id, prcFundamentalSystemAttribute⟩)
      (.term (⟨PRC.id, prcFundamentalSystemAttribute⟩ : PropertyAttribution OrgId StateSystemAttribute)), [], [.conclusion, .scopeFacets]⟩,
    ⟨"根本", "qualifier", "限定中华人民共和国的制度属性为根本地位；按时点读取首句解释。", .typed (.fundamentalRole prcFundamentalSystemAttribute.role) (.term fundamentalQualifier), [], [.conclusion, .scopeFacets]⟩,
    ⟨"制度", "systemAttribute", "根本制度是中华人民共和国的制度属性；其值是当日的制度集合，不是单一制度。", .typed (.systemAttribute prcFundamentalSystemAttribute) (.referent (fun (input : Article1SystemFacts × Day) => input.1.fundamentalSetOn input.2)), [], [.conclusion, .scopeFacets]⟩,
    ⟨"。", "punctuation", "在真实时点比较制度集合；版本效力仍由法律日历和 Editions 判定。", .typed .sentenceEnd (.polymorphicTerm ``Article1InstantInputs.fundamentalAt), fundamentalSentenceScope, [.conclusion, .scopeFacets]⟩] }

def partyLeadershipComponents :
    OrderedSourceMapping partyLeadershipStatement Article1Paragraph2ReviewComponent :=
  { components := [
    ⟨"中国共产党", "organization", "领导动作的组织主体，复用现有组织身份。", .ordinary (.organization communistPartyId), [], [.conclusion, .scopeFacets]⟩,
    ⟨"领导", "action", "党的领导动作，按该句法源核对解释；不推定具体职权。", .typed (.action partyLeadershipAction) (.term partyLeadershipAction), [], [.conclusion, .scopeFacets]⟩,
    ⟨"是", "relation", "把中国共产党领导赋为该特征的值；本词项不承载整句的时效命题。", .typed (.predication partyLeadershipStatement.expected) (.term isLeadershipFeature), [], [.conclusion, .scopeFacets]⟩,
    ⟨"中国特色社会主义", "referent", "与既有主义概念共用身份和解释；特征由同一时变对象按时点查询，不指某日实行的具体制度。", .typed (.ideology .socialismWithChineseCharacteristics) (.termInContext (fun (context : Article1SystemFacts) => context.ideologyObject .socialismWithChineseCharacteristics)), [], [.conclusion, .scopeFacets]⟩,
    ⟨"最", "degreeAdverb", "最高程度副词，修饰本质性，不规定数值门槛或唯一最高项。", .typed (.degreeAdverb superlativeAdverb) (.term superlativeAdverb), [], [.conclusion, .scopeFacets]⟩,
    ⟨"本质", "qualifier", "本质性是对特征的定性限定；本句另由程度副词修饰它。", .typed (.essentialQualifier essentialQualifier) (.term essentialQualifier), [], [.conclusion, .scopeFacets]⟩,
    ⟨"的", "modification", "把由最和本质组合成的限定接到特征上。", .typed (.featureQualification essentialFeatureAttribution) (.term essentialFeatureAttribution), [], [.conclusion, .scopeFacets]⟩,
    ⟨"特征", "property", "中国特色社会主义的时变属性；限定为最本质，属性值为中国共产党领导。", .typed (.ideologyFeature partyLeadershipFeature) (.term partyLeadershipFeature), [], [.conclusion, .scopeFacets]⟩,
    ⟨"。", "punctuation", "在真实时点查询领导特征；第二句的法源仅提供日精度的效力。", .typed .sentenceEnd (.polymorphicTerm ``Article1InstantInputs.leadershipEssentialAt), leadershipSentenceScope, [.conclusion, .scopeFacets]⟩] }

def fundamentalSystemProhibitionComponents :
    OrderedSourceMapping fundamentalSystemProhibition Article1Paragraph2ReviewComponent :=
  { components := [
    ⟨"禁止", "modality", "这条禁令属于中华人民共和国宪法；针对后述行为，不把中华人民共和国当作破坏行为的主体。", .typed (.prohibitiveForce prcSystemProhibitionRule) (.term prcSystemProhibitionRule), (prohibitionScope true), [.conclusion, .scopeFacets]⟩,
    ⟨"任何", "quantifier", "Lean 以 ∀ 量化满足所选条件的每个具体组织或个人；该禁止属于中华人民共和国宪法，不预先选定制度的指称范围。",
      .ordinary (.universalScope article1RetainedWindow article1ProhibitionForScope),
      [⟨"量化", "逐一覆盖该解释下的具体组织或个人，而不是只比较两个主体类别。"⟩,
       ⟨"条件", "限缩时核对行为日的组织登记或个人国籍；未核事实保留为具体条件。"⟩], [.conclusion, .scopeFacets]⟩,
    ⟨"组织", "subject", "一种主体类别，不是某个具名组织。", .alternatives (.subjectClass .organization) allOrganizationsScope chinaRegisteredOrganizationsScope, [], [.conclusion, .scopeFacets]⟩,
    ⟨"或者", "coordination", "任一主体类别即落入范围，不要求同时属于两类。", .ordinary (.disjunction .organization .person), [], [.conclusion, .scopeFacets]⟩,
    ⟨"个人", "subject", "与组织并列的主体类别。", .alternatives (.subjectClass .person) allPersonsScope chineseNationalsScope, [], [.conclusion, .scopeFacets]⟩,
    ⟨"破坏", "action", "禁令所指的动作；按时点和法源查询解释，具体事实是否构成破坏须另核。", .typed (.action systemUnderminingAction) (.term systemUnderminingAction), [], [.conclusion, .scopeFacets]⟩,
    ⟨"社会主义", "setCriterion", "和首句复用同日的社会主义含义；不因处于末句而另造认识标准。", .typed (.ideology .socialism) (.termInContext (fun (context : Article1SystemFacts) => context.ideology .socialism)), [], [.conclusion, .scopeFacets]⟩,
    ⟨"制度", "system", "一般读法与首句共用同一时点所选解释下的社会主义制度集合；另可限于当时的中国特色社会主义制度。", .targetAlternatives (.classifiedSystemFamily socialistSystemClass) generalSocialistSystemScope datedChineseCharacteristicSystemScope, [], [.conclusion, .scopeFacets]⟩,
    ⟨"。", "punctuation", "该时点的全称禁令；主体和制度事实不因同属一天而合并。", .typed .sentenceEnd (.polymorphicTerm ``Article1InstantProhibitionFormulaContext.holdsAt), (prohibitionScope true), [.conclusion, .scopeFacets]⟩] }

/-- 跨版定序映射复用同一词项模型；只有逐字相等的独立法源才能绑定。 -/
private def retainComponents {α : Type} {β : Type u} {base target : LegalModel α}
    (mapping : OrderedSourceMapping base β) (same : target.quotation = base.quotation) :
    OrderedSourceMapping target β :=
  ⟨mapping.components, mapping.nonempty, mapping.exactQuotation.trans same.symm⟩

@[legal_versioned_model] def article1LeadershipHistory :=
  LegalModel.Versioned.fromEditions constitutionFamily id [
    .retained [.amended2018] 1 "2" partyLeadershipStatement.quotation
      (fun src => { partyLeadershipStatement.reading with source := src }) partyLeadershipStatement.expected
  ] (namedProjections := [(.amended2018, "article1LeadershipHistory2018")])

@[legal_model] def article1LeadershipHistory2018Components :
    OrderedSourceMapping article1LeadershipHistory2018 Article1Paragraph2ReviewComponent := retainComponents (target := article1LeadershipHistory2018) partyLeadershipComponents rfl

private def protectionContextSources : List CnLaw.LawSource.SourceText :=
  article1LeadershipHistory.rules.map (·.reading.source)

/-- 竞争读法的判断公式可跨版复用，候选身份及引用则由所绑定的版本生成。 -/
private def candidateInEdition (source : CnLaw.LawSource.SourceText)
    (model : LegalModel (Candidate C)) : LegalModel (Candidate C) :=
  let edition := source.provision.edition
  let candidate := model.expected
  ⟨{ model.reading with source := source },
    { candidate with
      id := candidate.id ++ "@" ++ edition
      provisionId := candidate.provisionId.replace model.reading.source.provision.edition edition }⟩

/-- 主句沿用时，竞争解释另核其必要语境；上下文未登记则只保留一般读法。 -/
private def prohibitionComponentsFor (source : CnLaw.LawSource.SourceText) :
    List (SourceComponent Article1Paragraph2ReviewComponent) :=
  fundamentalSystemProhibitionComponents.components.map fun c =>
    match c.value with
    | .alternatives value first second =>
      if source = first.reading.source then c else
        { c with value := .alternatives value (candidateInEdition source first) (candidateInEdition source second) }
    | .targetAlternatives value first second =>
      if protectionReadingContext.admittedIn source protectionContextSources then
        if source = first.reading.source then c else
          { c with value := .targetAlternatives value (candidateInEdition source first) (candidateInEdition source second) }
      else
        { c with
          explanation := "与款首共用同一时点所选解释下的社会主义制度集合；本版不登记依赖以后法源的限缩读法。"
          value := .typed value (.termInContext (fun (inputs : FundamentalSystemStatementInputs) =>
            inputs.socialistSystemSetAt)) }
    | .typed (.prohibitiveForce _) _ | .typed .sentenceEnd _ =>
      if protectionReadingContext.admittedIn source protectionContextSources then c
      else { c with scopeFacets := prohibitionScope false }
    | _ => c

private def prohibitionAlternativesCount (source : CnLaw.LawSource.SourceText) : Nat :=
  (prohibitionComponentsFor source).countP fun c => match c.value with
    | .alternatives .. | .targetAlternatives .. => true
    | _ => false

example : prohibitionAlternativesCount fundamentalSystemProhibition.reading.source = 3 := by decide

example (source : CnLaw.LawSource.SourceText) (c : Article1ProtectionTargetCase) :
    (candidateInEdition source generalSocialistSystemScope).expected.holds c ↔
      generalSocialistSystemScope.expected.holds c := Iff.rfl

example (first second : CnLaw.LawSource.SourceText)
    (distinct : first.provision.edition ≠ second.provision.edition) :
    (candidateInEdition first generalSocialistSystemScope).reading.source.provision.edition ≠
      (candidateInEdition second generalSocialistSystemScope).reading.source.provision.edition :=
  distinct

@[legal_versioned_model] def article1StateNatureHistory :=
  LegalModel.Versioned.fromEditions constitutionFamily id [
    .retained article1RetainedEditions 1 "1" constitutionalStateNature.quotation
      (fun src => { constitutionalStateNature.reading with source := src }) constitutionalStateNature.expected
  ] (namedProjections := [(.enacted1982, "article1StateNatureHistory1982"), (.amended1988, "article1StateNatureHistory1988"), (.amended1993, "article1StateNatureHistory1993"), (.amended1999, "article1StateNatureHistory1999"), (.amended2004, "article1StateNatureHistory2004"), (.amended2018, "article1StateNatureHistory2018")])

@[legal_model] def article1StateNatureHistory1982Components :
    OrderedSourceMapping article1StateNatureHistory1982 StateNatureComponent := retainComponents (target := article1StateNatureHistory1982) constitutionalStateNatureComponents rfl
@[legal_model] def article1StateNatureHistory1988Components :
    OrderedSourceMapping article1StateNatureHistory1988 StateNatureComponent := retainComponents (target := article1StateNatureHistory1988) constitutionalStateNatureComponents rfl
@[legal_model] def article1StateNatureHistory1993Components :
    OrderedSourceMapping article1StateNatureHistory1993 StateNatureComponent := retainComponents (target := article1StateNatureHistory1993) constitutionalStateNatureComponents rfl
@[legal_model] def article1StateNatureHistory1999Components :
    OrderedSourceMapping article1StateNatureHistory1999 StateNatureComponent := retainComponents (target := article1StateNatureHistory1999) constitutionalStateNatureComponents rfl
@[legal_model] def article1StateNatureHistory2004Components :
    OrderedSourceMapping article1StateNatureHistory2004 StateNatureComponent := retainComponents (target := article1StateNatureHistory2004) constitutionalStateNatureComponents rfl
@[legal_model] def article1StateNatureHistory2018Components :
    OrderedSourceMapping article1StateNatureHistory2018 StateNatureComponent := retainComponents (target := article1StateNatureHistory2018) constitutionalStateNatureComponents rfl

@[legal_versioned_model] def article1FundamentalSystemHistory :=
  LegalModel.Versioned.fromEditions constitutionFamily id [
    .retained article1RetainedEditions 1 "2" fundamentalSystemStatement.quotation
      (fun src => { fundamentalSystemStatement.reading with source := src }) fundamentalSystemStatement.expected
  ] (namedProjections := [(.enacted1982, "article1FundamentalSystemHistory1982"), (.amended1988, "article1FundamentalSystemHistory1988"), (.amended1993, "article1FundamentalSystemHistory1993"), (.amended1999, "article1FundamentalSystemHistory1999"), (.amended2004, "article1FundamentalSystemHistory2004"), (.amended2018, "article1FundamentalSystemHistory2018")])

@[legal_model] def article1FundamentalSystemHistory1982Components :
    OrderedSourceMapping article1FundamentalSystemHistory1982 Article1Paragraph2ReviewComponent := retainComponents (target := article1FundamentalSystemHistory1982) fundamentalSystemComponents rfl
@[legal_model] def article1FundamentalSystemHistory1988Components :
    OrderedSourceMapping article1FundamentalSystemHistory1988 Article1Paragraph2ReviewComponent := retainComponents (target := article1FundamentalSystemHistory1988) fundamentalSystemComponents rfl
@[legal_model] def article1FundamentalSystemHistory1993Components :
    OrderedSourceMapping article1FundamentalSystemHistory1993 Article1Paragraph2ReviewComponent := retainComponents (target := article1FundamentalSystemHistory1993) fundamentalSystemComponents rfl
@[legal_model] def article1FundamentalSystemHistory1999Components :
    OrderedSourceMapping article1FundamentalSystemHistory1999 Article1Paragraph2ReviewComponent := retainComponents (target := article1FundamentalSystemHistory1999) fundamentalSystemComponents rfl
@[legal_model] def article1FundamentalSystemHistory2004Components :
    OrderedSourceMapping article1FundamentalSystemHistory2004 Article1Paragraph2ReviewComponent := retainComponents (target := article1FundamentalSystemHistory2004) fundamentalSystemComponents rfl
@[legal_model] def article1FundamentalSystemHistory2018Components :
    OrderedSourceMapping article1FundamentalSystemHistory2018 Article1Paragraph2ReviewComponent := retainComponents (target := article1FundamentalSystemHistory2018) fundamentalSystemComponents rfl

@[legal_versioned_model] def article1ProhibitionHistory :=
  LegalModel.Versioned.fromEditions constitutionFamily id [
    .retained article1RetainedEditions 1 "2" fundamentalSystemProhibition.quotation
      (fun src => { fundamentalSystemProhibition.reading with source := src }) fundamentalSystemProhibition.expected
  ] (namedProjections := [(.enacted1982, "article1ProhibitionHistory1982"), (.amended1988, "article1ProhibitionHistory1988"), (.amended1993, "article1ProhibitionHistory1993"), (.amended1999, "article1ProhibitionHistory1999"), (.amended2004, "article1ProhibitionHistory2004"), (.amended2018, "article1ProhibitionHistory2018")])

@[legal_model] def article1ProhibitionHistory1982Components :
    OrderedSourceMapping article1ProhibitionHistory1982 Article1Paragraph2ReviewComponent := ⟨prohibitionComponentsFor article1ProhibitionHistory1982.reading.source, by decide, by decide⟩
@[legal_model] def article1ProhibitionHistory1988Components :
    OrderedSourceMapping article1ProhibitionHistory1988 Article1Paragraph2ReviewComponent := ⟨prohibitionComponentsFor article1ProhibitionHistory1988.reading.source, by decide, by decide⟩
@[legal_model] def article1ProhibitionHistory1993Components :
    OrderedSourceMapping article1ProhibitionHistory1993 Article1Paragraph2ReviewComponent := ⟨prohibitionComponentsFor article1ProhibitionHistory1993.reading.source, by decide, by decide⟩
@[legal_model] def article1ProhibitionHistory1999Components :
    OrderedSourceMapping article1ProhibitionHistory1999 Article1Paragraph2ReviewComponent := ⟨prohibitionComponentsFor article1ProhibitionHistory1999.reading.source, by decide, by decide⟩
@[legal_model] def article1ProhibitionHistory2004Components :
    OrderedSourceMapping article1ProhibitionHistory2004 Article1Paragraph2ReviewComponent := ⟨prohibitionComponentsFor article1ProhibitionHistory2004.reading.source, by decide, by decide⟩
@[legal_model] def article1ProhibitionHistory2018Components :
    OrderedSourceMapping article1ProhibitionHistory2018 Article1Paragraph2ReviewComponent := ⟨prohibitionComponentsFor article1ProhibitionHistory2018.reading.source, by decide, by decide⟩

example : (article1ProhibitionHistory.rules.map fun rule =>
    prohibitionAlternativesCount rule.reading.source) = [2, 2, 2, 2, 2, 3] := by decide

@[legal_model] def socialistFundamentalSystem : LegalModel (List StatePrinciple) :=
  ⟨fundamentalSystemStatement.reading,
    match fundamentalSystemStatement.expected with
    | .fundamentalSystem .. => [.socialistFundamentalSystem]
    | _ => []⟩

@[legal_model] def socialistFundamentalSystemMapping : EnumerationMapping socialistFundamentalSystem :=
  { entries := [(String.join (fundamentalSystemComponents.components.dropLast.map SourceComponent.text),
    socialistFundamentalSystem.expected)] }

@[norm_projection] def socialistFundamentalSystemProjection : EnumerationProjection socialistFundamentalSystem :=
  { relation := .composition,actor := "社会主义制度",prerequisites := []
    decode := fun text => socialistFundamentalSystemMapping.decode ("社会主义制度" ++ text) }

@[legal_model] def communistPartyIdentity : LegalModel OrgId :=
  ⟨partyLeadershipStatement.reading, communistPartyId⟩

@[legal_model, legal_organization] def communistPartyNames : IdentityNames communistPartyIdentity :=
  ⟨["中国共产党"], by decide, by decide, by decide, false, []⟩

@[legal_model] def partyLeadershipPrinciple : LegalModel (List StatePrinciple) :=
  ⟨partyLeadershipStatement.reading,
    match partyLeadershipStatement.expected with
    | .essentialCharacteristic id _ => [.partyLeadershipCharacteristic id]
    | _ => []⟩

@[legal_model] def partyLeadershipPrincipleMapping : EnumerationMapping partyLeadershipPrinciple :=
  { entries := [(String.join (partyLeadershipComponents.components.dropLast.map SourceComponent.text),
    partyLeadershipPrinciple.expected)] }

@[legal_model, legal_organization_use] def partyLeadershipPrincipleRefs :
    OrganizationReferences partyLeadershipPrincipleMapping :=
  ⟨fun principle => match principle with
    | .partyLeadershipCharacteristic id => some (.organization id)
    | _ => none⟩

@[norm_projection] def partyLeadershipPrincipleProjection : EnumerationProjection partyLeadershipPrinciple :=
  { relation := .composition,actor := "中国共产党领导",prerequisites := []
    decode := fun text => partyLeadershipPrincipleMapping.decode ("中国共产党领导" ++ text) }

/-- 第1条第二款的禁止适用于任意组织或者个人。何谓具体破坏行为
须有适用解释和事实，缺证时不认定发生违法。 -/
@[legal_auxiliary "迁移期兼容：仅匹配旧结构，不核对时点或解释，不得作法律判断"] def fundamentalSystemProhibitedConduct (disruptsSystem : FactStatus) := disruptsSystem

/-- 迁移期间的旧接口；只传递调用方判断，不判定宪法禁令。 -/
@[legal_auxiliary "仅兼容旧结构匹配，不能用于法律结论"] def fundamentalSystemProhibitionBinding : LegalModel (FactStatus → FactStatus) :=
  ⟨fundamentalSystemProhibition.reading,fundamentalSystemProhibitedConduct⟩

@[legal_model] def fundamentalSystemSubjects : LegalModel (List FundamentalSystemSubject) :=
  ⟨fundamentalSystemProhibition.reading,
    match fundamentalSystemProhibition.expected with
    | .prohibition _ => [.organization, .person]
    | _ => []⟩

@[legal_model] def fundamentalSystemSubjectsMapping : EnumerationMapping fundamentalSystemSubjects :=
  { entries := [(String.join (fundamentalSystemProhibitionComponents.components.dropLast.map SourceComponent.text),
    fundamentalSystemSubjects.expected)] }

@[norm_projection] def fundamentalSystemSubjectsProjection : EnumerationProjection fundamentalSystemSubjects :=
  { relation := .prohibition,focus := .subject "禁止破坏社会主义制度",prerequisites := [],auditModelOmissions := true
    decode := fun text => fundamentalSystemSubjectsMapping.decode ("禁止" ++ text ++ "破坏社会主义制度") }

/-! ### 第1条第2款：同一制度的根本地位、领导特征与禁止破坏 -/


@[legal_auxiliary "迁移期兼容：仅匹配旧结构，不核对时点或解释，不得作法律判断"] def fundamentalSystemProhibitionApplies (subject : FundamentalSystemSubject)
    (action : Action) (target : PoliticalSystem) (conduct : FactStatus) : FactStatus :=
  match fundamentalSystemProhibition.expected with
  | .prohibition rule =>
    if ([.organization, .person] : List FundamentalSystemSubject).contains subject &&
        action == rule.action && target == rule.systemKind.category then conduct else .negated
  | _ => .negated

@[legal_auxiliary "迁移期兼容：仅匹配旧结构，不核对时点或解释，不得作法律判断"] def scopedSystemProhibitionApplies (instance_ : ProhibitedSystemAct)
    (conduct : FactStatus) : FactStatus :=
  if instance_.state == prcSystemProhibitionRule.normState &&
      instance_.action == prcSystemProhibitionRule.action &&
      instance_.target == prcSystemProhibitionRule.systemKind then conduct else .negated

@[legal_auxiliary "迁移期兼容：仅匹配旧结构，不核对时点或解释，不得作法律判断"] def scopedSystemProhibitionApplicability : LegalModel (ProhibitedSystemAct → FactStatus → FactStatus) :=
  ⟨fundamentalSystemProhibition.reading, scopedSystemProhibitionApplies⟩

example (actor : SystemProhibitionActor) (fact : FactStatus) :
    scopedSystemProhibitionApplies (prcSystemProhibitionRule.forActor actor) fact = fact := rfl

example (actor : SystemProhibitionActor) :
    scopedSystemProhibitionApplies
      ({ prcSystemProhibitionRule.forActor actor with state := ⟨"example.other-state"⟩ }) .established =
      .negated := rfl

@[legal_auxiliary "迁移期兼容：仅匹配旧结构，不核对时点或解释，不得作法律判断"] def fundamentalSystemApplicability :
    LegalModel (FundamentalSystemSubject → Action → PoliticalSystem → FactStatus → FactStatus) :=
  ⟨fundamentalSystemProhibition.reading, fundamentalSystemProhibitionApplies⟩

example : fundamentalSystemProhibitionApplies .organization .undermine .socialistSystem .established =
    .established := by decide
example : fundamentalSystemProhibitionApplies .person .undermine .socialistSystem .established =
    .established := by decide
example : socialistFundamentalSystemProjection.decode "是中华人民共和国的制度" = none := by decide
example : partyLeadershipPrincipleProjection.decode "是中国特色社会主义的特征" = none := by decide
example : fundamentalSystemSubjectsProjection.decode "任何组织" = none := by decide

example : fundamentalSystemProhibitionApplies .organization .undermine .socialistSystem .undetermined =
    .undetermined := by decide
example : fundamentalSystemProhibitionApplies .person .undermine .socialistSystem .undetermined =
    .undetermined := by decide
example : fundamentalSystemProhibitionApplies .person .lead .socialistSystem .undetermined =
    .negated := by decide
example : fundamentalSystemProhibitionApplies .person .undermine .peoplesDemocraticDictatorship .undetermined =
    .negated := by decide

@[legal_model] def popularSovereigntyPrinciple : LegalModel (List StatePrinciple) :=
  ⟨{ source := constitutionFamily.source .amended2018 2 "1" "中华人民共和国的一切权力属于人民。"
     methods := [.literal],conclusion := "中华人民共和国的一切权力属于人民。"
     scopeNote := "权力来源原则，并未列举直接行权方式。" },[.allPowerToPeople]⟩

@[legal_model] def popularSovereigntyMapping : EnumerationMapping popularSovereigntyPrinciple :=
  { entries := [("中华人民共和国的一切权力属于人民",[.allPowerToPeople])] }

@[norm_projection] def popularSovereigntyProjection : EnumerationProjection popularSovereigntyPrinciple :=
  { relation := .purpose,actor := "中华人民共和国",prerequisites := []
    decode := fun text => popularSovereigntyMapping.decode ("中华人民共和国的" ++ text) }

@[norm_projection] def statePowerOrganRefsProjection : EnumerationProjection statePowerOrganRefsBinding :=
  { relation := .authority,focus := .subject "行使国家权力",prerequisites := [],auditModelOmissions := true
    decode := decodeCoveredClauses "和" statePowerOrganRefsMapping.decode }

/-- 第2条第二款在同一权力来源下分别明确全国人大和地方各级人大。 -/
@[legal_model] def statePowerExercise : LegalModel (List (OrgRef × Action)) :=
  ⟨statePowerOrganRefsBinding.reading,statePowerOrganRefs.map (fun ref => (ref,.exerciseAuthority))⟩

@[legal_model] def statePowerExerciseMapping : EnumerationMapping statePowerExercise :=
  { entries := [("人民行使国家权力的机关是全国人民代表大会和地方各级人民代表大会",
      [(.organization npcOrgId,.exerciseAuthority),(.organizationType localCongressType,.exerciseAuthority)])]
    termsPresent := by simp }

@[legal_model, legal_organization_use] def statePowerExerciseRefs : OrganizationReferences statePowerExerciseMapping :=
  ⟨fun (ref,_) => some ref⟩

@[norm_projection] def statePowerExerciseProjection : EnumerationProjection statePowerExercise :=
  { relation := .authority,focus := .subject "行使国家权力",prerequisites := [],auditModelOmissions := true
    decode := fun text => do
      let actors ← statePowerOrganRefsProjection.decode text
      return actors.map (fun ref => (ref,.exerciseAuthority)) }

@[legal_model, legal_non_action] inductive PublicManagementMatter where
  | stateAffairs | economyCulture | socialAffairs
  deriving DecidableEq

/-- 第2条第三款的管理须依法律规定，通过各种法定途径和形式。
不能从权力属于人民的原则直接推定某个事实上的管理行为已获授权。 -/
@[legal_model] def publicManagementPermitted (_ : PublicManagementMatter) (legalBasis : FactStatus) := legalBasis

@[legal_model] def publicManagementPermittedBinding : LegalModel (PublicManagementMatter → FactStatus → FactStatus) :=
  ⟨{ source := constitutionFamily.source .amended2018 2 "3" "人民依照法律规定，通过各种途径和形式，管理国家事务，管理经济和文化事业，管理社会事务。"
     methods := [.literal],conclusion := "人民通过依法规定的各种途径和形式管理国家、经济文化和社会事务。"
     scopeNote := "本款不闭合具体途径；实际适用法律和程序另核。"
     externalFacts := ["具体法律依据、行为和适用程序。"] },publicManagementPermitted⟩

@[legal_model] def publicManagementMatters : LegalModel (List (Action × PublicManagementMatter)) :=
  ⟨publicManagementPermittedBinding.reading,[(.manage,.stateAffairs),(.manage,.economyCulture),(.manage,.socialAffairs)]⟩

@[legal_model] def publicManagementMattersMapping : EnumerationMapping publicManagementMatters :=
  { entries := [("人民依照法律规定，通过各种途径和形式，管理国家事务，管理经济和文化事业，管理社会事务",
    [(.manage,.stateAffairs),(.manage,.economyCulture),(.manage,.socialAffairs)])]
    termsPresent := by simp }

@[norm_projection] def publicManagementMattersProjection : EnumerationProjection publicManagementMatters :=
  { relation := .right,actor := "人民",prerequisites := ["依照法律规定"],auditModelOmissions := true
    decode := fun text => publicManagementMattersMapping.decode ("人民" ++ text) }

@[legal_model] def democraticCentralismPrinciple : LegalModel (List StatePrinciple) :=
  ⟨{ source := constitutionFamily.source .amended2018 3 "1" "中华人民共和国的国家机构实行民主集中制的原则。"
     methods := [.literal],conclusion := "国家机构实行民主集中制原则。"
     scopeNote := "原则本身不推出具体表决或机构授权程序。" },[.democraticCentralism]⟩

@[legal_model] def democraticCentralismMapping : EnumerationMapping democraticCentralismPrinciple :=
  { entries := [("中华人民共和国的国家机构实行民主集中制的原则",[.democraticCentralism])] }

@[norm_projection] def democraticCentralismProjection : EnumerationProjection democraticCentralismPrinciple :=
  { relation := .purpose,actor := "中华人民共和国的国家机构",prerequisites := []
    decode := fun text => democraticCentralismMapping.decode ("中华人民共和国的国家机构" ++ text) }

@[legal_model, legal_non_action] inductive RepresentativeOrganRelation where
  | democraticallyElected | accountableToPeople | supervisedByPeople
  | formedByCongress | accountableToCongress | supervisedByCongress
  deriving DecidableEq

@[legal_model] def representativeOrganRelations : LegalModel (List RepresentativeOrganRelation) :=
  ⟨{ source := constitutionFamily.source .amended2018 3 "2" "全国人民代表大会和地方各级人民代表大会都由民主选举产生，对人民负责，受人民监督。"
     methods := [.literal],conclusion := "各级人大由民主选举产生，并对人民负责、受人民监督。"
     scopeNote := "产生、负责和监督是三种关系；具体选举程序及监督方式另依法核验。" },
    [.democraticallyElected,.accountableToPeople,.supervisedByPeople]⟩

@[legal_model] def representativeOrganRelationsMapping : EnumerationMapping representativeOrganRelations :=
  { entries := [("全国人民代表大会和地方各级人民代表大会都由民主选举产生，对人民负责，受人民监督",
    [.democraticallyElected,.accountableToPeople,.supervisedByPeople])] }

@[norm_projection] def representativeOrganRelationsProjection : EnumerationProjection representativeOrganRelations :=
  { relation := .procedure,actor := "全国人民代表大会和地方各级人民代表大会",prerequisites := [],auditModelOmissions := true
    decode := fun text => representativeOrganRelationsMapping.decode ("全国人民代表大会和地方各级人民代表大会都" ++ text) }

@[legal_model] def representativeOrganActors : LegalModel (List OrgRef) :=
  ⟨representativeOrganRelations.reading,statePowerOrganRefs⟩

@[legal_model] def representativeOrganActorsMapping : EnumerationMapping representativeOrganActors :=
  { entries := [("全国人民代表大会",[.organization npcOrgId]),("地方各级人民代表大会",[.organizationType localCongressType])] }

@[norm_projection] def representativeOrganActorsProjection : EnumerationProjection representativeOrganActors :=
  { relation := .procedure,focus := .subject "由民主选举产生，对人民负责，受人民监督",prerequisites := []
    decode := decodeCoveredClauses "和" representativeOrganActorsMapping.decode }

@[norm_projection] def congressAccountableClassesProjection : EnumerationProjection congressAccountableClassesBinding :=
  { relation := .procedure,focus := .subject "都由人民代表大会产生，对它负责，受它监督"
    prerequisites := [],decode := decodeCoveredClauses "、" congressAccountableClassesMapping.decode,auditModelOmissions := true }

@[legal_model] def congressAccountabilityRelations : LegalModel (List RepresentativeOrganRelation) :=
  ⟨congressAccountableClassesBinding.reading,[.formedByCongress,.accountableToCongress,.supervisedByCongress]⟩

@[legal_model] def congressAccountabilityRelationsMapping : EnumerationMapping congressAccountabilityRelations :=
  { entries := [("都由人民代表大会产生，对它负责，受它监督",[.formedByCongress,.accountableToCongress,.supervisedByCongress])] }

@[norm_projection] def congressAccountabilityRelationsProjection : EnumerationProjection congressAccountabilityRelations :=
  { relation := .procedure,actor := "国家行政机关、监察机关、审判机关、检察机关",prerequisites := []
    decode := congressAccountabilityRelationsMapping.decode,auditModelOmissions := true }

/-- 统一领导和地方的主动性、积极性同时构成职权划分原则，
本款没有给出某个机关的具体权限清单。 -/
@[legal_model] def centralLocalDivisionPrinciples : LegalModel (List StatePrinciple) :=
  ⟨{ source := constitutionFamily.source .amended2018 3 "4" "中央和地方的国家机构职权的划分，遵循在中央的统一领导下，充分发挥地方的主动性、积极性的原则。"
     methods := [.literal],conclusion := "在中央统一领导下发挥地方主动性、积极性。"
     scopeNote := "划分原则不自动推出特定机关的权限；各项权限另依法源。" },
    [.centralUnifiedLeadership,.localInitiative,.localEnthusiasm]⟩

@[legal_model] def centralLocalDivisionPrinciplesMapping : EnumerationMapping centralLocalDivisionPrinciples :=
  { entries := [("中央和地方的国家机构职权的划分，遵循在中央的统一领导下，充分发挥地方的主动性、积极性的原则",
    [.centralUnifiedLeadership,.localInitiative,.localEnthusiasm])]
    termsPresent := by simp }

@[norm_projection] def centralLocalDivisionPrinciplesProjection : EnumerationProjection centralLocalDivisionPrinciples :=
  { relation := .purpose,actor := "中央和地方的国家机构",prerequisites := []
    decode := fun text => do
      let clause ← text.dropPrefix? "职权的划分"
      centralLocalDivisionPrinciplesMapping.decode ("中央和地方的国家机构职权的划分，" ++ clause.toString) }

/-! ## 第29条：武装力量归属、宪法任务与国家建设职责
下列只表示宪法的抽象组织性质和任务类别，不推断任何现实行动、
部署、命令、执法权或具体机关的合法授权。 -/
@[legal_model, legal_non_action] inductive ArmedForcesPurpose where
  | belongsToPeople | consolidateDefense | resistAggression | protectCountry
  | protectPeacefulLabor | nationalConstruction | servePeople
  deriving DecidableEq

@[legal_model] def armedForcesPurposes : LegalModel (List ArmedForcesPurpose) :=
  ⟨{ source := armedForcesIdentity.reading.source
     methods := [.literal],conclusion := "武装力量归属人民并承担六项明示宪法任务。"
     scopeNote := "只表示条文明示任务类别，不把任务当作现实军事行动或具体权限。" },
    [.belongsToPeople,.consolidateDefense,.resistAggression,.protectCountry,.protectPeacefulLabor,.nationalConstruction,.servePeople]⟩

@[legal_model] def armedForcesPurposesMapping : EnumerationMapping armedForcesPurposes :=
  { entries := [("中华人民共和国的武装力量属于人民",[.belongsToPeople]),
      ("它的任务是巩固国防",[.consolidateDefense]),("抵抗侵略",[.resistAggression]),
      ("保卫祖国",[.protectCountry]),("保卫人民的和平劳动",[.protectPeacefulLabor]),
      ("参加国家建设事业",[.nationalConstruction]),("努力为人民服务",[.servePeople])] }

@[norm_projection] def armedForcesPurposesProjection : EnumerationProjection armedForcesPurposes :=
  { relation := .purpose,actor := "中华人民共和国的武装力量",prerequisites := [],auditModelOmissions := true
    decode := fun text => do
      let [ownership,tasks] := text.splitOn "。" | none
      let owner ← armedForcesPurposesMapping.decode ("中华人民共和国的武装力量" ++ ownership)
      let list ← decodeCoveredClauses "，" armedForcesPurposesMapping.decode tasks
      return owner ++ list }

@[legal_model, legal_non_action] inductive DefenseConstructionGoal where
  | revolutionary | modern | regular | strengthenedDefense
  deriving DecidableEq

@[legal_model] def defenseConstructionGoals : LegalModel (List DefenseConstructionGoal) :=
  ⟨{ source := constitutionFamily.source .amended2018 29 "2" "国家加强武装力量的革命化、现代化、正规化的建设，增强国防力量。"
     methods := [.literal],conclusion := "国家加强武装力量三方面建设，增强国防力量。"
     scopeNote := "宪法建设职责的抽象范围，不预设具体手段或现实现状。" },
    [.revolutionary,.modern,.regular,.strengthenedDefense]⟩

@[legal_model] def defenseConstructionGoalsMapping : EnumerationMapping defenseConstructionGoals :=
  { entries := [("国家加强武装力量的革命化、现代化、正规化的建设，增强国防力量",
    [.revolutionary,.modern,.regular,.strengthenedDefense])] }

@[norm_projection] def defenseConstructionGoalsProjection : EnumerationProjection defenseConstructionGoals :=
  { relation := .duty,actor := "国家",prerequisites := [],auditModelOmissions := true
    decode := fun text => defenseConstructionGoalsMapping.decode ("国家" ++ text) }

example : publicManagementPermitted .stateAffairs .undetermined = .undetermined := rfl
example : fundamentalSystemProhibitedConduct .undetermined = .undetermined := rfl

-- 保留到宪法迁移完成；不再为新调用方注册这些不带时点的判断。
attribute [deprecated "Use Article1ProhibitionInputs.appliesTo with the date and selected interpretation." (since := "2026-12-16")]
  fundamentalSystemProhibitedConduct fundamentalSystemProhibitionBinding
  fundamentalSystemProhibitionApplies scopedSystemProhibitionApplies
  scopedSystemProhibitionApplicability fundamentalSystemApplicability

end CnLaw.Semantics.Constitution.StateInstitutions
