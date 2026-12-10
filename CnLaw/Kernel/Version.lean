import CnLaw.Kernel.Basic
import Std.Time

/-!
# 法律版本与沿革

语料 ID 唯一标识一份法律文本版本。事件只保存版本和条文位置之间的关系，
不复制条文对象，也不维护独立的快照或索引。法条原文仍由语料库管理。
-/

namespace CnLaw
open Std.Time

/-- 跨版本沿革的条文地址；版本标识沿用语料 ID。 -/
structure Loc.Address where
  version : String
  article : Nat
  path : String := ""
  deriving DecidableEq, Repr

/-- 既有条款定位可投影为沿革地址；其法条 ID 已明确具体语料版本。 -/
def Loc.address (l : Loc) : Option Loc.Address :=
  if l.valid then some ⟨l.sec.lawId, l.sec.articleNo, l.path⟩ else none

/-- 语料清单中的版本元数据。 -/
structure Version where
  id : String
  versionDate : PlainDate
  effective : PlainDate
  deriving Repr

inductive EditKind where
  | add | remove | amend | renumber | split | merge | transfer
  deriving DecidableEq, Repr

structure ArticleEdit where
  kind : EditKind
  before : List Loc.Address
  after : List Loc.Address
  basisItem : Option Nat := none
  deriving Repr

inductive EventKind where
  | commence | amend | repeal | expire
  deriving DecidableEq, Repr

/-- 一次立法事件可以关联多份旧、新法律文本。 -/
structure LawEvent where
  kind : EventKind
  effective : PlainDate
  before : List String := []
  after : List String := []
  decision : Option String := none
  edits : List ArticleEdit := []
  deriving Repr

def day (d : PlainDate) : Int := d.toEpochDay.val

/-- 指定文本版本在某日的效力，早于版本登记日期或存在冲突时返回未知。 -/
def Version.statusAt (v : Version) (events : List LawEvent) (d : PlainDate) : Status :=
  if day d < day v.versionDate then .unknown
  else if day d < day v.effective then .notCommenced
  else
    match events.filter (fun e => e.before.contains v.id && decide (day e.effective ≤ day d)) with
    | [] => .inForce
    | [e] => match e.kind with
      | .amend => .amended
      | .repeal => .repealed
      | .expire => .expired
      | .commence => .unknown
    | _ => .unknown

/-- 尚未到施行日的版本不可能被选为有效。 -/
theorem Version.beforeEffective_notInForce (v : Version) (events : List LawEvent)
    (d : PlainDate) (h : day d < day v.effective) : v.statusAt events d ≠ .inForce := by
  unfold Version.statusAt
  split
  · decide
  · simp [h]

/-- 按已知版本 ID 查询指定日期有效的文本；跨法合并可以返回多份文本。 -/
def versionsAt (versions : List Version) (events : List LawEvent)
    (ids : List String) (d : PlainDate) : List Version :=
  versions.filter fun v => ids.contains v.id && v.statusAt events d == .inForce

/-- 指定条文位置的直接后继；多对多关系无需展开为独立事件。 -/
def successors (events : List LawEvent) (p : Loc.Address) : List Loc.Address :=
  events.flatMap fun e => e.edits.flatMap fun edit =>
    if edit.before.contains p then edit.after else []

/-- 指定条文位置的直接前身。 -/
def predecessors (events : List LawEvent) (p : Loc.Address) : List Loc.Address :=
  events.flatMap fun e => e.edits.flatMap fun edit =>
    if edit.after.contains p then edit.before else []

end CnLaw
