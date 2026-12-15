import CnLaw.Kernel.Objects
import CnLaw.Kernel.LegalModel.Attributes

/-! 国籍、组织注册是不同的关系。不给出任何国家的归属或登记认定规则。 -/
namespace CnLaw.Semantics.Shared.LegalIdentityRelations

@[legal_auxiliary "人员与国家之间的国籍关系；不预设单一国籍"]
abbrev Nationality := CnLaw.Objects.PersonId → CnLaw.Organization.OrgId → Prop

@[legal_auxiliary "组织与登记辖域之间的关系；不推定组织身份、注册地或管辖权"]
abbrev OrganizationRegistration := CnLaw.Organization.OrgId → CnLaw.Organization.OrgId → Prop

end CnLaw.Semantics.Shared.LegalIdentityRelations
