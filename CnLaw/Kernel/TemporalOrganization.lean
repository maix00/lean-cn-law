import CnLaw.Kernel.Organization
import CnLaw.Kernel.LegalModel

namespace CnLaw.Organization
open CnLaw.LegalModel

/-- 组织的稳定身份；各法源通过时间化记录描述它，不另建身份。 -/
structure TemporalOrganization where
  id : OrgId
  deriving DecidableEq

/-- 取得特定法源及属性类型下的查询视图；时间粒度由该记录决定。 -/
def TemporalOrganization.withEvidence (organization : TemporalOrganization)
    (readings : List (CnLaw.Interpretation.Reading Source))
    (attributes : List (TemporalProperty Instant OrgId Key Value Source)) :
    TemporalObject Instant OrgId Key Value Source :=
  ⟨organization.id, readings, attributes⟩

end CnLaw.Organization
