/-
Copyright (c) 2026 Brian Sanders. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Brian Sanders
-/
module

import CGMS

/-!
# Tests: the Ramsey number is the textbook Ramsey number

The headline theorem is only as meaningful as the definition of `SimpleGraph.ramseyNumber` it
is stated with. This file defines the Ramsey number from scratch, in the textbook way and with
nothing but Mathlib's `SimpleGraph`, complements and cliques:

  `R(r, s)` is the least `N` such that every graph on `N` vertices has an `r`-clique or an
  independent set (a clique of the complement) of size `s`,

and proves that the library's `ramseyNumber ![r, s]` equals it for all `r` and `s`. The headline
is then restated with the textbook definition, so a reader can check the statement without
reading any of the library's definitions. Small values and the classical bounds are checked too.
-/

open Filter SimpleGraph

namespace CGMSTest

/-- The textbook Ramsey number `R(r, s)`: the least `N` such that every simple graph on `N`
vertices has a clique of size `r` or an independent set of size `s`. -/
noncomputable def textbookRamsey (r s : ℕ) : ℕ :=
  sInf {N | ∀ G : SimpleGraph (Fin N), (∃ t, G.IsNClique r t) ∨ (∃ t, Gᶜ.IsNClique s t)}

/-- **Definition audit.** The library's Ramsey number is the textbook Ramsey number, defined
independently above. -/
theorem ramseyNumber_eq_textbookRamsey (r s : ℕ) : ramseyNumber ![r, s] = textbookRamsey r s :=
  ramseyNumber_eq_sInf_graph r s

/-- **The headline with the textbook definition.** For all sufficiently large `k`, every graph on
at least `(4 - 1/2000)^k` vertices has a clique or an independent set of size `k`. -/
theorem textbook_headline : ∀ᶠ k in atTop, (textbookRamsey k k : ℝ) ≤ (4 - 1 / 2000) ^ k := by
  filter_upwards [ramseyNumber_le_four_sub_pow] with k hk
  rwa [← ramseyNumber_eq_textbookRamsey]

/-! ### Sanity checks of the definition -/

example (s : ℕ) (hs : 1 ≤ s) : ramseyNumber ![1, s] = 1 := ramseyNumber_one_left hs
example (s : ℕ) (hs : 1 ≤ s) : ramseyNumber ![2, s] = s := ramseyNumber_two_left hs
example (r s : ℕ) : ramseyNumber ![r, s] = ramseyNumber ![s, r] := ramseyNumber_comm r s
example (k : ℕ) : k ≤ ramseyNumber ![k, k] := le_ramseyNumber_self k
example (k : ℕ) (hk : 3 ≤ k) : 2 ^ (k / 2) ≤ ramseyNumber ![k, k] :=
  two_pow_half_le_ramseyNumber hk
example (r s : ℕ) : ramseyNumber ![r, s] ≤ ramseyBinomialBound r s :=
  ramseyNumber_le_binomialBound r s

end CGMSTest
