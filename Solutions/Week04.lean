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
def deposit (a : Nat) : StateM Nat Unit := do
  let b ← get
  set (b + a)

theorem depositCorrect (b a : Nat) : ((deposit a).run b).2 = b + a := by
  rfl

theorem posted (w : Wallet) (a : Nat) (h : a ≤ w.src) :
    transfer w a false true = (.ok (), ⟨w.src - a, w.dst + a⟩) := by
  simp [transfer, h]

theorem conserve (w : Wallet) (a : Nat) (s c : Bool) :
    total (transfer w a s c).2 = total w := by
  cases s <;> cases c <;> by_cases h : a ≤ w.src <;>
    simp [transfer, total, h] <;> omega

theorem atomic (w : Wallet) (a : Nat) (s c : Bool) (e : Failure)
    (h : (transfer w a s c).1 = .error e) :
    (transfer w a s c).2 = w := by
  cases s <;> cases c <;> by_cases ha : a ≤ w.src <;>
    simp [transfer, ha] at h ⊢

example : (transfer ⟨8,2⟩ 1 true true).1 = .error .sameAccount := by rfl
example : (transfer ⟨8,2⟩ 9 false true).1 = .error .insufficient := by rfl
example : (transfer ⟨8,2⟩ 3 false false).1 = .error .refused := by rfl
-- Give a wrong-direction counterexample and state the model boundary.
