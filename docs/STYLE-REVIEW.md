# Review against Mathlib reviewer objections

> Several rows below are out of date: the `Fin n` generalisation, the global `Nonempty`
> instances, the naming items and the file names have since been dealt with (see the work log
> in `DESIGN.md`). This file has not been re-checked row by row since 2026-11-26.

Checked 2026-11-26. The checklist was compiled from the review threads of 34 Mathlib PRs that were
closed without merging or sent back to their authors (combinatorics and graph theory, among them
#12773, #20171, #27217, #31243, #33257, #36023, #42066, #42343, #43483), eight Zulip threads
(#graph theory, #PR reviews, "Edge labellings", "Conventions for graph defs", Szemerédi regularity,
Ramsey threads) and Mathlib's style, naming, documentation and review guides. Status:
**pass**, **fixed** (in this review), **golf** (handled in the golf pass), or **deferred** (needs
the API redesign listed in `DESIGN.md`, with the reason).

## Definitions and generality

| # | Objection | Status |
| --- | --- | --- |
| 1 | State definitions at their natural generality | deferred: the book algorithm and `NoCliques` fix the vertex type `Fin n`, as the translation inherited from Isabelle's `{..<n}` |
| 2 | No `Fin n` / finite vertex type unless needed | deferred: 384 occurrences, all through `Book`/`NoCliques`; generalising to a `Fintype V` is the largest API task |
| 3 | Use `Finset`/`Set` directly | pass |
| 4 | Graph-agnostic results without graphs | pass: the numeric and analytic lemmas mention no graphs |
| 5 | No duplicate definitions | pass, with one known case: `CGMS/Basic` duplicates LeanPool `FiniteRamsey` by design, and `SimpleGraph.ramseyNumber` must yield to Mehta's if his reaches Mathlib (`docs/PRIOR-WORK.md`) |
| 6 | Definitions stable under planned refactors | noted: Mathlib's planned `SimpleGraph` support-set refactor would touch `Book`'s use of `labelGraph` |
| 7–9 | Prop-valued relations first; no definitions that merely abbreviate; keep data as data | pass for the public structures; the size-threshold `def`s (`BigX75`, `okFun*`, ...) are project-internal and belong in an `Internal` namespace (deferred) |
| 10 | Basic API before a hard theorem | deferred: this is a research formalisation; the reusable API (books, steps) is not yet separated from the proof |

## Naming

| # | Objection | Status |
| --- | --- | --- |
| 11 | Casing, `of`/`iff` conventions | fixed in part: five `defsWithUnderscore` names renamed; deferred: 51 theorem names start with a capital (`H_ge0`, `Xseq_zero`, `appendixA2`, ...) because the real-valued functions `H`, `FF`, `GG`, `Xseq`, `Bdelta` keep Isabelle's capitalised names, and Mathlib wants lowerCamelCase for such terms. Renaming them is an API change across ~1,000 names, done once in the API polish |
| 12 | Standard names | deferred: lemma names follow Isabelle (`card_redSteps_ge_far`, `card_ySeq_halted_div_ge`); kept for traceability until the API polish |
| 13 | Standard variable names; no LLM-style `h_` names | golf |
| 14 | `s(u, v)` for unordered edges | pass |
| 15 | Notation | pass: no new notation |
| 16 | No oddly named extra lemmas | golf (merge or make `private` one-use helpers) |

## API design

| # | Objection | Status |
| --- | --- | --- |
| 17 | simp normal forms | pass: 25 `@[simp]` lemmas, all evaluation lemmas (`Xseq_zero`, ...) |
| 18 | Reuse existing Mathlib lemmas | fixed: `card_biUnion_le_sum'` replaced by `Finset.card_biUnion_le`; golf continues the search |
| 19 | No unused instance arguments | pass (`runLinter` clean; one unused `[DecidableEq V]` removed earlier) |
| 20 | No dangerous or pointless instances | fixed: the two `DecidableRel P.Red.Adj`/`P.Blue.Adj` instances were `inferInstance` and are removed. Deferred: two global `Nonempty ↥(Set.Icc 0 c)` instances in `Main/Numerics` are used in `Main/Theorem`; replace by `Set.nonempty_Icc_subtype` locally |
| 21 | No bespoke `positivity` extensions | pass: none |
| 22 | Overlapping work | noted: Mehta's Lean 4 port (`docs/PRIOR-WORK.md`) |

## Proof style

| # | Objection | Status |
| --- | --- | --- |
| 23 | Short proofs; use `ring`, `gcongr`, `positivity`, `field_simp` | golf |
| 24 | No non-terminal `simp`, bare `simp_all`, `native_decide` | pass: Mathlib's flexible-tactic linter is clean, no `simp_all`, no `native_decide`. The 16 `decide +kernel` calls check Appendix A integer power comparisons (exponents up to 2,129) that `norm_num` refuses without `set_option exponentiation.threshold`; they are kernel-checked and depend on `propext` only |
| 25 | Dot notation, `open … in` | golf |
| 26 | `fun` not `λ`, `<\|` not `$`, `Type*` | pass (`λ` occurs only in quoted Isabelle) |
| 27 | Private helpers, no `universe`, no `letI` | pass |
| 28 | Comment long proofs, cite the source | pass for sources (every section docstring cites the Isabelle lemma and lines); golf adds step comments to long proofs |
| 29 | No LLM residue | golf. Note: the code was AI-generated with human guidance, as the README says. Reviewers close bulk AI-assisted PRs (#33257, #42343, #43482): any upstreaming must be small, human-reviewed PRs |

## Documentation

| # | Objection | Status |
| --- | --- | --- |
| 30 | Docstrings on definitions and main theorems, ending with a period, not indented | pass |
| 31 | Module docstring structure, `references.bib` | pass |
| 32 | Cross-references and design notes | pass (`DESIGN.md`, `docs/PRIOR-WORK.md`) |
| 33–35 | PR title, description, AI disclosure, commit hygiene | not applicable until a PR; the README already discloses AI generation |

## File organisation, performance, scope

| # | Objection | Status |
| --- | --- | --- |
| 36 | Split large contributions | noted: Mathlib would not take 32,000 lines; see "Upstreaming" below |
| 37 | Generic prerequisites in the right file | deferred: general real-analysis and binomial lemmas sit in project files; they would move to Mathlib's `Analysis`/`Combinatorics` files when upstreamed |
| 38 | File names match contents | deferred: some file names are lemma ranges (`X74To710`) |
| 40 | Minimise imports | fixed: six modules imported all of `Mathlib.Tactic`; replaced by specific tactics, and `lake shake --fix` applied: proof-only imports are now private `import`s and unused imports are gone. `lake shake CGMS` is clean except for `CGMS/Basic`, kept verbatim |
| 41 | No `set_option`, heartbeat raises, costly `grind` | pass |
| 42 | `module` header | pass |
| 43–47 | Use case, Zulip first, refactors in flight, project-local definitions | see below |

## Upstreaming (items 36, 43, 45, R1–R7)

Reviewers expect research formalisations to stay projects (LeanPool is the right home for this
library) and to upstream only general lemmas, in small human-reviewed PRs, with design questions
settled on Zulip first. For CGMS that means: (1) agree the Ramsey-number definition with Mehta's
planned upstreaming before proposing any Ramsey API; (2) extract the general real-analysis and
binomial lemmas into small PRs against the Mathlib files where they belong; (3) generalise the book
algorithm away from `Fin n` before offering it as reusable API. None of this is started; it is the
owner's call.

## Golf (2026-11-26)

The proofs of the translation were shortened from 33,521 to 28,733 lines (about 14%), with
Mathlib lemmas in place of hand proofs, `calc`/`gcongr`/`positivity`/`linear_combination`
finishes, merged duplicate arguments, shorter hypothesis names and machine-style comments removed.
Checks after the golf:

* every pre-existing non-private statement is textually identical to the pre-golf commit
  (`053833d`), and the elaborated type of every pre-existing public declaration is unchanged
  (hash comparison over all 1,221 declarations);
* additions only: `closer101_k_div_ten_lt` (three copies of one arithmetic fact merged) and five
  general helpers in `CGMS/Main/Theorem.lean` (`logb_div_le_of_pow_le`, `le_logb_div_of_pow_le`,
  `neg_le_logb_div_of_pow_le`, `logb_div_le_neg_of_pow_le`, `le_add_of_concaveOn_hasDerivAt`);
  two declarations moved to the file where they are first needed (`far91_n_ulb_gt_3l1m`,
  `ramseyNumber_le_add_choose`);
* strict build, `lake lint`, the axiom check and `lake shake` (outside `CGMS/Basic`) pass.

Not golfed: the `stepper`/`nextState` unfold-and-`split_ifs` boilerplate of the book algorithm and
the large `nlinarith` cores of a few numeric lemmas (`weight_centralVx_ge`, `eventually_x711ineq`), which
want a better API (simp lemmas for `nextState`) rather than local golf.

## References and text style (2026-11-26)

* Every bibliography entry was checked against the zbMATH API: the CGMS paper (zbMATH 8212929,
  DOI 10.4007/annals.2026.203.3.4), Erdős 1947 (Zbl 0032.19203), Erdős–Szekeres 1935
  (Zbl 0012.27010) and Paulson's ITP 2025 paper on the Isabelle development (zbMATH 8249895, DOI
  10.4230/LIPIcs.ITP.2025.18), which is now cited. The two AFP entries are not indexed by zbMATH;
  they are cited by URL. zbMATH's BibTeX endpoint is blocked from this environment, so entries
  were written from the API records.
* Every citation key used in a docstring has an entry and every entry is cited; Mathlib's
  `scripts/lint-bib.sh` (key characters and `bibtool` normalisation) passes.
* `lake exe lint-style` was previously run on the root module only, which checks nothing else. Run
  on all 51 modules it found three `⟺` characters outside Mathlib's Unicode allowlist (now `↔`);
  it now passes, and CI passes every module to it.
