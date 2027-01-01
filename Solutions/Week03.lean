inductive Tree where
  | leaf (v : Nat)
  | node (l r : Tree)

def mirror : Tree → Tree
  | .leaf v => .leaf v
  | .node l r => .node (mirror r) (mirror l)

def leaves : Tree → Nat
  | .leaf _ => 1
  | .node l r => leaves l + leaves r

theorem countMirror (t : Tree) : leaves (mirror t) = leaves t := by
  induction t with
  | leaf v => rfl
  | node l r il ir => simp [mirror, leaves, il, ir, Nat.add_comm]

theorem twiceMirror (t : Tree) : mirror (mirror t) = t := by
  induction t with
  | leaf v => rfl
  | node l r il ir => simp [mirror, il, ir]

inductive Total : List Nat → Nat → Prop where
  | empty : Total [] 0
  | post (a : Nat) {xs : List Nat} {n : Nat} :
      Total xs n → Total (a :: xs) (a + n)


-- Induct on the derivation h. Do not assume totalSound.
theorem ledgerSound {xs : List Nat} {n : Nat} (h : Total xs n) :
    xs.foldr Nat.add 0 = n := by
  induction h with
  | empty => rfl
  | post a prev ih => simp [ih]

theorem totalUnique {xs : List Nat} {m n : Nat}
    (h₁ : Total xs m) (h₂ : Total xs n) : m = n := by
  exact (ledgerSound h₁).symm.trans (ledgerSound h₂)

-- Explain why the identity function passes both tree theorems.
