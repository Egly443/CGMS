# Design

This file records the design decisions for the library and the gates every module must pass. It
is written for contributors and for reviewers assessing the code as a Mathlib strawman.

## Decisions (2026-11-26, owner)

| Question | Decision |
| --- | --- |
| Licence | Apache-2.0 with a `NOTICE` file carrying Paulson's attribution and the verbatim AFP BSD licence. Each file uses the LeanPool header naming Brian Sanders; ported modules name their Isabelle theory in the module docstring. Paulson gave permission on 30 November 2026 to publish the Lean 4 version, on condition that he and the AFP are credited for the original; recorded in `NOTICE`. |
| Base API | Self-contained: no dependency besides Mathlib. Names and shapes follow the LeanPool FiniteRamsey project (`lean-ramsey`) so the two can later be unified. |
| Toolchain | LeanPool's pin: Lean `v4.36.0`, Mathlib `v4.36.0`, Lean module system (`module`, `public import`, `public section`; `@[expose]` only on the definitions a proof in another module unfolds). |
| Headline | Theorem 1.1 with the round constant `R(k, k) ≤ (4 - 1/2000)^k` for large `k`. Paulson's `Main_1_1` proves it with `ε = 0.00134`, stated exactly as `ramseyNumber_le_four_sub_pow_paulson`. The constant `4 - 1/519` (`CGMS/Sharp.lean`) comes from a tighter numerical evaluation of the same argument and is labelled as such, not as new mathematics. |

## Base layer

`CGMS/Basic` is copied from the LeanPool project FiniteRamsey (LeanPool commit `04f2b669`), with
declaration names, namespaces and statements unchanged; only module paths are renamed. Colours are
`Bool` (`true` is red) and the Ramsey number is FiniteRamsey's general `SimpleGraph.ramseyNumber`,
used here as `ramseyNumber ![r, s]`. This gives two configurations from one source:

* the standalone repository depends only on Mathlib, as a Mathlib strawman must;
* in LeanPool, `CGMS/Basic` is deleted and `LeanPool.FiniteRamsey` is imported instead, so nothing
  is duplicated inside the pool.

The original translation used a different vocabulary (`TwoColor`, `colorGraph`, a two-argument
`ramseyNumber r s`); it is rewritten to this one during the transplant. Any lemma the proofs need
that FiniteRamsey lacks goes in a CGMS module outside `CGMS/Basic`, so the swap stays mechanical.

## Module layout

The proof is organised as in the Isabelle development, one directory per Isabelle theory. Files are
consolidated: the original translation had 273 files averaging about 110 lines, which is too
fragmented for Mathlib; the target is files of a few hundred to about 1,500 lines, each with one
coherent topic.

```
CGMS.lean                          -- root: imports the whole library
CGMS/Basic/                        -- original: two-colourings, Ramsey numbers, classical bounds
CGMS/Ramsey/                       -- Ramsey-number lemmas the proof needs beyond CGMS/Basic
CGMS/Neighbours.lean               -- Neighbours.thy: neighbourhoods, edge densities
CGMS/Book/Basic.lean               -- Book.thy: books, heights, weights, central vertices
CGMS/BigBlueSteps/BlueBook.lean    -- Big_Blue_Steps.thy: blue books, Lemma 4.1 set-up
CGMS/BigBlueSteps/GoodBook.lean    -- Big_Blue_Steps.thy: Lemma 4.1 (a good blue book exists)
CGMS/Book/Step.lean                -- Book.thy: the step function and state validity
CGMS/Book/Termination.lean         -- Book.thy: step classes, termination, the halted point
CGMS/BigBlueSteps/StepLimit.lean   -- Big_Blue_Steps.thy: the big-blue step limit
CGMS/RedSteps/Basic.lean                    -- Red_Steps.thy: step counts, size thresholds
CGMS/RedSteps/Neighbourhoods.lean           -- Red_Steps.thy: Lemmas 5.7, 5.8, branches of 5.1
CGMS/RedSteps/Lemma.lean                    -- Red_Steps.thy: Lemmas 5.1-5.4
CGMS/BoundingY/StepBounds.lean              -- Bounding_Y.thy: Lemmas 6.4, 6.5 (per step)
CGMS/BoundingY/Lemma.lean                   -- Bounding_Y.thy: Lemmas 6.1-6.3
CGMS/BoundingX/RedBlueSteps.lean            -- Bounding_X.thy: Lemmas 7.2, 7.3
CGMS/BoundingX/DensityBoost.lean            -- Bounding_X.thy: Lemmas 7.4, 7.5, 7.10
CGMS/BoundingX/DegreeRegularisation.lean    -- Bounding_X.thy: Lemmas 7.7, 7.9, 7.11
CGMS/BoundingX/Lemma.lean                   -- Bounding_X.thy: Lemma 7.1 (with 7.6, 7.8, 7.12)
CGMS/Zigzag/Claims.lean                     -- Zigzag.thy: the claims of Lemma 8.1
CGMS/Zigzag/Lemma.lean                      -- Zigzag.thy: Lemmas 8.1, 8.5, 8.6
CGMS/FarFromDiagonal/GoodCliques.lean       -- Far_From_Diagonal.thy: good cliques, restriction
CGMS/FarFromDiagonal/RedStepCount.lean      -- Far_From_Diagonal.thy: Lemmas 9.3, 9.4
CGMS/FarFromDiagonal/HighDensity.lean       -- Far_From_Diagonal.thy: Lemmas 9.2, 9.5, 9.6
CGMS/FarFromDiagonal/Lemma.lean             -- Far_From_Diagonal.thy: Lemma 9.1
CGMS/CloserToDiagonal/Preliminaries.lean    -- Closer_To_Diagonal.thy: set-up of Lemma 10.1
CGMS/CloserToDiagonal/HighDensity.lean      -- Closer_To_Diagonal.thy: Lemma 10.2
CGMS/CloserToDiagonal/Lemma.lean            -- Closer_To_Diagonal.thy: Lemma 10.1
CGMS/FromDiagonal.lean                      -- From_Diagonal.thy: Lemmas 11.2-11.3
CGMS/Main/SizeConditions.lean               -- The_Proof.thy: eventual size conditions, entropy
CGMS/Main/Numerics.lean                     -- The_Proof.thy: numerics for Lemma 11.1
CGMS/Main/BoundingFunctions.lean            -- The_Proof.thy: Lemma 11.1, Section 12 calculus
CGMS/Main/Theorem.lean                      -- The_Proof.thy: Appendix A, Theorem 1.1
CGMS/Main.lean                     -- the headline theorem in standard form
CGMS/Asymptotics.lean              -- limit forms of the headline for the root sequence
CGMS/Sharp.lean                    -- tighter numerics for the same argument: 4 - 1/519
```

Within a theory directory, `Lemma.lean` holds the theory's main result (as Mathlib's
`SimpleGraph/Regularity/Lemma.lean` does for the regularity lemma) and the other files are named
by topic.
Each file of the original translation survives as a named `section` with its own section docstring,
which keeps the provenance of every declaration traceable.

## Public API

The public, stable surface is `CGMS/Main.lean`, in namespace `SimpleGraph`, stated with Mathlib's
vocabulary, `Filter.atTop` and no internal hypotheses:

* `ramseyNumber_le_four_sub_pow` (the headline) and `exists_isNClique_of_four_sub_pow_le` (the
  headline with the Ramsey number unfolded to edge labellings and cliques);
* `limsup_ramseyNumber_root_le` (the limit form);
* `ramseyNumber_le_exp_mul_choose_of_le_tenth` (Lemma 9.1, far from the diagonal, for densities
  `γ₀ ≤ l/(k+l) ≤ 1/10`, eventually in `l`, as in Paulson's `Far_9_1` with `Big_Far_9_1`);
* `ramseyNumber_le_exp_mul_choose_of_le_fifth` (Lemma 10.1, closer to the diagonal, for densities
  `γ₀ ≤ l/(k+l) ≤ 1/5`, as in Paulson's `Closer_10_1` with `Big_Closer_10_1`) and its special case
  `ramseyNumber_le_exp_mul_choose`;
* `ramseyNumber_le_iff_forall_graph`, `ramseyNumber_eq_sInf_graph` (the Ramsey number in textbook
  form, for users with their own definition);
* `ramseyNumber_le_four_sub_pow_paulson` (Paulson's `ε = 0.00134`), and
  `ramseyNumber_le_four_sub_pow_sharp`, `limsup_ramseyNumber_root_le_sharp` (`1/519`, from tighter
  numerics).

Everything in the namespace `CGMS` is the proof itself and carries no stability promise. The
results the paper numbers have descriptive Mathlib-style names (`card_xSeq_halted_ge` for
Lemma 7.1, `ramseyNumber_le_exp_mul_choose_far` for Lemma 9.1), and each docstring starts with the
Isabelle name it translates (**`X_7_1`**), which keeps every step traceable to Paulson's proof.
Helpers used in only one file are `private`. Capitalised term-level names from Isabelle are
lowerCamelCase (`xSeq`, `bigF`, `binEntropyTwo`); `Prop`-valued definitions such as `BigX71` keep
UpperCamelCase.

The numerical hypotheses that the proof passes from lemma to lemma are bundled:
`SizeConditions basis μ η' k` holds the 25 hypotheses of Lemma 11.1, proved for all large `k` by
`eventually_sizeConditions`, and `BookSizeConditions basis k` holds the 11 that Lemmas 9.1 and 10.1
pass unchanged to the lemmas they are assembled from.

Lemmas that mention nothing from this library live in `CGMS/ForMathlib/` as candidates for Mathlib.

The book algorithm (`CGMS.NoCliques`, `CGMS.Book` and their step lemmas) works over any finite
vertex type, in any universe: `NoCliques` bundles `V : Type u` with `Fintype` and `DecidableEq`
instances, `n` is `Fintype.card V`, and restricting to a vertex subset uses the subtype.

## Gates (every module, every commit)

1. Builds on the pinned toolchain with `warningAsError = true`.
2. No `sorry`, `admit`, `axiom`, `native_decide`, `set_option`, `nolint`, `#eval`, `#check`,
   `#print` or broad `import Mathlib`.
3. `#print axioms` of every public theorem lists only `propext`, `Classical.choice`,
   `Quot.sound`.
4. No proof longer than 200 lines; no file longer than 1,500 lines.
5. Every public declaration has a docstring; every file has a module docstring with
   `Main declarations`, `References` and, for ported files, the Isabelle theory and line range.
6. Mathlib naming conventions; `lake exe runLinter CGMS` and `lake exe lint-style` clean.
7. Exact header:

   ```
   /-
   Copyright (c) 2026 Brian Sanders. All rights reserved.
   Released under Apache 2.0 license as described in the file LICENSE.
   Authors: Brian Sanders
   -/
   ```

## Work log

* Done (step 3b): all 41 `set_option` lines removed. The 33 `maxHeartbeats` overrides went once
  the slow proofs were split; the Appendix A power comparisons now use `decide +kernel`, which
  needs neither `maxRecDepth` nor `exponentiation.threshold`. The four proofs over 200 lines
  (`card_redSteps_ge_far`, `ramseyNumber_le_exp_mul_choose_closer`, `card_ySeq_halted_ge_far`, `far_9_2_aux`) were split into private lemmas; the longest
  proof is now 188 lines.
* Done (step 3c, consolidation): the 273 translation files are merged into the layout above,
  under namespace `CGMS`; the pilot `CGMS/Book/Basis` was dropped in favour of the translation's
  own `BookBasis`, to be revisited in the API polish.
* Done (step 3c, linters): the whole library builds with Mathlib's standard linter set and
  `warningAsError = true`. Unused signature hypotheses of public theorems were prefixed with `_`
  rather than deleted, so callers are unaffected; removing them is part of the API polish.
* Done (step 3c, documentation): every module has a docstring with title, Isabelle theory and line
  range, `Main declarations` and `References` (keys in `docs/references.bib`); docstrings no
  longer refer to the files or history of the original translation; every public declaration is documented.
  `lake lint` (runLinter) and `lake exe lint-style CGMS` pass, and CI runs both. The headline is
  `SimpleGraph.ramseyNumber_le_four_sub_pow` in `CGMS/Main.lean`, stated with `∀ᶠ k in atTop`.
* Done (API polish, 2026-11-27): public API in `CGMS/Main.lean` (above); the 19 `_`-prefixed
  unused hypotheses and six that became unused after them removed; the two ad hoc global
  `Nonempty` instances made private; spurious imports added by `lake shake --fix` removed.
* Done (validation): `CGMSTest` (definition audit, API-usage tests, axiom locks) run by `lake test`
  in CI; `scripts/check.sh` runs every gate; see `docs/VALIDATION.md`.
* Done (2026-11-27): Lemma 9.1 unconditional (`CGMS.far91_of`): its size hypotheses are discharged
  uniformly for densities in `[γ₀²/2, 1/5]` with the same eventuality lemmas the main proof uses.
* Done (2026-11-27): the book algorithm generalised from `Fin n` to any finite vertex type; the
  graph lemmas of `CGMS/Neighbours.lean` take `[Fintype V] [DecidableEq V]` only where needed.
* Done (2026-11-27): topic file names (`Lemma.lean` for each theory's main result); the
  `AllEdgesBetween` API reconciled with the dropped pilot `CGMS/Book/Basis` (`AllEdgesBetween.symm`,
  `allEdgesBetween_comm` as an `↔`, `mono_right`/`mono_left` by dot notation, implicit graph).
* Done (2026-11-28, review findings C1–C9): `NoCliques` universe-polymorphic (C8); file-wide
  `@[expose]` replaced by per-definition `@[expose]` (C9: 145 of 177 definitions still need it);
  the `decide +kernel` calls justified in place (C7, about 10 ms each); generic lemmas moved to
  `CGMS/ForMathlib/` and three wrappers replaced by Mathlib lemmas (C5); docstrings that said facts
  were "not formalised" now name the lemmas that prove them (C3); narrated section docstrings cut to
  their first paragraph (C4); size hypotheses bundled into `SizeConditions` and
  `BookSizeConditions` (C1); paper lemmas renamed, single-file helpers made `private` and
  capitalised terms lower-cased (C2); text style and small golfs (C6).
