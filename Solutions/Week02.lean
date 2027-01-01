theorem L1 (P Q : Prop) (h : (P → Q) ∧ P) : Q ∧ P := by
  constructor
  · exact h.1 h.2
  · exact h.2

theorem L2 (P Q R : Prop) (hp : P → R) (hq : Q → R) :
    P ∨ Q → R := by
  intro h
  cases h with
  | inl p => exact hp p
  | inr q => exact hq q

theorem R1 (b a r : Nat) (posted : r = b + a) : r - a = b := by
  rw [posted, Nat.add_sub_cancel]

theorem R2 (b a c r s : Nat) (first : r = b + a)
    (second : s = r + c) : s = b + (a + c) := by
  calc
    s = r + c := second
    _ = (b + a) + c := by rw [first]
    _ = b + (a + c) := Nat.add_assoc b a c

def tick (b : Nat) : Nat → Nat
  | 0 => b
  | Nat.succ n => Nat.succ (tick b n)

theorem I1 (b n : Nat) : tick (b + 1) n = tick b n + 1 := by
  induction n with
  | zero => rfl
  | succ k ih =>
    change Nat.succ (tick (b + 1) k) = Nat.succ (tick b k + 1)
    rw [ih]

theorem I2 (b m n : Nat) : tick b (m + n) = tick (tick b m) n := by
  induction n with
  | zero => rfl
  | succ k ih =>
    change Nat.succ (tick b (m + k)) = Nat.succ (tick (tick b m) k)
    rw [ih]

structure Counter where
  value : Nat
  cap : Nat
  valid : value ≤ cap

def step (x : Counter) : Option Counter :=
  if h : x.value + 1 ≤ x.cap then
    some ⟨x.value + 1, x.cap, h⟩
  else
    none

theorem stepSpec (x y : Counter) (ok : step x = some y) :
    y.value = x.value + 1 ∧ y.cap = x.cap := by
  unfold step at ok
  split at ok
  · have eq := Option.some.inj ok
    subst y
    exact ⟨rfl, rfl⟩
  · cases ok

theorem stepBound (x y : Counter) (ok : step x = some y) :
    y.value ≤ x.cap := by
  calc
    y.value ≤ y.cap := y.valid
    _ = x.cap := (stepSpec x y ok).2

def almostFull : Counter := ⟨9, 10, by decide⟩
def full : Counter := ⟨10, 10, by decide⟩

example : step almostFull = some full := by rfl
example : step full = none := by rfl

-- 外部输入先由调用方校验并构造合法的 Counter。
-- step 检查下一步是否可行，用成功分支的 h 构造结果。
-- 下游可直接使用 y.valid，并从 stepSpec 得到新旧上限的关系。

theorem stepWhenRoom (x : Counter) (room : x.value < x.cap) :
    ∃ y, step x = some y := by
  have h : x.value + 1 ≤ x.cap := room
  exact ⟨⟨x.value + 1, x.cap, h⟩, by simp [step, h]⟩

theorem stepWhenFull (x : Counter) (atCap : x.value = x.cap) :
    step x = none := by
  have h : ¬ x.value + 1 ≤ x.cap := by
    rw [atCap]
    exact Nat.not_succ_le_self x.cap
  simp [step, h]
