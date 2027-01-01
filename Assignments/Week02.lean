-- Week02.lean
theorem L1 (P Q : Prop) (h : (P → Q) ∧ P) : Q ∧ P := by
  sorry

theorem L2 (P Q R : Prop) (hp : P → R) (hq : Q → R) :
    P ∨ Q → R := by
  sorry

theorem R1 (b a r : Nat) (posted : r = b + a) : r - a = b := by
  sorry

theorem R2 (b a c r s : Nat) (first : r = b + a)
    (second : s = r + c) : s = b + (a + c) := by
  sorry

def tick (b : Nat) : Nat → Nat
  | 0 => b
  | Nat.succ n => Nat.succ (tick b n)

theorem I1 (b n : Nat) : tick (b + 1) n = tick b n + 1 := by
  sorry

theorem I2 (b m n : Nat) : tick b (m + n) = tick (tick b m) n := by
  sorry

structure Counter where
  value : Nat
  cap : Nat
  valid : value ≤ cap

def step (x : Counter) : Option Counter := by
  sorry

theorem stepSpec (x y : Counter) (ok : step x = some y) :
    y.value = x.value + 1 ∧ y.cap = x.cap := by
  sorry

theorem stepBound (x y : Counter) (ok : step x = some y) :
    y.value ≤ x.cap := by
  sorry

-- TODO: 用 example 检查 9/10 增至 10/10，以及 10/10 被拒绝。
-- TODO: 说明谁负责检查外部输入、谁构造证据、谁能复用它。
