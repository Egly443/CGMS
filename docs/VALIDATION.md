# Validation and testing

What can go wrong with a formal proof library, and how each risk is checked. Run everything with

```sh
scripts/check.sh            # build, tests, linters, bibliography, text gates
scripts/check.sh --replay   # also re-check every proof with Lean's kernel (slow)
scripts/check.sh --leanpool # also compare CGMS/Basic with a fresh LeanPool clone
```

CI (`.github/workflows/build.yml`) runs the build, `lake test`, `lake lint` and the text-style
linter on every push.

## 1. Is the theorem true? (trust base)

A Lean proof can only be wrong if one of four things is wrong. Each has a check.

| Risk | Check | Where |
| --- | --- | --- |
| The statement says something other than intended | The headline is restated with a Ramsey number defined from scratch in textbook terms (graphs, complements, `IsNClique`), and the library's `ramseyNumber ![r, s]` is **proved equal** to it for all `r, s` | `CGMSTest/Definition.lean` (`ramseyNumber_eq_textbookRamsey`, `textbook_headline`) |
| The proof uses an unproved assumption (`sorry`, a custom `axiom`, `native_decide`) | `#print axioms` of every public theorem is locked with `#guard_msgs` to `[propext, Classical.choice, Quot.sound]`; a mutated expectation was checked to fail `lake test` | `CGMSTest/Axioms.lean` |
| The elaborator accepted something the kernel would not | Every module is replayed through the kernel with `leanchecker` from its compiled `.olean`; `CGMS.Main` is replayed with `--fresh`, re-checking it together with everything it imports, Mathlib included | `scripts/check.sh --replay` |
| Lean or Mathlib itself is unsound | Not checkable here; the usual trust in Lean's kernel and Mathlib | — |

Note what is **not** in the trust base: the internal definitions of the proof (`Book`, `bigF`, `bigG`,
the size thresholds). However they are defined, they cannot make the headline false, because the
headline's statement mentions only `ramseyNumber`, real numbers and `Filter.atTop`. Whether they
match Paulson's definitions matters for traceability, not for correctness.

## 2. Is it useful? (downstream use)

| Claim | Check |
| --- | --- |
| The public API is usable without knowing the internals | `CGMSTest/API.lean` derives, from `import CGMS` alone: `R(k, k) < 4^k` eventually; `R(k, k) ≤ 3.9995^k`; the sharp constant implies the paper's; a monochromatic `k`-clique in every 2-colouring of `K_N` for `N = ⌈3.9999^k⌉`; `limsup R(k, k)^(1/k) < 4`; Lemma 10.1 at `l = k/5`; Lemma 9.1 at `k = 20l` |
| The bounds are not vacuous | The same file proves `2^(k/2) ≤ R(k, k) ≤ (4 - 1/2000)^k` eventually: the upper bound constrains a quantity that is known to grow; `CGMSTest/Definition.lean` checks `R(1, s) = 1`, `R(2, s) = s`, symmetry, `k ≤ R(k, k)` and the Erdős–Szekeres bound |
| The book algorithm is not tied to `Fin n` | `CGMSTest/Generality.lean` builds a `NoCliques` from a colouring of an arbitrary finite type, instantiates it on `Bool`, restricts it to a subset (vertex type: the subtype) and applies the Ramsey bridge over a general type |
| The port proves what Paulson's development states | `CGMSTest/Isabelle.lean` restates Paulson's exported theorems (`Main_1_1`, `Far_9_1`, `Closer_10_1`, and `RN_commute`, `RN_le_choose`, `RN_le_choose_strong`, `RN_le_power4`, `RN_le_argpower`, `RN_times_lower`, `RN_lower_self`, `RN_lower`, `RN_lower_nodiag`, `RN_lower_off_diag`, Isabelle's convention `RN 0 l = 0`) and proves each from `import CGMS`. No AFP entry uses either development, so these statements are their whole public interface |
| Another project can depend on the library | A separate Lake project with `require cgms from path` built and proved its own corollary from the public API (checked 2026-11-27; only a hint suggesting the module system for the consumer) |
| Public statements stay stable | The API tests stop compiling if a public statement changes; during the golf, the elaborated type of every public declaration was compared before and after (`docs/STYLE-REVIEW.md`) |

## 3. Does it work as designed? (design claims in `DESIGN.md`)

| Design claim | Check |
| --- | --- |
| Builds on the pinned toolchain with Mathlib's standard linters and warnings as errors | `lake build` (strict options in `lakefile.toml`) |
| No `sorry`, `axiom`, `native_decide`, `set_option`, `nolint`, `#`-commands, `import Mathlib` | text gate in `scripts/check.sh`; a deliberately injected `sorry` was caught |
| Exact copyright header on every file | text gate; a deliberately altered header was caught |
| Proofs ≤ 200 lines, files ≤ 1,500 lines | text gate |
| Mathlib's declaration and text-style linters, bibliography normalisation | `lake lint`, `lake exe lint-style` (every module), `lint-bib.sh` |
| `CGMS/Basic` is a verbatim copy of LeanPool `FiniteRamsey`, so the LeanPool configuration is an exact module rename | `scripts/check-leanpool-sync.sh`: all 12 files identical to LeanPool commit `6ccbb9b3` (2026-11-26) up to the module path |

## Results (2026-11-27)

All gates of `scripts/check.sh` pass. Kernel replay: every module whose name is not a prefix of
another module replays cleanly with `leanchecker`; the `--fresh` replay of `CGMS.Main`, which
re-checks it and everything it imports (Mathlib included), passed three times: on the API polish
(460 s), after Lemma 9.1 was made unconditional (451 s) and after the book algorithm was
generalised from `Fin n` (458 s); and again after the file renames (440 s) and the quality
assurance changes (440 s). The modules not imported by `CGMS.Main` (`CGMS.Ramsey.LowerBound`, the
tests) replay cleanly one by one.

## Limits

* An **independent human review** of the statement and definitions is still the gold standard
  (the definition audit above makes it short: one definition and one theorem statement).
* `leanchecker` checks each module given by name *and every module having that name as a prefix*
  in one process, and crashes (segmentation fault) when that is many modules; hence the
  per-module replay plus the `--fresh` replay of `CGMS.Main`.
* The Zulip archive used for the prior-work check stops on 28 February 2026.
