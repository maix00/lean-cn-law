/-!
# 法律对象、人员与性质

只提供通用类型；具体身份、成员资格、对象分类和法律性质须由调用模块解释并绑定法源。
-/

namespace CnLaw.OfficeHolding

/-- 人员的稳定身份标识。不是组织标识，也不预设自然人身份材料。保留既有公开名称。 -/
structure PersonId where
  key : String
  deriving DecidableEq, Repr

end CnLaw.OfficeHolding

namespace CnLaw.Objects

universe u v w

/-- 与既有任职接口共用同一个人员身份类型。 -/
abbrev PersonId := CnLaw.OfficeHolding.PersonId

/-- 由成员命题刻画的人的集合。不要求有限性或可判定性，不把集合当作组织。 -/
abbrev PersonCollection (Person : Type u) := Person → Prop

/-- 指定某个对象的分类和性质。分类不同于身份，性质的含义由调用方决定。 -/
structure ObjectProfile (Identity : Type u) (Classification : Type v) (Property : Type w) where
  subject : Identity
  classification : Classification
  properties : List Property

/-- 对象的类别和性质归属关系；类别与性质的判准由调用方提供。 -/
def ObjectProfile.holds (profile : ObjectProfile Identity Classification Property)
    (hasClass : Identity → Classification → Prop)
    (hasProperty : Identity → Property → Prop) : Prop :=
  hasClass profile.subject profile.classification ∧
    ∀ property ∈ profile.properties, hasProperty profile.subject property

/-- 将一个有类型的性质指向它所修饰的对象，不自动推出事实或法律效果。 -/
structure PropertyAttribution (Identity : Type u) (Property : Type v) where
  subject : Identity
  property : Property
  deriving DecidableEq

/-- 同一对象的两项并列性质，保留原文顺序，不强加逻辑运算或优先顺位。 -/
structure PropertyCoordination (Identity : Type u) (Property : Type v) where
  subject : Identity
  previous : Property
  next : Property
  deriving DecidableEq

end CnLaw.Objects
