import CnLaw.Kernel.Objects
import CnLaw.Semantics.Constitution.StateInstitutions.Organizations
import CnLaw.Semantics.Constitution.StateInstitutions.LocalOrgans.Organization
import CnLaw.Semantics.Shared.ActionVocabulary
import CnLaw.Semantics.Shared.PoliticalConcepts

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

@[legal_model, legal_non_action] inductive Article1Paragraph2Statement where
  | fundamentalSystem (system : PoliticalSystem) (state : OrgId)
  | essentialCharacteristic (leader : OrgId) (act : Action) (tradition : Ideology)
  | prohibition (subjects : List FundamentalSystemSubject) (act : Action) (target : PoliticalSystem)
  deriving DecidableEq

@[legal_model, legal_non_action] inductive Article1Paragraph2Component where
  | system (value : PoliticalSystem)
  | organization (id : OrgId)
  | ideology (value : Ideology)
  | action (value : Action)
  | subjectClass (value : FundamentalSystemSubject)
  | predication (statement : Article1Paragraph2Statement)
  | possessive (state : OrgId) (statement : Article1Paragraph2Statement)
  | fundamentalRole (statement : Article1Paragraph2Statement)
  | essentialDegree (statement : Article1Paragraph2Statement)
  | characteristicRole (statement : Article1Paragraph2Statement)
  | universalScope (subjects : List FundamentalSystemSubject)
  | disjunction (left right : FundamentalSystemSubject)
  | prohibitiveForce (statement : Article1Paragraph2Statement)
  | sentenceEnd
  deriving DecidableEq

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

@[legal_model] def fundamentalSystemStatement : LegalModel Article1Paragraph2Statement :=
  ⟨socialistFundamentalReading, .fundamentalSystem .socialistSystem prcOrgId⟩

@[legal_model] def partyLeadershipStatement : LegalModel Article1Paragraph2Statement :=
  ⟨partyLeadershipReading, .essentialCharacteristic communistPartyId .lead .socialismWithChineseCharacteristics⟩

@[legal_model] def fundamentalSystemProhibition : LegalModel Article1Paragraph2Statement :=
  ⟨systemProhibitionReading,
    .prohibition [.organization, .person] .undermine .socialistSystem⟩

@[legal_model] def fundamentalSystemComponents :
    OrderedSourceMapping fundamentalSystemStatement Article1Paragraph2Component :=
  { components := [
    ⟨"社会主义制度", "system", "本句主语是制度对象，不是第一款中的主义对象。", .system .socialistSystem⟩,
    ⟨"是", "relation", "断定制度在该国的地位，不是设立机构。", .predication fundamentalSystemStatement.expected⟩,
    ⟨"中华人民共和国", "organization", "复用第1款的国家身份。", .organization prcOrgId⟩,
    ⟨"的", "modification", "将根本制度的归属限定为同一国家。", .possessive prcOrgId fundamentalSystemStatement.expected⟩,
    ⟨"根本制度", "qualifier", "标记制度的根本地位，不增加另一制度。", .fundamentalRole fundamentalSystemStatement.expected⟩,
    ⟨"。", "punctuation", "结束制度地位陈述。", .sentenceEnd⟩] }

@[legal_model] def partyLeadershipComponents :
    OrderedSourceMapping partyLeadershipStatement Article1Paragraph2Component :=
  { components := [
    ⟨"中国共产党", "organization", "领导动作的组织主体，复用现有组织身份。", .organization communistPartyId⟩,
    ⟨"领导", "action", "标记领导动作；本句不列具体职权。", .action .lead⟩,
    ⟨"是", "relation", "把该领导关系标记为后述思想体系的特征。", .predication partyLeadershipStatement.expected⟩,
    ⟨"中国特色社会主义", "ideology", "特征所归属的对象，不等同于泛指社会主义。", .ideology .socialismWithChineseCharacteristics⟩,
    ⟨"最本质", "qualifier", "对特征的定性限定，不转成数值门槛。", .essentialDegree partyLeadershipStatement.expected⟩,
    ⟨"的", "modification", "把最本质这一限定接到特征上。", .essentialDegree partyLeadershipStatement.expected⟩,
    ⟨"特征", "relation", "明确领导在该思想体系中的特征关系。", .characteristicRole partyLeadershipStatement.expected⟩,
    ⟨"。", "punctuation", "结束特征陈述。", .sentenceEnd⟩] }

@[legal_model] def fundamentalSystemProhibitionComponents :
    OrderedSourceMapping fundamentalSystemProhibition Article1Paragraph2Component :=
  { components := [
    ⟨"禁止", "modality", "禁止的对象是后述行为，不是禁止组织或个人本身。", .prohibitiveForce fundamentalSystemProhibition.expected⟩,
    ⟨"任何", "quantifier", "覆盖组织与个人两类主体中的任一主体。", .universalScope [.organization, .person]⟩,
    ⟨"组织", "subject", "一种主体类别，不是某个具名组织。", .subjectClass .organization⟩,
    ⟨"或者", "coordination", "任一主体类别即落入范围，不要求同时属于两类。", .disjunction .organization .person⟩,
    ⟨"个人", "subject", "与组织并列的主体类别。", .subjectClass .person⟩,
    ⟨"破坏", "action", "禁止的动作；具体事实是否构成破坏须另核。", .action .undermine⟩,
    ⟨"社会主义制度", "system", "被保护的制度对象，与本款首句相同。", .system .socialistSystem⟩,
    ⟨"。", "punctuation", "结束禁止规范。", .sentenceEnd⟩] }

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
    | .prohibition subjects _ _ => subjects
    | _ => []⟩

@[legal_model] def fundamentalSystemSubjectsMapping : EnumerationMapping fundamentalSystemSubjects :=
  { entries := [(String.join (fundamentalSystemProhibitionComponents.components.dropLast.map SourceComponent.text),
    fundamentalSystemSubjects.expected)] }

@[norm_projection] def fundamentalSystemSubjectsProjection : EnumerationProjection fundamentalSystemSubjects :=
  { relation := .prohibition,focus := .subject "禁止破坏社会主义制度",prerequisites := [],auditModelOmissions := true
    decode := fun text => fundamentalSystemSubjectsMapping.decode ("禁止" ++ text ++ "破坏社会主义制度") }

/-! ### 第1条第2款：同一制度的根本地位、领导特征与禁止破坏 -/

/-- 三句各自有明确的指向；不能把思想与制度、领导特征与授权混为一谈。 -/
@[legal_model] def fundamentalSystemProhibitionApplies (subject : FundamentalSystemSubject)
    (action : Action) (target : PoliticalSystem) (conduct : FactStatus) : FactStatus :=
  match fundamentalSystemProhibition.expected with
  | .prohibition subjects prohibited protectedSystem =>
    if subjects.contains subject && action == prohibited && target == protectedSystem then conduct else .negated
  | _ => .negated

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
