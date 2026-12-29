# Formal Verification with Lean 4 | Six-Week Online Syllabus

From logical foundations to software verification, from the opening session to Demo Day

**Course goal** — Implement or model a software module in Lean 4, write a machine-checkable specification, and prove at least one central correctness property. Introduce a deliberate bug to show what the proof can catch and what it might miss.

**Textbook** — [The Hitchhiker’s Guide to Logical Verification, 2026 LMU Desktop Edition](./hitchhikers_guide_2026_lmu_desktop.pdf). Page numbers refer to the printed pages. The textbook provides the theoretical foundation. The wallet, authorization system, and industry case studies are supplementary course material.

**Prerequisites** — Familiarity with one programming language, functions, recursion, and basic logic. No prior experience with Lean or formal proofs is required.

**Format** — Plan for 7–9 hours per week. Weeks 1–5 include two 90-minute online lectures, a 90-minute guided lab, and about 3–4 hours of reading and assignments. Week 6 features a case study seminar, an engineering workshop, and Demo Day. Optional weekly office hours, recordings, starter code, and exercises are available. Work individually or in teams of two or three.

**Tools** — Lean 4, VS Code, Lake, Mathlib, and GitHub. All coursework and projects use Lean 4. Week 5 briefly compares Dafny and F* through one example. No additional installation is required. The case studies include short readings from source code in other languages.

## Course at a Glance

| Week | Guiding question | Chapters | Deliverable |
|---|---|---|---|
| 01 · Opening | How do we turn a requirement into a checkable proposition? | 1, 2, 12 | Withdrawal specification and first proof |
| 02 · Interactive proofs | How can an API express constraints? | 3, 4, 5, 12 | An API that preserves an invariant |
| 03 · Algorithm verification | What can a program still get wrong after its proofs pass? | 5, 6, 12 | Algorithm proof and project proposal |
| 04 · State and effects | Can a failed operation change state? | 6, 7, 9 | State transition proof and project prototype |
| 05 · Hoare logic | How do we prove a loop correct? | 9, 10 | Loop proof and peer review |
| 06 · Applications and presentations | How does a proof relate to the software that runs? | Review and open-source code | Three case studies, project repository, and live demo |

### Reading Plan and Preparation

- Week 4 covers Chapter 7, emphasizing state and exceptions. Three sessions draw on Chapter 12, moving from propositions and types to subtypes, quotient types, and axioms. Chapters 8, 11, 13, and 14 are optional project references.
- Before the course, the instructor provides a starter repository with pinned Lean and dependency versions. Install Lean 4 and the VS Code extension, then run `lake build`. The opening session includes setup troubleshooting.
- For Weeks 4 and 5, the instructor provides the miniature imperative language, execution relation, Hoare rules, and the textbook’s `vcg` implementation. Students write specifications, develop invariants, and complete proofs. Building a verifier from scratch is outside the course scope.
- A digital wallet connects the exercises on specifications, constrained APIs, and state transitions. Students may adapt weekly work to a different final project.

## Week 1 | Opening and Formal Specifications

**Reading** — §§1.1–1.3 and 2.1–2.3 (selected pages from pp. 3–20). Guided reading of §§12.1–12.2 (pp. 163–166).

**Session 1 · Opening (90 minutes)** — Spend 15 minutes on course goals, teams, and completion criteria. Compare unit tests, property-based tests, and proofs for 20 minutes. In a 25-minute demo, examine a withdrawal function that passes routine tests but violates its specification. Use the final 30 minutes to check the environment and complete a first proof.

**Session 2 · From programs to propositions** — Explore types, terms, functions, pattern matching, and theorem statements. Use `#check`, `#eval`, and the goal view to distinguish evaluation from proof. Introduce propositions as types through `Prop`, `Type`, and universe levels.

**Guided lab** — Account balances are natural numbers. With natural-number subtraction, withdrawing 5 from a balance of 2 and withdrawing exactly 2 both return 0. Explain why the result cannot distinguish failure from an empty account, then design an interface that represents failure explicitly.

**Assignment** — Submit `Week01.lean`. Define a withdrawal function and give examples covering sufficient funds, an exact withdrawal, and insufficient funds. State two properties. After a successful withdrawal, the remaining balance plus the amount withdrawn equals the original balance. An overdraft attempt fails. Prove at least one property in general and explain in one sentence why the three examples cannot establish the other.

## Week 2 | Interactive Proofs and Type Constraints

**Reading** — §§3.1–3.8 (pp. 24–35), §§4.1–4.6 (pp. 37–49), and §12.4 (pp. 168–170). Use §§5.1–5.4 for the lab. Optional reading is §4.7.

**Session 1 · Reasoning backward from a goal** — Read the local context and goal. Use `intro`, `exact`, `apply`, `constructor`, and `cases` for implications, conjunctions, and quantifiers. Handle equalities with `rw` and `simp`.

**Session 2 · Structuring proofs and designing APIs** — Break down proofs with `have`, `calc`, and `induction`. Compare passing a proof at each call with packaging a constraint in a subtype. Distinguish validation of external inputs from internal invariants.

**Guided lab** — Design an account with a balance limit. Constructing an account requires evidence that its balance respects the limit.

```lean
structure Account where
  balance : Nat
  limit : Nat
  valid : balance ≤ limit
```

**Assignment** — Submit `Week02.lean`. Complete two exercises each on logic, rewriting, and induction. Implement an update for an account or bounded counter and prove that successful updates respect the limit. Include one boundary case and one rejected update. Explain who supplies the validity proof.

**Project checkpoint** — Review the project options and form teams. Describe one software bug you want to rule out in plain English.

## Week 3 | Recursive Algorithms and Specification Completeness

**Reading** — §§5.1–5.4 and 5.7–5.9 (selected pages from pp. 57–74), §§6.1–6.5 (pp. 79–90). Guided reading of §§12.3 and 12.5 (selected pages from pp. 167–175).

**Session 1 · Structural and rule induction** — Explore structural recursion on lists and binary trees. Prove that reversal preserves length, then discover an append lemma while proving that reversing twice restores the original list. Use inductive predicates to distinguish induction on data from induction on derivations.

**Session 2 · Is the specification strong enough?** — A sorting function that always returns the empty list produces sorted output while losing data. Require the output to be a permutation of the input so duplicate counts are preserved. Use different list representations to introduce equivalence relations and quotient types. Discuss the axiom of choice and the limits of noncomputable definitions.

**Guided lab** — The instructor supplies insertion sort and a framework for auxiliary lemmas. Groups prove that insertion preserves sortedness or satisfies the required permutation relation, then explain how the two results establish correctness.

**Assignment** — For the core exercise, choose list reversal, a stack, or binary tree mirroring. Complete one auxiliary lemma and one main theorem. For the advanced exercise, prove both sortedness and permutation for insertion sort. Both tracks must include a faulty implementation that satisfies a weak specification and a stronger specification that rules it out.

**Project milestone 1** — Submit a one-page proposal, the program interface, and at least two Lean theorem statements. Identify the input domain, key assumptions, and properties outside the current scope.

## Week 4 | Effects, State Machines, and Operational Semantics

**Reading** — Chapter 7 (pp. 99–111), focusing on §§7.1–7.6. Sections 7.7–7.9 introduce nondeterminism, automation, and generic iteration. Review §6.3 and read §§9.1–9.4 (pp. 131–136). Small-step semantics in §§9.5–9.6 is optional.

**Session 1 · What happens to state on failure?** — Start with `pure`, `bind`, the three monad laws, and `do` notation. Explore `Option`, `Except`, and `StateM`. Compare an interface that returns state even on failure with one that returns a new state only on success. Discuss how callers can observe balances after an error.

**Session 2 · Describing execution with relations** — Model states, assignments, sequencing, conditionals, and loops. Read the big-step judgment ⟨S, σ⟩ ⇓ σ′ and explain why it describes only terminating executions. Define reachability with an inductive predicate. Derive an invariant for every reachable state from initialization and preservation by a single step.

**Guided lab** — In a two-account wallet, debit the sender and deliberately fail the credit step. Check whether the debit persists. Design a return type that makes failure atomicity expressible. If the interface returns only an error code, explain what additional state semantics are needed to discuss rollback.

**Assignment** — Submit `Week04.lean`. For transfers between distinct accounts, prove conservation of the total balance on success and unchanged observable balances on failure. Include insufficient funds and same-account examples. State the rule for same-account transfers. Optionally prove conservation across any sequence of valid operations.

**Project milestone 2** — Submit a working core implementation, a state or data model, and the first completed theorem. Purely functional projects can use representation invariants in place of state transitions.

## Week 5 | Hoare Logic and Automated Software Verification

**Reading** — Review §§9.2–9.4. Study §§10.1–10.7 (pp. 141–150) and read §10.8 with the instructor (pp. 151–152).

**Session 1 · Reading program contracts** — Use variable swapping to derive the rules for assignment, sequencing, conditionals, and consequence. Explain why the partial correctness triple `{P} C {Q}` guarantees Q only if execution starts in a state satisfying P and terminates. End with the language comparison below.

**Session 2 · Finding loop invariants** — Analyze initialization, preservation, and exit for the addition program in §10.5. Use §10.7 to generate verification conditions. Compare manual rule application with `vcg` followed by `simp`, `omega`, and `aesop`.

**Guided lab** — Run the following program over natural numbers. The textbook defines this imperative language inside Lean. Its Hoare rules do not directly apply to arbitrary native Lean programs.

```text
while n ≠ 0 do
    n := n - 1
    m := m + 1
```

| Proof obligation | What to establish |
|---|---|
| Initialization | The initial values are n₀ and m₀, so n + m = n₀ + m₀. |
| Preservation | When n is nonzero, decrementing n and incrementing m preserves the sum. |
| Exit | Since n = 0, we have m = n₀ + m₀. |
| Termination (advanced) | The natural number n strictly decreases on each iteration and the loop body terminates. |

**Assignment** — Complete the Lean proof for the addition loop. Change the increment to 2, then propose and prove a new specification. Submit a goal that automation could not solve directly and explain which lemma or invariant was missing. Termination is an optional challenge.

**Project milestone 3** — Complete the main proof and exchange repositories for a peer build and review. Check that the assumptions can hold, that the specification covers failure paths, and that the proof contains no placeholders. Prepare or record a bug injection demo.

### In-Class Comparison · 8 Minutes

Read one example without installing additional tools. For natural numbers x and y, the caller guarantees y ≤ x. The result r must satisfy r + y = x.

**Dafny** uses a method contract to separate the caller’s obligations from the implementation’s guarantees. [Contracts tutorial](https://dafny.org/dafny/OnlineTutorial/guide)

```dafny
method Subtract(x: nat, y: nat) returns (r: nat)
  requires y <= x
  ensures r + y == x
{
  r := x - y;
}
```

**F\*** expresses the constraints through refinement types on the parameter and result. [F* textbook](https://fstar-lang.org/tutorial/book/intro.html)

```fstar
let subtract (x:nat) (y:nat{y <= x})
  : r:nat{r + y == x} = x - y
```

**Back in Lean 4**, identify the parameter and proof that correspond to those two constraints.

```lean
def subtract (x y : Nat) (h : y ≤ x) : {r : Nat // r + y = x} :=
  ⟨x - y, Nat.sub_add_cancel h⟩
```

**Discussion** — Drop the precondition and take x = 2 and y = 5. Natural-number subtraction in Lean yields 0. Why does the equation fail? These classroom examples have not been run.

## Week 6 | Industry Case Studies and Demo Day

**Reading** — Review the relevant definitions in Chapters 5, 6, 7, 9, 10, and 12. The case studies refer to specific repository commits reviewed on December 16, 2026. Read the source directly in class. No external builds are required. The analysis is based on source inspection. The three repositories were not rebuilt, and the adapted classroom examples have not been run.

**Case study seminar (90 minutes)** — Spend 10 minutes mapping the relationship between production code and Lean, 20 minutes on Dalek, 25 on Cedar, 20 on Lynx, and 15 comparing the limits of each approach. Each team submits a one-page analysis of one case. Identify the theorem, its assumptions, the connection between software and model, and one risk the proof leaves open.

| Project | What Lean checks | Connection to running software | Chapters |
|---|---|---|---|
| [curve25519-dalek](https://github.com/Beneficial-AI-Foundation/curve25519-dalek-lean-verify) | Translated definitions of Rust functions | Extraction with Aeneas | 5, 12 |
| [Cedar](https://github.com/cedar-policy/cedar-spec) | Executable authorization semantics | Randomized differential testing against Rust | 6, 9, 10 |
| [Lynx](https://github.com/josevalim/lynx) | Functions and concurrent process models | Laws in the source language and translation into Lean | 5, 7, 9 |

### 1 · curve25519-dalek — From Machine Integers to Mathematical Guarantees

[Project overview and development move](https://github.com/Beneficial-AI-Foundation/curve25519-dalek-lean-verify/blob/52cad87d054943c96c984d99d9ea9e5d043b0d65/README.md) · [Trust assumptions](https://github.com/Beneficial-AI-Foundation/curve25519-dalek-lean-verify/blob/52cad87d054943c96c984d99d9ea9e5d043b0d65/site/details.md#L101-L130) · [Function status table](https://github.com/Beneficial-AI-Foundation/curve25519-dalek-lean-verify/blob/52cad87d054943c96c984d99d9ea9e5d043b0d65/status.csv) · [add_spec](https://github.com/Beneficial-AI-Foundation/curve25519-dalek-lean-verify/blob/52cad87d054943c96c984d99d9ea9e5d043b0d65/Curve25519Dalek/Specs/Backend/Serial/U64/Field/FieldElement51/Add.lean#L22-L35)

curve25519-dalek is a Rust library for elliptic curve operations. The verification project uses Aeneas to translate selected Rust implementations into Lean definitions. Contributors then write specifications and proofs. The original repository directs ongoing development to the [Dalek fork](https://github.com/Beneficial-AI-Foundation/curve25519-dalek-fork/). This example uses a snapshot of the original repository.

**Read the theorem first.** The serial 64-bit backend represents a field element as a `FieldElement51` with five `U64` limbs. Assume that at each index i, both input limbs are smaller than 2⁵³. The theorem `add_spec` guarantees that the call succeeds, that each output limb equals the mathematical sum of the corresponding input limbs, and that each is smaller than 2⁵⁴. This step performs no modular reduction. The implementation calls `add_assign`. The outer proof unfolds `add` and uses `step*` to reuse the imported [lower-level specification](https://github.com/Beneficial-AI-Foundation/curve25519-dalek-lean-verify/blob/52cad87d054943c96c984d99d9ea9e5d043b0d65/Curve25519Dalek/Specs/Backend/Serial/U64/Field/FieldElement51/AddAssign.lean).

**Check the scope.** Applying the result to Rust requires checking the extracted version, backend, translation semantics, and preconditions. This theorem leaves open whether every caller respects the bounds. It also leaves constant-time behavior, side-channel resistance, and the security of an entire protocol outside its scope.

**Lean exercise (Weeks 2 and 3)** — Prove a bound for one limb. What remains to connect machine addition to mathematical addition?

```lean
import Mathlib
example (x y : Nat) (hx : x < 2^53) (hy : y < 2^53) :
    x + y < 2^54 := by
  omega
```

**Discussion guide** — Relate the actual machine operation to natural-number arithmetic, rule out overflow, and prove that array accesses are valid. If the output bound is tightened to 2⁵³, take x = y = 2⁵² as a counterexample.

### 2 · Cedar — One Specification for Proof and Testing

[Repository structure](https://github.com/cedar-policy/cedar-spec/blob/b182068fb59ab06789b565e177156b7abceeafce/README.md) · [Executable authorizer](https://github.com/cedar-policy/cedar-spec/blob/b182068fb59ab06789b565e177156b7abceeafce/cedar-lean/Cedar/Spec/Authorizer.lean) · [Authorization theorems](https://github.com/cedar-policy/cedar-spec/blob/b182068fb59ab06789b565e177156b7abceeafce/cedar-lean/Cedar/Thm/Authorization.lean#L67-L125) · [Rust differential test entry point](https://github.com/cedar-policy/cedar-spec/blob/b182068fb59ab06789b565e177156b7abceeafce/cedar-drt/fuzz/fuzz_targets/abac.rs#L26-L71)

Cedar is an authorization policy language and engine. It decides whether to allow a request based on the principal, action, resource, context, entities, and policies. The analysis covers the Cedar language and authorizer. Its conclusions do not extend to AWS IAM as a whole.

**Class poll.** Alice is a document editor. A permit policy allows her to edit a document, but the document is frozen and a forbid policy also applies. What happens? What changes if the forbid policy is removed? What if both policies are removed?

| Permit applies | Forbid applies | Decision | Lean theorem |
|---|---|---|---|
| Yes | Yes | Deny | `forbid_trumps_permit` |
| Yes | No | Allow | `allowed_iff_explicitly_permitted_and_not_denied` |
| No | No | Deny | `default_deny` |
| No | Yes | Deny | `forbid_trumps_permit` |

**Two kinds of evidence.** The Lean function `isAuthorized` serves as an executable specification. Its theorems cover arbitrary requests, entities, and policies within the model. Separately, the testing framework generates inputs, calls Lean through a foreign function interface (FFI), and compares the Rust result on the same input. This can uncover discrepancies. Untested inputs may still produce different results. If the policy author omits the freeze rule, both engines could agree while violating the business requirement.

**Lean exercise (Weeks 2 and 5)** — Represent matches for the two policy types with two `Bool` values and define the decision as `permit && !forbid`. Prove that the result is false whenever `forbid` is true. Change the implementation to `permit || !forbid` and find a counterexample. This simplification omits expression evaluation, error diagnostics, and policy IDs.

### 3 · Lynx — Bringing Lean Proofs into Erlang and Elixir Projects

[Design and limitations](https://github.com/josevalim/lynx/blob/7ba318fbb9939967e9b0d0fcc33a2a9992ac6e76/README.md) · [Lynx API](https://github.com/josevalim/lynx/blob/7ba318fbb9939967e9b0d0fcc33a2a9992ac6e76/lib/lynx.ex) · [List reversal](https://github.com/josevalim/lynx/blob/7ba318fbb9939967e9b0d0fcc33a2a9992ac6e76/examples/reverse.exs#L8-L42) · [Concurrent server](https://github.com/josevalim/lynx/blob/7ba318fbb9939967e9b0d0fcc33a2a9992ac6e76/examples/concurrency/server.exs#L50-L65)

Lynx is a verification tool. Developers write a `law` in the source language, state assumptions with `requires`, describe the goal with `ensures`, and write the proof block in Lean. Lynx translates the functions and properties and assembles a theorem for the Lean kernel to check. Ordinary functions map directly to Lean functions. Processes, messages, and scheduling use an explicit state transition model.

**Case A · A weak specification over an infinite input domain.** The law `reverse_empty` establishes that an empty input returns the accumulator unchanged. The proof of `reverse_list` uses induction to show that two proper lists produce a proper list. An implementation that always returns the accumulator would satisfy both laws. Even a proof covering every admissible input can miss the function’s essential behavior.

**Case B · All runs over a finite input domain.** In `server.exs`, a client sends elements in sequence and collects the doubled results. The law `double_all_doubles` admits only n ∈ {0, 1, 2}, corresponding to `[]`, `[1, 2]`, and `[3, 4, 5]`. The proof splits on n and uses `lynx_check` to check every modeled run for each input against the sequential function. Lists of arbitrary length remain outside the claim. Lynx is still at an early stage. The translator, runtime model, and coverage of built-in functions all affect what the result establishes.

**Lean exercise (Weeks 3 and 4)** — Strengthen the specification. For all proper lists xs and acc, the result should equal `reverse(xs) ++ acc`, using an independent mathematical definition of reversal on the right. Test the faulty implementation with `xs = [1, 2]` and `acc = [3]`. The expected result is `[2, 1, 3]`.

### Engineering Workshop (90 minutes)

- **25 minutes · Reproducible builds** — Run `lake build` from a clean checkout. Confirm that the entry point imports every submitted module. Reuse the build command in GitHub Actions and show how an implementation change breaks a proof.
- **25 minutes · Proof review** — Inspect the main theorem statements, `#print axioms` output, and dependencies. Distinguish standard logical axioms from custom assumptions that bypass proof obligations. Check for `sorry` and `admit` even after a successful build.
- **15 minutes · AI-assisted proofs** — Compare a proposed solution with the original requirements. Find any added assumptions or weakened conclusions. Explain the key lemmas and have Lean check the proof.
- **25 minutes · Peer rehearsal** — A partner team selects a boundary input or proposes a faulty implementation. The presenting team determines whether its specification rules it out.

## Final Project

| Track | Suggested project | Minimum verification goal |
|---|---|---|
| Wallets and state machines | Two-account transfers | Preserve total funds on success and balances on failure |
| Numerical software · Dalek | Bounded integer addition | Match the mathematical sum within the representable range |
| Authorization · Cedar | Mini Cedar | Prove default denial and forbid precedence, plus a positive example of authorization |
| Concurrency · Lynx | Simplified message processor | Define the input and scheduling scope and prove agreement with a sequential specification |
| Pure functions and algorithms | Insertion sort or an expression compiler | Prove sortedness and permutation, or preservation of evaluation through compilation |

**Submission checklist** — Submit a repository containing Lean sources, the toolchain, and dependency configuration. The README should document requirements, specifications, assumptions, the location of the main theorem, build instructions, and limitations. Include presentation materials and either a reproducible faulty version or instructions describing the change. The main branch must build. Submitted proofs must contain no placeholders or custom axioms introduced to bypass proof obligations. If a result covers only a model, explain its relationship to the implementation.

## Demo Day | Presentations and Q&A

Reserve 2–3 hours, with 12 minutes per team. Adjust the number of sessions to the class size. For ten teams, allow 5 minutes for opening remarks, 120 for presentations, 10 for a break, and 15 for the wrap-up, for a total of 150 minutes.

| Time | Activity |
|---|---|
| 1 minute | Use a concrete input to illustrate the requirement and a possible bug. |
| 2 minutes | Explain the formal specification, assumptions, and scope. |
| 2 minutes | Show the function, state machine, or execution relation. |
| 2 minutes | Walk through a key lemma, induction step, or loop invariant. |
| 2 minutes | Run Lean live, inject a bug, and show a failed proof or expose a weak specification. |
| 3 minutes | Discuss remaining risks and take questions. |

### Final Slide for Every Team

Use four sentences to explain the evidence behind your claims.

1. Which inputs, states, and executions does the guarantee cover?
2. Which theorem did Lean check? State its assumptions and conclusion.
3. How does the program in the theorem connect to the code that runs? Where did you rely on translation, differential testing, or manual review?
4. What faulty implementation could still pass the current proofs, or what specific risk remains outside their scope?

During peer review, first check whether the specification is strong enough and whether the claims extend beyond the model. The main goal is to explain precisely where a proof applies.

## Assessment and Feedback

| Component | Weight | Criteria |
|---|---:|---|
| Assignments, Weeks 1–5 | 30% | 6% per week for specifications, proofs, and boundary cases |
| Labs and case studies | 20% | Guided labs 10%, case analysis 5%, project peer review 5% |
| Final project | 40% | Specification quality 10%, core proofs 15%, reproducibility 5%, scope and error analysis 10% |
| Demo Day | 10% | Clarity, bug injection, and responses to questions |

**Final check** — Ask another team to locate the main theorem and reproduce the build using only the README, then restate the guarantee in their own words. If their interpretation differs from the team’s intent, check whether the requirements, theorem, and documentation agree.
