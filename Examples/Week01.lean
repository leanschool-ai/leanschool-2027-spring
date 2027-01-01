def balanceOnly (balance amount : Nat) : Nat :=
  balance - amount

#eval balanceOnly 10 3  -- 7
#eval balanceOnly 2 2   -- 0
#eval balanceOnly 2 5   -- 0
#eval (2 : Int) - 5     -- -3

#check balanceOnly
#check balanceOnly 10
#check balanceOnly 10 3 = 7

example : balanceOnly 10 3 = 7 := by
  rfl

theorem withdrawZero (b : Nat) : balanceOnly b 0 = b := by
  rfl

#check (7 : Nat)
#check Nat.succ
#check fun x : Nat => x + 1
#check (fun x => balanceOnly x 3)

def fromTen : Nat → Nat := balanceOnly 10
#eval fromTen 4

inductive Receipt where
  | paid (remaining : Nat)
  | rejected

#check Receipt.paid
#check Receipt.rejected
#check Option Nat
#check (some 0 : Option Nat)
#check (none : Option Nat)

def describe : Option Nat → String
  | none => "declined"
  | some 0 => "empty"
  | some (Nat.succ _) => "remaining"

#eval describe none       -- "declined"
#eval describe (some 0)   -- "empty"
#eval describe (some 7)   -- "remaining"

def countPaid {α : Type} : List (Option α) → Nat
  | [] => 0
  | none :: rest => countPaid rest
  | some _ :: rest => Nat.succ (countPaid rest)

#check @countPaid
#eval countPaid [some 0, none, some 7]  -- 2
#eval countPaid [some "ok", none]       -- 1
#eval countPaid (α := Nat) []           -- 0

#eval balanceOnly 2 5
#check (balanceOnly 2 5 = 0)
#check (balanceOnly 2 5 = 9)
#eval decide (balanceOnly 2 5 = 9)
#check Nat.sub_add_cancel

theorem restore (b a : Nat) (h : a ≤ b) :
    balanceOnly b a + a = b := by
  exact Nat.sub_add_cancel h

#check restore
#check restore 10 3

#check Nat
#check Prop
#check Type
#check Type 1
#check (∀ n : Nat, n = n)
#check (∀ P : Prop, P → P)

theorem keepEvidence (P : Prop) (h : P) : P := h
example (P : Prop) (p q : P) : p = q := by
  rfl

def strictWithdraw (b a : Nat) : Option Nat :=
  if a < b then some (b - a) else none

#eval strictWithdraw 10 3
#eval strictWithdraw 2 2
#eval strictWithdraw 2 5
#eval strictWithdraw 8 0
#eval strictWithdraw 0 0

def alwaysReject (_b _a : Nat) : Option Nat := none

example (b a : Nat) (_h : b < a) : alwaysReject b a = none := by
  rfl

example (b a r : Nat) (h : alwaysReject b a = some r) :
    r + a = b := by
  simp [alwaysReject] at h
