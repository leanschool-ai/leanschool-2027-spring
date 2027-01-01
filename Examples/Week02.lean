theorem issueReceipt (P Q : Prop) (rule : P → Q) : P → Q := by
  intro approved
  apply rule
  exact approved

theorem issueReceiptDirect (P Q : Prop) (rule : P → Q) : P → Q :=
  fun approved => rule approved

example (P Q : Prop) : P ∧ Q → Q ∧ P := by
  intro h
  constructor
  · exact h.2
  · exact h.1

example (P Q : Prop) : P ∨ Q → Q ∨ P := by
  intro h
  cases h with
  | inl hp => exact Or.inr hp
  | inr hq => exact Or.inl hq

example : ∀ b : Nat, ∃ r : Nat, r + 0 = b := by
  intro b
  exact ⟨b, rfl⟩

example (b a r limit : Nat)
    (recorded : r = b + a) (fits : b + a ≤ limit) : r ≤ limit := by
  rw [recorded]
  exact fits

example (b a r limit : Nat)
    (recorded : r = b + a) (fits : b + a ≤ limit) : r ≤ limit := by
  rw [← recorded] at fits
  exact fits

example (b a r : Nat) (h : some (b + a) = some r) : r = b + a := by
  have e : b + a = r := by simpa using h
  exact e.symm

def creditUnits (b : Nat) : Nat → Nat
  | 0 => b
  | Nat.succ n => Nat.succ (creditUnits b n)

#eval creditUnits 8 2

theorem creditUnits_eq (b n : Nat) : creditUnits b n = b + n := by
  induction n with
  | zero => rfl
  | succ k ih =>
    change Nat.succ (creditUnits b k) = Nat.succ (b + k)
    rw [ih]

theorem withinGlobal (b a r cap globalCap : Nat)
    (posted : r = b + a) (fits : b + a ≤ cap)
    (policy : cap ≤ globalCap) : r ≤ globalCap := by
  have localBound : r ≤ cap := by
    rw [posted]
    exact fits
  exact Nat.le_trans localBound policy

example (b a r cap globalCap : Nat)
    (posted : r = b + a) (fits : b + a ≤ cap)
    (policy : cap ≤ globalCap) : r ≤ globalCap := by
  calc
    r = b + a := posted
    _ ≤ cap := fits
    _ ≤ globalCap := policy

def pickZero (n : Nat) : {i : Nat // i ≤ n} :=
  ⟨0, Nat.zero_le n⟩

def pickMax (n : Nat) : {i : Nat // i ≤ n} :=
  ⟨n, Nat.le_refl n⟩

#eval (pickZero 10).val
#eval (pickMax 10).val
#check (pickMax 10).property

example (n : Nat) : (pickMax n).val ≤ n :=
  (pickMax n).property

abbrev Balance (cap : Nat) := {b : Nat // b ≤ cap}

def acceptKnown (cap b : Nat) (h : b ≤ cap) : Balance cap :=
  ⟨b, h⟩

def readBalance (cap : Nat) (b : Balance cap) : Nat :=
  b.val

def checkBalance (cap b : Nat) : Option (Balance cap) :=
  if h : b ≤ cap then some ⟨b, h⟩ else none

#eval readBalance 10 (acceptKnown 10 8 (by decide))
#eval (checkBalance 10 11).map (fun x => x.val)

structure Account where
  balance : Nat
  limit : Nat
  valid : balance ≤ limit

def startAccount : Account := ⟨8, 10, by decide⟩

def raiseSilently (x : Account) (a : Nat) : Account :=
  ⟨x.balance + a, x.limit + a, Nat.add_le_add_right x.valid a⟩

example (x : Account) (a : Nat) :
    (raiseSilently x a).balance ≤ (raiseSilently x a).limit :=
  (raiseSilently x a).valid

#eval (raiseSilently startAccount 3).balance
#eval (raiseSilently startAccount 3).limit

def deposit (x : Account) (a : Nat) : Option Account :=
  if h : x.balance + a ≤ x.limit then
    some ⟨x.balance + a, x.limit, h⟩
  else
    none

def receipt (out : Option Account) : Option (Nat × Nat) :=
  out.map (fun y => (y.balance, y.limit))

#eval receipt (deposit startAccount 0)
#eval receipt (deposit startAccount 1)
example : receipt (deposit startAccount 2) = some (10, 10) := by rfl
example : receipt (deposit startAccount 3) = none := by rfl

theorem depositSpec (x y : Account) (a : Nat)
    (ok : deposit x a = some y) :
    y.balance = x.balance + a ∧ y.limit = x.limit := by
  unfold deposit at ok
  split at ok
  · have eq := Option.some.inj ok
    subst y
    exact ⟨rfl, rfl⟩
  · cases ok

theorem respectsOldLimit (x y : Account) (a : Nat)
    (ok : deposit x a = some y) : y.balance ≤ x.limit := by
  have sameLimit := (depositSpec x y a ok).2
  calc
    y.balance ≤ y.limit := y.valid
    _ = x.limit := sameLimit
