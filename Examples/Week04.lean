def debit (b a : Nat) : Except String Nat :=
  if a ≤ b then .ok (b - a) else .error "insufficient"

def twice (b a : Nat) : Except String Nat := do
  let b₁ ← debit b a
  debit b₁ a

#eval twice 8 3
#eval twice 5 3

def spendOne : StateM Nat Unit := do
  let b ← get
  set (b - 1)

#eval spendOne.run 8

def keepDebit : StateM Nat (Except String Unit) := do
  spendOne
  pure (.error "credit failed")

#eval keepDebit.run 8

def hideState (b : Nat) : Except String (Unit × Nat) :=
  .error "credit failed"

structure Wallet where
  src : Nat
  dst : Nat
  deriving Repr, DecidableEq

inductive Failure where
  | sameAccount | insufficient | refused
  deriving Repr, DecidableEq

abbrev Outcome := Except Failure Unit × Wallet

def transfer (w : Wallet) (a : Nat) (same creditOK : Bool) : Outcome :=
  if same then (.error .sameAccount, w)
  else if a ≤ w.src then
    if creditOK then (.ok (), ⟨w.src - a, w.dst + a⟩)
    else (.error .refused, w)
  else (.error .insufficient, w)

#eval transfer ⟨8,2⟩ 3 false true
#eval transfer ⟨8,2⟩ 3 false false
#eval transfer ⟨8,2⟩ 9 false true
#eval transfer ⟨8,2⟩ 1 true true

def total (w : Wallet) := w.src + w.dst

inductive Reach (start : Wallet) : Wallet → Prop where
  | init : Reach start start
  | next {w : Wallet} (prev : Reach start w)
      (a : Nat) (s c : Bool) : Reach start (transfer w a s c).2

theorem allSteps (start w : Wallet) (path : Reach start w)
    (preserve : ∀ x a s c, total (transfer x a s c).2 = total x) :
    total w = total start := by
  induction path with
  | init => rfl
  | next prev a s c ih => exact (preserve _ a s c).trans ih
