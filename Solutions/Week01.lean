-- 第一个参数是余额，第二个是提款金额。
-- 零金额允许。none 表示请求被拒绝，不描述外部状态。
def withdraw (b a : Nat) : Option Nat :=
  if a ≤ b then some (b - a) else none

example : withdraw 10 3 = some 7 := by rfl
example : withdraw 2 2 = some 0 := by rfl
example : withdraw 2 5 = none := by rfl
example : withdraw 0 0 = some 0 := by rfl
example : withdraw 8 0 = some 8 := by rfl

theorem overdraftFails (b a : Nat) (h : b < a) :
    withdraw b a = none := by
  have hn : ¬ a ≤ b := Nat.not_le_of_gt h
  simp [withdraw, hn]

theorem successConserves (b a r : Nat)
    (h : withdraw b a = some r) :
    r + a = b := by
  by_cases ha : a ≤ b
  · have heq : b - a = r := by
      simpa [withdraw, ha] using h
    rw [← heq]
    exact Nat.sub_add_cancel ha
  · simp [withdraw, ha] at h

theorem enoughSucceeds (b a : Nat) (ha : a ≤ b) :
    withdraw b a = some (b - a) := by
  simp [withdraw, ha]

-- 三组输入没有覆盖所有自然数，例如程序可能只在提款额为 99 时出错。
-- 永远拒绝可满足前两条性质，enoughSucceeds 排除了它。
-- 0, 0 能发现误拒绝空账户上零元请求的实现。
