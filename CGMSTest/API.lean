/-
Copyright (c) 2026 Brian Sanders. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Brian Sanders
-/
module

import CGMS

/-!
# Tests: the public API in downstream use

Each test uses only `import CGMS` and the public declarations of `CGMS.Main`, as a downstream
user would, and derives a consequence a researcher would want. If a refactor changes a public
statement in a way that breaks these uses, this file stops compiling.
-/

open Filter SimpleGraph

namespace CGMSTest

/-- The headline beats the Erdős–Szekeres base: eventually `R(k, k) < 4 ^ k`. -/
example : ∀ᶠ k in atTop, (ramseyNumber ![k, k] : ℝ) < 4 ^ k := by
  filter_upwards [ramseyNumber_le_four_sub_pow, eventually_gt_atTop 0] with k hk hk0
  exact hk.trans_lt (pow_lt_pow_left₀ (by norm_num) (by norm_num) hk0.ne')

/-- Any weaker base follows: eventually `R(k, k) ≤ 3.9995 ^ k`. -/
example : ∀ᶠ k in atTop, (ramseyNumber ![k, k] : ℝ) ≤ 3.9995 ^ k := by
  filter_upwards [ramseyNumber_le_four_sub_pow] with k hk
  exact hk.trans (pow_le_pow_left₀ (by norm_num) (by norm_num) k)

/-- The sharp constant implies the paper's constant. -/
example : ∀ᶠ k in atTop, (ramseyNumber ![k, k] : ℝ) ≤ (4 - 1 / 2000) ^ k := by
  filter_upwards [ramseyNumber_le_four_sub_pow_sharp] with k hk
  exact hk.trans (pow_le_pow_left₀ (by norm_num) (by norm_num) k)

/-- Non-vacuity: the upper bound is consistent with the classical lower bound
`2 ^ (k / 2) ≤ R(k, k)`, so both bounds constrain the same, finite, growing quantity. -/
example : ∀ᶠ k in atTop,
    (2 : ℝ) ^ (k / 2) ≤ ramseyNumber ![k, k] ∧ (ramseyNumber ![k, k] : ℝ) ≤ (4 - 1 / 2000) ^ k := by
  filter_upwards [ramseyNumber_le_four_sub_pow, eventually_ge_atTop 3] with k hk hk3
  exact ⟨by exact_mod_cast two_pow_half_le_ramseyNumber hk3, hk⟩

/-- The unfolded form, used directly: for large `k`, every two-colouring of the edges of `K_N`
with `N = ⌈3.9999 ^ k⌉₊` has a monochromatic `k`-clique. -/
example : ∀ᶠ k in atTop, ∀ C : TopEdgeLabeling (Fin ⌈(3.9999 : ℝ) ^ k⌉₊) (Fin 2),
    ∃ c s, (C.labelGraph c).IsNClique k s := by
  filter_upwards [exists_isNClique_of_four_sub_pow_le] with k hk C
  refine hk _ ?_ C
  exact (pow_le_pow_left₀ (by norm_num) (by norm_num) k).trans (Nat.le_ceil _)

/-- The limit form gives a bound strictly below `4`. -/
example : limsup (fun k : ℕ ↦ (ramseyNumber ![k, k] : ℝ) ^ ((k : ℝ)⁻¹)) atTop < 4 :=
  limsup_ramseyNumber_root_le.trans_lt (by norm_num)

/-- Off-diagonal use: for large `k` and `l = k / 5`, Lemma 10.1 applies. -/
example : ∀ᶠ k : ℕ in atTop,
    (ramseyNumber ![k, k / 5] : ℝ) ≤
      Real.exp (-(((k / 5 : ℕ) : ℝ) / ((k : ℝ) + (k / 5 : ℕ)) / 40) * k + 3) *
        ((k + k / 5).choose (k / 5) : ℝ) := by
  filter_upwards [ramseyNumber_le_exp_mul_choose, eventually_ge_atTop 1000] with k hk hk1000
  refine hk (k / 5) ?_ (by omega)
  have h5 : ((k : ℝ) - 4) / 5 ≤ ((k / 5 : ℕ) : ℝ) := by
    have := Nat.lt_div_mul_add (a := k) (b := 5) (by norm_num)
    rw [div_le_iff₀ (by norm_num)]
    have : (k : ℝ) ≤ ((k / 5 : ℕ) : ℝ) * 5 + 4 := by exact_mod_cast (by omega : k ≤ k / 5 * 5 + 4)
    linarith
  have hk' : (1000 : ℝ) ≤ k := by exact_mod_cast hk1000
  linarith

/-- Far-from-diagonal use: Lemma 9.1 at `k = 20 l`, where `γ = 1/21`. -/
example : ∀ᶠ l : ℕ in atTop,
    (ramseyNumber ![20 * l, l] : ℝ) ≤
      Real.exp (-((l : ℝ) / (((20 * l : ℕ) : ℝ) + l) / 20) * (20 * l : ℕ) + 1) *
        ((20 * l + l).choose l : ℝ) := by
  filter_upwards [ramseyNumber_le_exp_mul_choose_of_le_tenth (γ₀ := 1 / 21) (by norm_num),
    eventually_gt_atTop 0] with l hl hl0
  have hγ : (l : ℝ) / (((20 * l : ℕ) : ℝ) + l) = 1 / 21 := by
    have : (0 : ℝ) < l := by exact_mod_cast hl0
    push_cast; field_simp; ring
  exact hl (20 * l) hγ.ge (by rw [hγ]; norm_num)

end CGMSTest
