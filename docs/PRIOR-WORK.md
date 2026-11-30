# Prior work and community discussion

Checked 2026-11-26. Sources: the public Lean Zulip archive (leanprover-community.github.io/archive,
"Last updated: Feb 28 2026", so later Zulip discussion is unchecked), Mathlib `v4.36.0`, LeanPool,
TauCeti and lean-ramsey (current `main`), and the GitHub repository `b-mehta/ExponentialRamsey`.
Nothing was posted anywhere.

## Earlier formalisations of the same theorem

* **Bhavik Mehta, Lean 3 (complete).** Announced on Zulip (#maths, "A recent proof about Ramsey
  numbers", 6 November 2023) with a guest post on the Xena blog (4 November 2023): a complete
  formalisation of the main result of Campos–Griffiths–Morris–Sahasrabudhe, written in Lean 3
  while the paper was under review. This predates Paulson's Isabelle development (September
  2024) and is the first formalisation of the theorem.
* **Bhavik Mehta, Lean 4 port (in progress).** `b-mehta/ExponentialRamsey`, pinned to Lean
  `v4.29.0-rc6`; source headers say Apache 2.0. As of its last commit (12 August 2026, "Port
  Section5.lean to lean4") the root module imports the prerequisites and Sections 4–5; Sections
  6–12 are commented out and the final section is absent, so the headline theorem is not yet
  ported. Its `Prereq/Ramsey.lean` defines `EdgeLabelling`, `TopEdgeLabelling`, `MonochromaticOf`,
  `IsRamseyValid`, `ramseyNumber (n : K → ℕ)` (via `Nat.find`) and `diagonalRamsey k :=
  ramseyNumber ![k, k]`, and proves `diagonalRamsey_le_four_pow`.
* **L. C. Paulson, Isabelle/HOL** (AFP, September 2024): the source this library translates.

This library is therefore not the first formalisation of the theorem, nor the first in Lean. What
it adds: a complete Lean 4 proof on current Mathlib (`v4.36.0`, module system), following
Paulson's development theorem by theory, with Paulson's explicit constant `1/2000`, plus the
original sharper constant `1/519` (`CGMS/Sharp.lean`).

## Mathlib

* `SimpleGraph.EdgeLabeling` and `SimpleGraph.TopEdgeLabeling`
  (`Mathlib/Combinatorics/SimpleGraph/Coloring/EdgeLabeling.lean`, authors Bhavik Mehta and
  Olivia Röhrig) are the upstreamed half of Mehta's `Prereq/Ramsey.lean`. This library's
  two-colourings (`TwoColoring V := TopEdgeLabeling V Bool`) build on them.
* Mathlib `v4.36.0` has **no Ramsey-number definition** (its only "Ramsey" files are Hindman and
  Hales–Jewett). Mehta wrote on Zulip (#Is there code for X?, "Small Ramsey numbers", 21 December
  2024) that he aimed to bring "all the definitions and small numbers" to Mathlib. Any Mathlib
  submission of this library would have to align with, or wait for, that definition. The shape
  used here (`ramseyNumber (n : ι → ℕ)`, used as `ramseyNumber ![r, s]`) already matches Mehta's.
* Stirling's formula: the library uses `Mathlib.Analysis.SpecialFunctions.Stirling` rather than
  re-deriving it.

## Design statements on Zulip

* Edge labellings (#Is there code for X?, "Edge labellings", March 2024): Kyle Miller listed the
  possible encodings; Mehta described his edge-labelling code as "pretty close to PR-able" (it has
  since been merged, above). Mehta and Felix Weilacher: infinite Ramsey should be stated for
  hypergraphs, not graphs; Peter Nelson's PR #12167 does infinite hypergraph Ramsey.
* Finite Ramsey (#graph theory, "Ramsey THeory", July 2021): Mehta preferred going "straight for a
  more general version" rather than updating his early two-colour proof.

## LeanPool, TauCeti and lean-ramsey

* LeanPool `FiniteRamsey`: the source of `CGMS/Basic` (copied, see `DESIGN.md`).
* LeanPool `RamseyReservoir` (same author as this library): a different "book" notion
  (`SimpleGraph.ContainsBook`) for greedy Ramsey arguments. Unrelated proofs, but the word "book"
  is used in both; the name-clash check covers it.
* lean-ramsey: the general Ramsey-number library from which FiniteRamsey was extracted; no
  overlap with the CGMS argument.
* TauCeti: no Ramsey content; its Stirling files are not used here.

## Consequences

1. The README and the module docstrings must credit Mehta's formalisation as prior work.
2. Before any Mathlib submission, the Ramsey-number definition should be agreed with Mehta's
   planned upstreaming; this is a question for the owner to raise, not something to decide here.
3. Mehta's Lean 4 port is the natural Mathlib-adjacent CGMS formalisation; this library's
   distinct value is the complete Lean 4 proof following Paulson's explicit-constant development.

## Name clashes (checked 2026-11-26)

Public declaration names (theorem, def, abbrev, instance, structure, class, inductive) were
compared with Mathlib `v4.36.0`, LeanPool, TauCeti and lean-ramsey.

| Part | Public names | Clashes |
| --- | --- | --- |
| The translation (`CGMS.*`, `CGMS/Main.lean`) | 946 | none |
| `CGMS/Ramsey` | 10 | none |
| `CGMS/Basic` | 138 | all 138, with LeanPool `FiniteRamsey` and lean-ramsey |

The `CGMS/Basic` clashes are by design: it is a verbatim copy of LeanPool `FiniteRamsey` (itself
extracted from lean-ramsey), replaced by an import of `LeanPool.FiniteRamsey` in the LeanPool
configuration (`DESIGN.md`). Two further points:

* `SimpleGraph.ramseyNumber` here is FiniteRamsey's. Mehta's `ExponentialRamsey` defines a
  `SimpleGraph.ramseyNumber` of the same shape; if his definition reaches Mathlib, `CGMS/Basic`
  must be replaced by Mathlib's (see "Consequences" above).
* No semantic duplicates were found for the `CGMS/Ramsey` lemmas: FiniteRamsey has
  `colorGraph_pullback_map_le` (an inequality), where `labelGraph_pullback` is the equality, and
  Mathlib's edge-labelling file has `pullback_apply` and `get_pullback` but no `labelGraph`
  pullback lemma.
