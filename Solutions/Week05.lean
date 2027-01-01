-- Miniature relational semantics. A command relates an initial and a final state.
namespace School
structure Store where
  x : Nat
  y : Nat
  tmp : Nat

abbrev Cmd := Store → Store → Prop
abbrev Assertion := Store → Prop

def Hoare (P : Assertion) (c : Cmd) (Q : Assertion) : Prop :=
  ∀ s t, P s → c s t → Q t

def update (f : Store → Store) : Cmd := fun s t => t = f s
def seq (c d : Cmd) : Cmd := fun s t => ∃ u, c s u ∧ d u t

theorem updateRule (P Q : Assertion) (f : Store → Store)
    (vc : ∀ s, P s → Q (f s)) : Hoare P (update f) Q := by
  intro s t hp ht
  change t = f s at ht
  rw [ht]
  exact vc s hp

theorem seqRule {P M Q : Assertion} {c d : Cmd}
    (h₁ : Hoare P c M) (h₂ : Hoare M d Q) : Hoare P (seq c d) Q := by
  intro s t hp h
  obtain ⟨u, hsu, hut⟩ := h
  exact h₂ u t (h₁ s u hp hsu) hut

inductive Loop (guard : Assertion) (body : Cmd) : Store → Store → Prop where
  | stop (s : Store) (off : ¬ guard s) : Loop guard body s s
  | more {s u t : Store} (on : guard s) (first : body s u)
      (rest : Loop guard body u t) : Loop guard body s t

theorem whileRule {P Q g : Assertion} {body : Cmd} (I : Assertion)
    (init : ∀ s, P s → I s)
    (pres : Hoare (fun s => I s ∧ g s) body I)
    (exit : ∀ s, I s → ¬ g s → Q s) : Hoare P (Loop g body) Q := by
  have sound : ∀ s t, Loop g body s t → I s → Q t := by
    intro s t run
    induction run with
    | stop s off => exact fun hi => exit s hi off
    | more on first rest ih => exact fun hi => ih (pres _ _ ⟨hi, on⟩ first)
  intro s t hp run
  exact sound s t run (init s hp)

-- A small VC generator for a loop with a deterministic body.
theorem loopVC {P Q g : Assertion} {f : Store → Store} (I : Assertion)
    (init : ∀ s, P s → I s)
    (step : ∀ s, I s → g s → I (f s))
    (exit : ∀ s, I s → ¬ g s → Q s) :
    Hoare P (Loop g (update f)) Q :=
  whileRule I init (updateRule _ _ f (fun s h => step s h.1 h.2)) exit

def save : Cmd := update (fun s => {s with tmp := s.x})
def copyY : Cmd := update (fun s => {s with x := s.y})
def restoreX : Cmd := update (fun s => {s with y := s.tmp})
def swapCmd : Cmd := seq save (seq copyY restoreX)

def running : Assertion := fun s => s.x ≠ 0
def batchStep (s : Store) : Store := {s with x := s.x - 1, y := s.y + 2}
def batch : Cmd := Loop running (update batchStep)
end School

namespace School

theorem swapCorrect (a b : Nat) :
    Hoare (fun s => s.x = a ∧ s.y = b) swapCmd
          (fun s => s.x = b ∧ s.y = a) := by
  unfold swapCmd save copyY restoreX
  apply seqRule (M := fun s => s.tmp = a ∧ s.y = b)
  · apply updateRule
    intro s h
    exact h
  · apply seqRule (M := fun s => s.tmp = a ∧ s.x = b)
    · apply updateRule
      intro s h
      exact h
    · apply updateRule
      intro s h
      exact ⟨h.2, h.1⟩

def inv (n m : Nat) : Assertion := fun s => s.y + 2 * s.x = m + 2 * n

theorem batchCorrect (n m : Nat) :
    Hoare (fun s => s.x = n ∧ s.y = m) batch
          (fun s => s.x = 0 ∧ s.y = m + 2 * n) := by
  unfold batch
  apply loopVC (inv n m)
  · intro s h
    unfold inv
    omega
  · intro s hi hg
    unfold inv at hi ⊢
    unfold running at hg
    simp only [batchStep]
    omega
  · intro s hi hg
    unfold inv at hi
    unfold running at hg
    omega

end School
