def subtract (x y : Nat) (h : y ≤ x) : {r : Nat // r + y = x} :=
  ⟨x - y, Nat.sub_add_cancel h⟩

inductive Run (k : Nat) : Nat → Nat → Nat → Prop where
  | done (m : Nat) : Run k 0 m m
  | more {n m r : Nat} : Run k n (m + k) r → Run k (n + 1) m r

example : Run 1 2 4 6 := .more (.more (.done 6))

def potential (k n m : Nat) := m + k * n

theorem keep (k n m : Nat) :
    potential k n (m + k) = potential k (n + 1) m := by
  unfold potential
  rw [Nat.mul_succ]
  omega

theorem partialRun {k n m r : Nat} (h : Run k n m r) :
    r = potential k n m := by
  induction h with
  | done m => simp [potential]
  | more prev ih => exact ih.trans (keep _ _ _)

theorem finishes (k n m : Nat) : ∃ r, Run k n m r := by
  induction n generalizing m with
  | zero => exact ⟨m, .done m⟩
  | succ n ih =>
    obtain ⟨r, hr⟩ := ih (m + k)
    exact ⟨r, .more hr⟩

theorem resultExists (k n m : Nat) :
    ∃ r, Run k n m r ∧ r = potential k n m := by
  obtain ⟨r, hr⟩ := finishes k n m
  exact ⟨r, hr, partialRun hr⟩
