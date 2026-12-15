import CnLaw.Kernel.Objects
import CnLaw.Semantics.Constitution.StateInstitutions.Organizations
import CnLaw.Semantics.Constitution.StateInstitutions.LocalOrgans.Organization
import CnLaw.Semantics.Shared.ActionVocabulary
import CnLaw.Semantics.Shared.PoliticalConcepts
import CnLaw.Semantics.Shared.LegalIdentityRelations

/-!
# 宪法序言、第1—3、29条：政治组织、国家机关的一般分类与武装力量

政治组织的身份不等于国家机关或具体国家职权。序言的原文见证按2018固定正文的
无编号序言段定位；全国结构化抽取尚未覆盖这些段，不冒充 Norm 对照通过。
第2、3条的一般组织和监督关系复用各机关定义，个案产生、负责或监督事实另查。
-/

namespace CnLaw.Semantics.Constitution.StateInstitutions
open CnLaw CnLaw.Organization CnLaw.Semantics.OrganizationAuthority
open CnLaw.Semantics.Constitution.LocalOrgans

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
open CnLaw.Objects (ObjectProfile PersonCollection PropertyAttribution PropertyCoordination)
open CnLaw.Semantics.Shared.ActionVocabulary (Action)
open CnLaw.Semantics.Shared.PoliticalConcepts

/-! ### 第1条第1款：同一国家主体的四项性质 -/

/-- 本款不决定成员资格；实例由另有依据的解释或事实提供。
工农联盟不自动等同于工人和农民集合的并集。 -/
@[legal_auxiliary "外部成员事实的输入类型，不授予成员身份"] structure StateNaturePopulation (Person : Type) where
  workerClassMembers : PersonCollection Person
  workerPeasantAllianceMembers : PersonCollection Person

@[legal_auxiliary "仅选择已提供的成员集合，不推定成员资格"] def membersOfStateNatureCollective {Person : Type}
    (population : StateNaturePopulation Person) : CollectiveConcept → PersonCollection Person
  | .workerClass => population.workerClassMembers
  | .workerPeasantAlliance => population.workerPeasantAllianceMembers

@[legal_model, legal_non_action] inductive StateNatureProperty where
  | leadership (group : CollectiveConcept) (act : Action)
  | basedOn (relation : FoundationRelation OrgId CollectiveConcept) (qualifier : BasisQualifier)
  | politicalSystem (system : PoliticalSystem)
  | ideology (ideology : Ideology)
  deriving DecidableEq

@[legal_model, legal_non_action] inductive StatePrinciple where
  | stateNatureProperty (property : StateNatureProperty)
  | socialistFundamentalSystem | partyLeadershipCharacteristic (party : OrgId)
  | allPowerToPeople | democraticCentralism
  | centralUnifiedLeadership | localInitiative | localEnthusiasm
  deriving DecidableEq

/-- 既有的 OrgId / OrgType 不变。国家类别不算成第五项性质。 -/
@[legal_model] abbrev StateNature := ObjectProfile OrgId OrgType StateNatureProperty

@[legal_model, legal_non_action] inductive StateNatureComponent where
  | organization (id : OrgId)
  | propertyPredication (subject : OrgId)
  | organizationType (tag : OrgType)
  | collective (group : CollectiveConcept) (kind : CollectiveKind) (valid : group.kind = kind)
  | action (act : Action)
  | basisFrame (relation : FoundationRelation OrgId CollectiveConcept)
  | qualifier (qualifier : BasisQualifier)
  | system (system : PoliticalSystem)
  | ideology (ideology : Ideology)
  | modifies (relation : PropertyAttribution OrgId StateNatureProperty)
  | coordinates (relation : PropertyCoordination OrgId StateNatureProperty)
  | sentenceEnd
  deriving DecidableEq

@[legal_model] def prcOrgId : OrgId := ⟨"cn-prc"⟩
@[legal_model] def workerClass : CollectiveConcept := .workerClass
@[legal_model] def workerPeasantAlliance : CollectiveConcept := .workerPeasantAlliance

@[legal_model] def workerLeadershipProperty : StateNatureProperty := .leadership workerClass .lead
@[legal_model] def workerPeasantFoundation : FoundationRelation OrgId CollectiveConcept :=
  ⟨prcOrgId, workerPeasantAlliance⟩

@[legal_model] def workerPeasantBasisProperty : StateNatureProperty :=
  .basedOn workerPeasantFoundation .foundation
@[legal_model] def peoplesDemocraticSystemProperty : StateNatureProperty :=
  .politicalSystem .peoplesDemocraticDictatorship
@[legal_model] def socialistIdeologyProperty : StateNatureProperty := .ideology .socialism

@[legal_model] def stateNatureArticle1 : StateNature :=
  ⟨prcOrgId, stateOrgType, [workerLeadershipProperty, workerPeasantBasisProperty,
    peoplesDemocraticSystemProperty, socialistIdeologyProperty]⟩

@[legal_model] def constitutionalStateNature : LegalModel (List StatePrinciple) :=
  ⟨{ source := constitutionFamily.source .amended2018 1 "1" "中华人民共和国是工人阶级领导的、以工农联盟为基础的人民民主专政的社会主义国家。"
     methods := [.literal]
     conclusion := "中华人民共和国是国家；工人阶级领导、工农联盟为基础、人民民主专政制度、社会主义性质共同标记同一国家。"
     scopeNote := "工人阶级和工农联盟是人的集合，不作机构识别；本款不直接授予任何机关具体职权。" },
    stateNatureArticle1.properties.map .stateNatureProperty⟩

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

@[legal_model] def constitutionalStateNatureComponents :
    OrderedSourceMapping constitutionalStateNature StateNatureComponent :=
  { components := [
      ⟨"中华人民共和国", "organization", "被赋予类别及四项性质的同一组织。", .organization stateNatureArticle1.subject⟩,
      ⟨"是", "relation", "将国家类别和四项性质赋予该组织。", .propertyPredication stateNatureArticle1.subject⟩,
      ⟨"工人阶级", "collective", "人的集合，由成员谓词表示，类别是阶级，不是组织。", .collective workerClass .socialClass rfl⟩,
      ⟨"领导", "action", "复用共享动作；领导者是工人阶级。", .action .lead⟩,
      ⟨"的", "modification", "把工人阶级领导标记为同一国家的性质。", .modifies ⟨stateNatureArticle1.subject, workerLeadershipProperty⟩⟩,
      ⟨"、", "coordination", "构成并列关系：连接领导性质和基础性质，两项指向同一主体。", .coordinates ⟨stateNatureArticle1.subject, workerLeadershipProperty, workerPeasantBasisProperty⟩⟩,
      ⟨"以", "relation", "引出「以……为基础」的关系，后接作为基础的对象。", .basisFrame workerPeasantFoundation⟩,
      ⟨"工农联盟", "collective", "人的集合，由独立的成员谓词表示，类别是联盟，不是组织。", .collective workerPeasantAlliance .alliance rfl⟩,
      ⟨"为", "relation", "与「以」配对，连接工农联盟和基础限定。", .basisFrame workerPeasantFoundation⟩,
      ⟨"基础", "qualifier", "限定工农联盟与国家的关系。", .qualifier .foundation⟩,
      ⟨"的", "modification", "把工农联盟为基础标记为同一国家的性质。", .modifies ⟨stateNatureArticle1.subject, workerPeasantBasisProperty⟩⟩,
      ⟨"人民民主专政", "system", "对象类别是政治制度。", .system .peoplesDemocraticDictatorship⟩,
      ⟨"的", "modification", "把人民民主专政制度标记为同一国家的性质。", .modifies ⟨stateNatureArticle1.subject, peoplesDemocraticSystemProperty⟩⟩,
      ⟨"社会主义", "ideology", "对象类别是主义；作为第四项性质直接修饰「国家」。", .ideology .socialism⟩,
      ⟨"国家", "organizationType", "组织类别标签，不是另一组织，也不是第五项性质。", .organizationType stateOrgType⟩,
      ⟨"。", "punctuation", "结束同一性质陈述。", .sentenceEnd⟩] }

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
example : workerPeasantFoundation.subject = stateNatureArticle1.subject ∧
    workerPeasantFoundation.basis = workerPeasantAlliance := by decide
example : workerPeasantFoundation ≠ ⟨stateNatureArticle1.subject, workerClass⟩ := by decide

example : workerClass.kind ≠ workerPeasantAlliance.kind := by decide
example {Person : Type} (population : StateNaturePopulation Person) (p : Person) :
    membersOfStateNatureCollective population workerClass p ↔ population.workerClassMembers p := Iff.rfl
example {Person : Type} (population : StateNaturePopulation Person) (p : Person) :
    membersOfStateNatureCollective population workerPeasantAlliance p ↔ population.workerPeasantAllianceMembers p := Iff.rfl
-- 集合的成员可以不同；一方成员事实不必传给另一方。
example : membersOfStateNatureCollective (Person := _root_.Unit) ⟨fun _ => True, fun _ => False⟩ workerClass () ∧
    ¬membersOfStateNatureCollective (Person := _root_.Unit) ⟨fun _ => True, fun _ => False⟩ workerPeasantAlliance () :=
  ⟨True.intro, id⟩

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

@[legal_model] def StateSystemAttribute.admitsValue (attributeSpec : StateSystemAttribute)
    (systems : PoliticalSystemSet) (hasProperty : PoliticalSystemId → Ideology → Prop)
    (value : PoliticalSystemId) : Prop :=
  attributeSpec.admissibleClass.members systems hasProperty value

@[legal_model, legal_non_action] inductive StateSystemValueKind where
  | family | concreteSystem
  deriving DecidableEq

/-- 集合值的每个成员必须满足原属性的类别限制；不据此断言任意集合具有根本地位。 -/
@[legal_model] def StateSystemAttribute.admitsFamily (attributeSpec : StateSystemAttribute)
    (systems : PoliticalSystemSet) (hasProperty : PoliticalSystemId → Ideology → Prop)
    (family : PoliticalSystemSet) : Prop :=
  ∀ id, family id → attributeSpec.admitsValue systems hasProperty id

/-- 属性取值按类别区分为制度族或具体制度，均携带成员条件的证明。 -/
@[legal_model] def StateSystemAttribute.Value (attributeSpec : StateSystemAttribute)
    (systems : PoliticalSystemSet) (hasProperty : PoliticalSystemId → Ideology → Prop) :
    StateSystemValueKind → Type
  | .family =>
    { family : PoliticalSystemSet // attributeSpec.admitsFamily systems hasProperty family }
  | .concreteSystem =>
    { id : PoliticalSystemId // attributeSpec.admitsValue systems hasProperty id }

@[legal_model, legal_non_action] inductive SystemDenotationReading where
  | generalSocialistFamily | chineseCharacteristicFamily | datedChineseCharacteristicMember
  deriving DecidableEq

@[legal_model] def SystemDenotationReading.valueKind : SystemDenotationReading → StateSystemValueKind
  | .generalSocialistFamily | .chineseCharacteristicFamily => .family
  | .datedChineseCharacteristicMember => .concreteSystem

/-- 系词对齐左侧读法与同类型的右侧属性值；不决定某个解释的采纳。 -/
@[legal_model] def systemAttributionMatches (reading : SystemDenotationReading)
    (slot : StateSystemValueKind) : Prop := reading.valueKind = slot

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

/-- 三句各自有明确的指向；不能把思想与制度、领导特征与授权混为一谈。 -/
@[legal_model, legal_non_action] inductive LeadershipCharacteristicReferent where
  | doctrine (ideology : Ideology)
  | institutionalFamily
  | datedInstitutionalMember
  deriving DecidableEq

@[legal_model, legal_non_action] inductive Article1Paragraph2Statement where
  | fundamentalSystem (designation : StateSystemAttribute)
  | essentialCharacteristic (leader : OrgId) (act : Action) (referents : List LeadershipCharacteristicReferent)
  | prohibition (rule : SystemProhibitionRule)
  deriving DecidableEq

@[legal_model, legal_non_action] inductive Article1Paragraph2Component where
  | classifiedSystemFamily (value : IdeologicalSystemClass)
  | setMembershipCriterion (family : IdeologicalSystemClass)
      (extension : PoliticalSystemSet → (PoliticalSystemId → Ideology → Prop) → PoliticalSystemSet)
  | organization (id : OrgId)
  | ideology (value : Ideology)
  | action (value : Action)
  | subjectClass (value : FundamentalSystemSubject)
  | predication (statement : Article1Paragraph2Statement)
  | possessive (state : OrgId) (statement : Article1Paragraph2Statement)
  | fundamentalRole (role : SystemRole)
  | systemAttribution (designation : StateSystemAttribute)
      (correspondence : SystemDenotationReading → StateSystemValueKind → Prop)
  | systemAttribute (designation : StateSystemAttribute)
      (allowedValue : PoliticalSystemSet → (PoliticalSystemId → Ideology → Prop) → PoliticalSystemId → Prop)
      (allowedFamily : PoliticalSystemSet → (PoliticalSystemId → Ideology → Prop) → PoliticalSystemSet → Prop)
  | essentialDegree (statement : Article1Paragraph2Statement)
  | characteristicRole (statement : Article1Paragraph2Statement)
  | universalScope (formula : (SystemProhibitionActor → Prop) → (ProhibitedSystemAct → Prop) → Prop)
  | disjunction (left right : FundamentalSystemSubject)
  | prohibitiveForce (statement : Article1Paragraph2Statement)
  | sentenceEnd

private def socialistFundamentalReading : CnLaw.Interpretation.Reading CnLaw.LawSource.SourceText :=
  {
    source := constitutionFamily.source .amended2018 1 "2" "社会主义制度是中华人民共和国的根本制度。"
    methods := [.literal],conclusion := "社会主义制度为国家根本制度。"
    scopeNote := "制度性质为宪法规范表述，不定义任何具体组织或制裁。" }

private def partyLeadershipReading : CnLaw.Interpretation.Reading CnLaw.LawSource.SourceText :=
  {
    source := constitutionFamily.source .amended2018 1 "2" "中国共产党领导是中国特色社会主义最本质的特征。"
    methods := [.literal],conclusion := "中国共产党领导是中国特色社会主义最本质的特征。"
    scopeNote := "使用既有具名政治组织身份；不产生本条未具体列明的国家职权。" }

private def systemProhibitionReading : CnLaw.Interpretation.Reading CnLaw.LawSource.SourceText :=
  {
    source := constitutionFamily.source .amended2018 1 "2" "禁止任何组织或者个人破坏社会主义制度。"
    methods := [.literal],conclusion := "任何组织或者个人均不得破坏社会主义制度。"
    scopeNote := "是否构成具体破坏及法律责任须另依法源认定。"
    externalFacts := ["具体行为及适用法律的破坏行为认定。"] }

@[legal_model] def prcFundamentalSystemAttribute : StateSystemAttribute :=
  ⟨prcOrgId, .fundamental, socialistSystemClass⟩

@[legal_model] def fundamentalSystemStatement : LegalModel Article1Paragraph2Statement :=
  ⟨socialistFundamentalReading, .fundamentalSystem prcFundamentalSystemAttribute⟩

@[legal_model] def partyLeadershipStatement : LegalModel Article1Paragraph2Statement :=
  ⟨partyLeadershipReading, .essentialCharacteristic communistPartyId .lead
    [.doctrine .socialismWithChineseCharacteristics, .institutionalFamily, .datedInstitutionalMember]⟩

example (systems : PoliticalSystemSet) (hasProperty : PoliticalSystemId → Ideology → Prop)
    (value : prcFundamentalSystemAttribute.Value systems hasProperty .concreteSystem) :
    systems value.val ∧ hasProperty value.val .socialism :=
  value.property

example (systems : PoliticalSystemSet) (hasProperty : PoliticalSystemId → Ideology → Prop)
    (value : prcFundamentalSystemAttribute.Value systems hasProperty .family)
    (id : PoliticalSystemId) (membership : value.val id) :
    systems id ∧ hasProperty id .socialism :=
  value.property id membership

example : systemAttributionMatches .generalSocialistFamily .family := rfl
example : systemAttributionMatches .chineseCharacteristicFamily .family := rfl
example : systemAttributionMatches .datedChineseCharacteristicMember .concreteSystem := rfl
example : ¬ systemAttributionMatches .generalSocialistFamily .concreteSystem := by
  simp [systemAttributionMatches, SystemDenotationReading.valueKind]
example : ¬ systemAttributionMatches .datedChineseCharacteristicMember .family := by
  simp [systemAttributionMatches, SystemDenotationReading.valueKind]

@[legal_model] def prcSystemProhibitionRule : SystemProhibitionRule :=
  ⟨prcFundamentalSystemAttribute.state, .undermine, prcFundamentalSystemAttribute.admissibleClass⟩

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

@[legal_model] def fundamentalSystemUniversalFormula : LegalModel ((ProhibitedSystemAct → Prop) → Prop) :=
  ⟨fundamentalSystemProhibition.reading, prcSystemProhibitionRule.forEveryActor⟩

example (prohibited : ProhibitedSystemAct → Prop) :
    fundamentalSystemUniversalFormula.expected prohibited ↔
      (∀ org : OrgId, prohibited (prcSystemProhibitionRule.forActor (.inl org))) ∧
      (∀ person : CnLaw.Objects.PersonId, prohibited (prcSystemProhibitionRule.forActor (.inr person))) := by
  constructor
  · intro applies
    exact ⟨fun org => applies (.inl org), fun person => applies (.inr person)⟩
  · intro both actor
    cases actor with
    | inl org => exact both.1 org
    | inr person => exact both.2 person

/-! #### 未经采纳的适用范围解释：两种个人范围、两种组织范围、两种制度对象 -/

open CnLaw.Semantics.Shared.LegalIdentityRelations
open CnLaw.Interpretation (Candidate)

@[legal_model, legal_non_action] structure SystemProhibitionCase where
  conduct : ProhibitedSystemAct
  nationality : Nationality
  registration : OrganizationRegistration

/-- 只固定规范来自哪一国家及行为类型；行为是否实际发生须独立认定。 -/
@[legal_model] private def isSystemProtectionCase (c : SystemProhibitionCase) : Prop :=
  c.conduct.state = prcOrgId ∧ c.conduct.action = .undermine ∧
    c.conduct.target = prcFundamentalSystemAttribute.admissibleClass

@[legal_model] private def personDomain (restricted : Bool) (c : SystemProhibitionCase) : Prop :=
  match c.conduct.actor with
  | .inl _ => False
  | .inr person => restricted = true → c.nationality person prcOrgId

@[legal_model] private def organizationDomain (restricted : Bool) (c : SystemProhibitionCase) : Prop :=
  match c.conduct.actor with
  | .inl org => restricted = true → c.registration org prcOrgId
  | .inr _ => False

@[legal_model] def allPersonsScope : LegalModel (Candidate SystemProhibitionCase) :=
  ⟨{ fundamentalSystemProhibition.reading with
      conclusion := "所有个人"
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

@[legal_model] def chineseNationalsScope : LegalModel (Candidate SystemProhibitionCase) :=
  ⟨{ fundamentalSystemProhibition.reading with
      conclusion := "具有中国国籍的个人"
      scopeNote := "需证明个人具有中国国籍；原文未明载限制，本候选不视为已采纳。"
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

@[legal_model] def allOrganizationsScope : LegalModel (Candidate SystemProhibitionCase) :=
  ⟨{ fundamentalSystemProhibition.reading with
      conclusion := "所有组织"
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

@[legal_model] def chinaRegisteredOrganizationsScope : LegalModel (Candidate SystemProhibitionCase) :=
  ⟨{ fundamentalSystemProhibition.reading with
      conclusion := "在中国注册的组织"
      scopeNote := "需证明在中国注册；注册与组织身份、国籍和管辖权不等同。"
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

@[legal_model, legal_non_action] structure GeneralSocialistSystemCase where
  target : PoliticalSystemId
  politicalSystems : PoliticalSystemSet
  hasIdeologicalProperty : PoliticalSystemId → Ideology → Prop

@[legal_model] def GeneralSocialistSystemCase.socialistSystems (facts : GeneralSocialistSystemCase) :
    PoliticalSystemSet :=
  socialistSystemClass.members facts.politicalSystems facts.hasIdeologicalProperty

/-- 中国特色是额外的制度属性，不能由地理位置或国家身份代替。 -/
@[legal_model, legal_non_action] structure ChineseCharacteristicSystemCase extends GeneralSocialistSystemCase where
  hasChineseCharacteristics : PoliticalSystemId → Prop

@[legal_model] def ChineseCharacteristicSystemCase.chineseCharacteristicSystems
    (facts : ChineseCharacteristicSystemCase) : PoliticalSystemSet :=
  facts.socialistSystems.restrict facts.hasChineseCharacteristics

@[legal_model, legal_non_action] structure DatedChineseCharacteristicSystemCase extends ChineseCharacteristicSystemCase where
  /-- 待对照的事实日期，不是宪法版本的发布日期或生效日期。 -/
  day : CnLaw.TemporalValidity.Day
  identifiedSystem : SystemReferenceByDate

@[legal_model] def generalSocialistSystemScope : LegalModel (Candidate GeneralSocialistSystemCase) :=
  ⟨{ constitutionalArticle1Paragraph2.reading with
      conclusion := "一般的社会主义制度"
      scopeNote := "以成员谓词表示一般集合：由制度全集中具有社会主义性质的成员组成；只核对所指对象的集合归属，不从该定义推出制度地位、行为禁止或域外管辖。"
      assumptions := ["竞争候选，不是对原文解释的采纳。"]
      externalFacts := ["判断具体制度是否属于一般社会主义制度集合。"] },
    { id := "art1.2.system.general"
      provisionId := "cn_01_001:2018-03-11:1:2"
      methods := [.literal,.systematic]
      basis := {
        kind := .statutoryText
        sourceTitle := "中华人民共和国宪法第1条第2款"
        scopeNote := "此处仅据条文提出竞争读法，不作为有权解释。" }
      status := .unverified
      applies := fun c => c.socialistSystems c.target
      holds := fun c => c.socialistSystems c.target }⟩

@[legal_model] def chineseCharacteristicSystemScope : LegalModel (Candidate ChineseCharacteristicSystemCase) :=
  ⟨{ constitutionalArticle1Paragraph2.reading with
      conclusion := "中国特色社会主义制度"
      scopeNote := "这是一般社会主义制度的子集：保留原成员条件，再要求具有中国特色。集合不是某一时点的一项制度。"
      assumptions := ["竞争候选，不是对原文解释的采纳。"]
      externalFacts := ["核对该对象具有中国特色的依据；不能仅以位于中国代替。"] },
    { id := "art1.2.system.chinese-characteristics"
      provisionId := "cn_01_001:2018-03-11:1:2"
      methods := [.literal,.systematic]
      basis := {
        kind := .statutoryText
        sourceTitle := "中华人民共和国宪法第1条第2款"
        scopeNote := "此处仅据条文提出竞争读法，不作为有权解释。" }
      status := .unverified
      applies := fun c => c.chineseCharacteristicSystems c.target
      holds := fun c => c.chineseCharacteristicSystems c.target }⟩

@[legal_model] def datedChineseCharacteristicSystemScope : LegalModel (Candidate DatedChineseCharacteristicSystemCase) :=
  ⟨{ constitutionalArticle1Paragraph2.reading with
      conclusion := "特定时点的某种中国特色社会主义制度"
      scopeNote := "在中国与给定事实日期有证据指向某个具体制度，且该对象属于中国特色社会主义制度子集。不同日期可能指向不同对象；未登记指称不能推出法律结论。"
      assumptions := ["竞争候选，不是对原文解释的采纳。"]
      externalFacts := ["补充适用事实日期、该日制度身份及其成员证据。宪法版本日期不能代填。"] },
    { id := "art1.2.system.chinese-characteristics-at-date"
      provisionId := "cn_01_001:2018-03-11:1:2"
      methods := [.literal,.systematic]
      basis := {
        kind := .statutoryText
        sourceTitle := "中华人民共和国宪法第1条第2款"
        scopeNote := "此处仅据条文提出竞争读法，不作为有权解释。" }
      status := .unverified
      applies := fun c => c.identifiedSystem prcOrgId c.day = some c.target ∧ c.chineseCharacteristicSystems c.target
      holds := fun c => (c.identifiedSystem prcOrgId c.day = some c.target ∧ c.chineseCharacteristicSystems c.target) }⟩

@[legal_model] def fundamentalSystemConditionalFormula :
    LegalModel ((SystemProhibitionActor → Prop) → (ProhibitedSystemAct → Prop) → Prop) :=
  ⟨fundamentalSystemProhibition.reading, prcSystemProhibitionRule.forEveryEligibleActor⟩

example (facts : SystemProhibitionCase) (prohibited : ProhibitedSystemAct → Prop) :
    fundamentalSystemConditionalFormula.expected
      (fun actor => chineseNationalsScope.expected.applies { facts with conduct := prcSystemProhibitionRule.forActor actor })
      prohibited ↔
      ∀ person : CnLaw.Objects.PersonId, facts.nationality person prcOrgId →
        prohibited (prcSystemProhibitionRule.forActor (.inr person)) := by
  constructor
  · intro h person eligible
    exact h (.inr person) fun _ => eligible
  · intro h actor eligible
    cases actor with
    | inl org => exact False.elim eligible
    | inr person => exact h person (eligible rfl)

example (facts : SystemProhibitionCase) (prohibited : ProhibitedSystemAct → Prop) :
    fundamentalSystemConditionalFormula.expected
      (fun actor => chinaRegisteredOrganizationsScope.expected.applies { facts with conduct := prcSystemProhibitionRule.forActor actor })
      prohibited ↔
      ∀ org : OrgId, facts.registration org prcOrgId →
        prohibited (prcSystemProhibitionRule.forActor (.inl org)) := by
  constructor
  · intro h org eligible
    exact h (.inl org) fun _ => eligible
  · intro h actor eligible
    cases actor with
    | inl org => exact h org (eligible rfl)
    | inr person => exact False.elim eligible

@[legal_model, legal_non_action] structure LeadershipDoctrineCase where
  doctrine : Ideology

@[legal_model] def leadershipDoctrineScope : LegalModel (Candidate LeadershipDoctrineCase) :=
  ⟨{ partyLeadershipStatement.reading with
      conclusion := "中国特色社会主义这一主义"
      scopeNote := "党的领导在本读法下是主义的特征；不据此推出每项制度具有该特征。"
      assumptions := ["竞争候选，未预先采纳。"] },
    { id := "art1.2.leadership.doctrine"
      provisionId := "cn_01_001:2018-03-11:1:2"
      methods := [.literal]
      basis := {
        kind := .statutoryText
        sourceTitle := "中华人民共和国宪法第1条第2款"
        scopeNote := "以本款中间句为依据提出的候选，不是有权解释。" }
      status := .unverified
      applies := fun c => c.doctrine = .socialismWithChineseCharacteristics
      holds := fun c => c.doctrine = .socialismWithChineseCharacteristics }⟩

@[legal_model] def leadershipSystemFamilyScope : LegalModel (Candidate ChineseCharacteristicSystemCase) :=
  ⟨{ partyLeadershipStatement.reading with
      conclusion := "中国特色社会主义制度子集"
      scopeNote := "该读法把领导特征归于首末句已定义的制度子集；同一子集的成员条件不变，但是否能把中间句读作制度，须独立复核。"
      assumptions := ["竞争候选；不得只据主义读法推出制度读法。"]
      externalFacts := chineseCharacteristicSystemScope.reading.externalFacts },
    { chineseCharacteristicSystemScope.expected with
      id := "art1.2.leadership.institutional-family" }⟩

@[legal_model] def leadershipDatedSystemScope : LegalModel (Candidate DatedChineseCharacteristicSystemCase) :=
  ⟨{ partyLeadershipStatement.reading with
      conclusion := "特定时点的一项中国特色社会主义制度"
      scopeNote := "该读法把领导特征归于同一制度子集在事实日期所指的具体成员，不把该成员等同于整个集合。"
      assumptions := ["竞争候选；无日期指称证据时不推定对象。"]
      externalFacts := datedChineseCharacteristicSystemScope.reading.externalFacts },
    { datedChineseCharacteristicSystemScope.expected with
      id := "art1.2.leadership.institutional-member-at-date" }⟩

example : leadershipSystemFamilyScope.expected.applies = chineseCharacteristicSystemScope.expected.applies := rfl
example : leadershipDatedSystemScope.expected.applies = datedChineseCharacteristicSystemScope.expected.applies := rfl

@[legal_model, legal_non_action] inductive Article1Paragraph2ReviewComponent where
  | ordinary (value : Article1Paragraph2Component)
  | alternatives (value : Article1Paragraph2Component)
      (first second : LegalModel (Candidate SystemProhibitionCase))
  | targetAlternatives (value : Article1Paragraph2Component)
      (general : LegalModel (Candidate GeneralSocialistSystemCase))
      (subfamily : LegalModel (Candidate ChineseCharacteristicSystemCase))
      (atDate : LegalModel (Candidate DatedChineseCharacteristicSystemCase))
  | characteristicAlternatives (statement : Article1Paragraph2Statement)
      (doctrine : LegalModel (Candidate LeadershipDoctrineCase))
      (subfamily : LegalModel (Candidate ChineseCharacteristicSystemCase))
      (atDate : LegalModel (Candidate DatedChineseCharacteristicSystemCase))

example (c : SystemProhibitionCase) (person : CnLaw.Objects.PersonId)
    (h : c.conduct.actor = .inr person) :
    chineseNationalsScope.expected.applies c ↔ c.nationality person prcOrgId := by
  simp [chineseNationalsScope, personDomain, h]

example (c : SystemProhibitionCase) (org : OrgId) (h : c.conduct.actor = .inl org) :
    chinaRegisteredOrganizationsScope.expected.applies c ↔ c.registration org prcOrgId := by
  simp [chinaRegisteredOrganizationsScope, organizationDomain, h]

example (c : GeneralSocialistSystemCase) :
    generalSocialistSystemScope.expected.applies c ↔
      c.politicalSystems c.target ∧ c.hasIdeologicalProperty c.target .socialism :=
  Iff.rfl

example (c : ChineseCharacteristicSystemCase) :
    chineseCharacteristicSystemScope.expected.applies c →
      generalSocialistSystemScope.expected.applies c.toGeneralSocialistSystemCase :=
  fun membership => membership.1

example (c : DatedChineseCharacteristicSystemCase) :
    datedChineseCharacteristicSystemScope.expected.applies c →
      chineseCharacteristicSystemScope.expected.applies c.toChineseCharacteristicSystemCase :=
  fun membership => membership.2

example (c : DatedChineseCharacteristicSystemCase)
    (missing : c.identifiedSystem prcOrgId c.day = none) :
    ¬ datedChineseCharacteristicSystemScope.expected.applies c := by
  intro h
  have known : c.identifiedSystem prcOrgId c.day = some c.target := h.1
  rw [missing] at known
  contradiction

example (identify : SystemReferenceByDate) (day : CnLaw.TemporalValidity.Day)
    (a b : PoliticalSystemId) (ha : identify prcOrgId day = some a)
    (hb : identify prcOrgId day = some b) : a = b := by
  rw [ha] at hb
  exact Option.some.inj hb

/-- 测试见证：不同日期可以指向不同对象，不是任何真实历史断言。 -/
@[legal_auxiliary "合成测试：日期变化可以改变指称，不断言历史事实"]
private def exampleSystemHistory : SystemReferenceByDate :=
  fun _ day => if day = 20000101 then some ⟨"fixture.first"⟩
    else if day = 20000102 then some ⟨"fixture.second"⟩ else none

example : exampleSystemHistory prcOrgId 20000101 ≠ exampleSystemHistory prcOrgId 20000102 := by decide
example : exampleSystemHistory prcOrgId 20000103 = none := rfl

/-- 首句和末句复用同一个制度定义和同一组候选；陈述根本地位或禁止行为由各句分别绑定。 -/
@[legal_model] def socialistSystemDefinitionReadings : Article1Paragraph2ReviewComponent :=
  .targetAlternatives (.classifiedSystemFamily socialistSystemClass)
    generalSocialistSystemScope chineseCharacteristicSystemScope datedChineseCharacteristicSystemScope

@[legal_model] def fundamentalSystemComponents :
    OrderedSourceMapping fundamentalSystemStatement Article1Paragraph2ReviewComponent :=
  { components := [
    ⟨"社会主义", "setCriterion", "这是制度子集的成员条件：该对象属于制度全集，并具有社会主义性质。", .ordinary (.setMembershipCriterion socialistSystemClass socialistSystemClass.members)⟩,
    ⟨"制度", "system", "左侧表示满足社会主义性质的制度子集，是右侧根本制度属性的值；不是某个未经识别的单一制度。", socialistSystemDefinitionReadings⟩,
    ⟨"是", "relation", "赋值要求两端类型一致：一般集合或中国特色子集对应集合值；按日识别的成员对应具体制度值。不主张两集合相等，也不替读者选择解释。", .ordinary (.systemAttribution prcFundamentalSystemAttribute systemAttributionMatches)⟩,
    ⟨"中华人民共和国", "organization", "复用第1款的国家身份。", .ordinary (.organization prcOrgId)⟩,
    ⟨"的", "modification", "将根本制度的归属限定为同一国家。", .ordinary (.possessive prcOrgId fundamentalSystemStatement.expected)⟩,
    ⟨"根本", "qualifier", "限定中华人民共和国的制度属性为根本地位。", .ordinary (.fundamentalRole prcFundamentalSystemAttribute.role)⟩,
    ⟨"制度", "systemAttribute", "中华人民共和国的根本制度属性有两类可能的值：制度集合（PoliticalSystemSet），或一个具体制度（PoliticalSystemId）。所选解释必须与取值类别相符，并满足社会主义性质的成员限制。", .ordinary (.systemAttribute prcFundamentalSystemAttribute prcFundamentalSystemAttribute.admitsValue prcFundamentalSystemAttribute.admitsFamily)⟩,
    ⟨"。", "punctuation", "结束制度地位陈述。", .ordinary (.sentenceEnd)⟩] }

@[legal_model] def partyLeadershipComponents :
    OrderedSourceMapping partyLeadershipStatement Article1Paragraph2ReviewComponent :=
  { components := [
    ⟨"中国共产党", "organization", "领导动作的组织主体，复用现有组织身份。", .ordinary (.organization communistPartyId)⟩,
    ⟨"领导", "action", "标记领导动作；本句不列具体职权。", .ordinary (.action .lead)⟩,
    ⟨"是", "relation", "把该领导关系标记为后述思想体系的特征。", .ordinary (.predication partyLeadershipStatement.expected)⟩,
    ⟨"中国特色社会主义", "referent", "本句有主义、制度子集、特定时点的具体制度三种候选；后两者复用首末句已定义的对象，不预先采纳。", .characteristicAlternatives partyLeadershipStatement.expected leadershipDoctrineScope leadershipSystemFamilyScope leadershipDatedSystemScope⟩,
    ⟨"最本质", "qualifier", "对特征的定性限定，不转成数值门槛。", .ordinary (.essentialDegree partyLeadershipStatement.expected)⟩,
    ⟨"的", "modification", "把最本质这一限定接到特征上。", .ordinary (.essentialDegree partyLeadershipStatement.expected)⟩,
    ⟨"特征", "relation", "明确领导在该思想体系中的特征关系。", .ordinary (.characteristicRole partyLeadershipStatement.expected)⟩,
    ⟨"。", "punctuation", "结束特征陈述。", .ordinary (.sentenceEnd)⟩] }

@[legal_model] def fundamentalSystemProhibitionComponents :
    OrderedSourceMapping fundamentalSystemProhibition Article1Paragraph2ReviewComponent :=
  { components := [
    ⟨"禁止", "modality", "禁止的对象是后述行为，不是禁止组织或个人本身。", .ordinary (.prohibitiveForce fundamentalSystemProhibition.expected)⟩,
    ⟨"任何", "quantifier", "Lean 以 ∀ 量化满足所选条件的每个具体组织或个人；该禁止属于中华人民共和国宪法，不预先选定制度的指称范围。", .ordinary (.universalScope fundamentalSystemConditionalFormula.expected)⟩,
    ⟨"组织", "subject", "一种主体类别，不是某个具名组织。", .alternatives (.subjectClass .organization) allOrganizationsScope chinaRegisteredOrganizationsScope⟩,
    ⟨"或者", "coordination", "任一主体类别即落入范围，不要求同时属于两类。", .ordinary (.disjunction .organization .person)⟩,
    ⟨"个人", "subject", "与组织并列的主体类别。", .alternatives (.subjectClass .person) allPersonsScope chineseNationalsScope⟩,
    ⟨"破坏", "action", "禁止的动作；具体事实是否构成破坏须另核。", .ordinary (.action .undermine)⟩,
    ⟨"社会主义", "setCriterion", "同本款首句，社会主义性质把制度全集限制为一个子集；三种候选都保留此条件。", .ordinary (.setMembershipCriterion socialistSystemClass socialistSystemClass.members)⟩,
    ⟨"制度", "system", "三种候选：一般制度集合、中国特色子集、与日期绑定的子集成员。", socialistSystemDefinitionReadings⟩,
    ⟨"。", "punctuation", "结束禁止规范。", .ordinary (.sentenceEnd)⟩] }

example : (fundamentalSystemComponents.components[1]'(by decide)).value = socialistSystemDefinitionReadings := rfl
example : (fundamentalSystemProhibitionComponents.components[7]'(by decide)).value = socialistSystemDefinitionReadings := rfl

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
    | .essentialCharacteristic id _ _ => [.partyLeadershipCharacteristic id]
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
@[legal_model] def fundamentalSystemProhibitedConduct (disruptsSystem : FactStatus) := disruptsSystem

@[legal_model] def fundamentalSystemProhibitionBinding : LegalModel (FactStatus → FactStatus) :=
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


@[legal_model] def fundamentalSystemProhibitionApplies (subject : FundamentalSystemSubject)
    (action : Action) (target : PoliticalSystem) (conduct : FactStatus) : FactStatus :=
  match fundamentalSystemProhibition.expected with
  | .prohibition rule =>
    if ([.organization, .person] : List FundamentalSystemSubject).contains subject &&
        action == rule.action && target == rule.systemKind.category then conduct else .negated
  | _ => .negated

@[legal_model] def scopedSystemProhibitionApplies (instance_ : ProhibitedSystemAct)
    (conduct : FactStatus) : FactStatus :=
  if instance_.state == prcSystemProhibitionRule.normState &&
      instance_.action == prcSystemProhibitionRule.action &&
      instance_.target == prcSystemProhibitionRule.systemKind then conduct else .negated

@[legal_model] def scopedSystemProhibitionApplicability : LegalModel (ProhibitedSystemAct → FactStatus → FactStatus) :=
  ⟨fundamentalSystemProhibition.reading, scopedSystemProhibitionApplies⟩

example (actor : SystemProhibitionActor) (fact : FactStatus) :
    scopedSystemProhibitionApplies (prcSystemProhibitionRule.forActor actor) fact = fact := rfl

example (actor : SystemProhibitionActor) :
    scopedSystemProhibitionApplies
      ({ prcSystemProhibitionRule.forActor actor with state := ⟨"example.other-state"⟩ }) .established =
      .negated := rfl

@[legal_model] def fundamentalSystemApplicability :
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

end CnLaw.Semantics.Constitution.StateInstitutions
