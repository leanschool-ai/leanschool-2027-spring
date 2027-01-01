def rev {α : Type} : List α → List α
  | [] => []
  | x :: xs => rev xs ++ [x]

#eval rev [1,2,3]

theorem revLength {α : Type} (xs : List α) :
    (rev xs).length = xs.length := by
  induction xs with
  | nil => rfl
  | cons x xs ih => simp [rev, ih]

theorem revAppend {α : Type} (xs ys : List α) :
    rev (xs ++ ys) = rev ys ++ rev xs := by
  induction xs with
  | nil => simp [rev]
  | cons x xs ih => simp [rev, ih, List.append_assoc]

theorem revTwice {α : Type} (xs : List α) :
    rev (rev xs) = xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih => simp [rev, revAppend, ih]

inductive Total : List Nat → Nat → Prop where
  | empty : Total [] 0
  | post (a : Nat) {xs : List Nat} {n : Nat} :
      Total xs n → Total (a :: xs) (a + n)

example : Total [2, 5] 7 := Total.post 2 (Total.post 5 Total.empty)

theorem totalSound {xs : List Nat} {n : Nat} (h : Total xs n) :
    xs.sum = n := by
  induction h with
  | empty => rfl
  | post a prev ih => simp [ih]

def put (a : Nat) : List Nat → List Nat
  | [] => [a]
  | b :: bs => if a ≤ b then a :: b :: bs else b :: put a bs

def sortTx : List Nat → List Nat
  | [] => []
  | a :: xs => put a (sortTx xs)

def SortSpec (xs ys : List Nat) : Prop :=
  ys.Pairwise (· ≤ ·) ∧ ys.Perm xs

#eval sortTx [5,2,5]

theorem combineSort
    (ordered : ∀ (a : Nat) (ys : List Nat), List.Pairwise (· ≤ ·) ys →
      (put a ys).Pairwise (· ≤ ·))
    (perm : ∀ a ys, (put a ys).Perm (a :: ys))
    (xs : List Nat) : SortSpec xs (sortTx xs) := by
  induction xs with
  | nil => exact ⟨.nil, .nil⟩
  | cons a xs ih =>
    exact ⟨ordered a _ ih.1, (perm a _).trans (.cons a ih.2)⟩
