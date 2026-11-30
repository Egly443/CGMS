/-
Copyright (c) 2026 Brian Sanders. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Brian Sanders
-/
module

import CGMS

/-!
# Tests: Paulson's exported theorems, restated and proved from the library

Each test restates a theorem exported by L. C. Paulson's Archive of Formal Proofs entries
*An Exponential Improvement for Diagonal Ramsey* (`Diagonal_Ramsey`) and *Ramsey Number Bounds*
(`Ramsey_Bounds`) as literally as Lean allows, and proves it from `import CGMS`. The Isabelle
statement is quoted in each docstring (`RN` is Isabelle's Ramsey number, `ramseyNumber ![k, l]`
here; `∀∞ k` is `∀ᶠ k in atTop`; Isabelle's "Big" size conditions hold for all large parameters,
which is how the Lean statements are phrased). No AFP entry uses either development, so these
statements are the development's whole public interface.
-/

open Filter SimpleGraph

namespace CGMSTest.Isabelle

/-- Isabelle's convention `RN 0 l = 0`. -/
theorem ramseyNumber_zero_left (l : ℕ) : ramseyNumber ![0, l] = 0 := by
  refine Nat.le_zero.1 ((exists_isNClique_iff_ramseyNumber_le (n := ![0, l]) (N := 0)).1 ?_)
  exact fun _ ↦ ⟨0, ∅, by simp⟩

/-- `Main_1_1`: `obtains ε::real where "ε>0" "∀∞k. RN k k ≤ (4-ε)^k"`, with the witness
`ε = 0.00134` that Paulson's proof uses. -/
theorem main_1_1 : ∃ ε : ℝ, 0 < ε ∧ ∀ᶠ k in atTop, (ramseyNumber ![k, k] : ℝ) ≤ (4 - ε) ^ k :=
  ⟨0.00134, by norm_num, ramseyNumber_le_four_sub_pow_paulson⟩

/-- `Far_9_1` with `Big_Far_9_1`: `γ ≡ l/(k+l)`, `δ ≡ γ/20`, `γ ≤ 1/10` ⟹
`RN k l ≤ exp (-δ*k + 1) * (k+l choose l)`, for all large `l`, with `γ` bounded below. -/
theorem far_9_1 {γ₀ : ℝ} (hγ₀ : 0 < γ₀) :
    ∀ᶠ l : ℕ in atTop, ∀ k : ℕ,
      let γ : ℝ := l / (k + l); let δ : ℝ := γ / 20
      γ₀ ≤ γ → γ ≤ 1 / 10 → (ramseyNumber ![k, l] : ℝ) ≤ Real.exp (-δ * k + 1) * (k + l).choose l :=
  ramseyNumber_le_exp_mul_choose_of_le_tenth hγ₀

/-- `Closer_10_1` with `Big_Closer_10_1`: `γ ≡ l/(k+l)`, `δ ≡ γ/40`, `γ ≤ 1/5` ⟹
`RN k l ≤ exp (-δ*k + 3) * (k+l choose l)`, for all large `l`, with `γ` bounded below. -/
theorem closer_10_1 {γ₀ : ℝ} (hγ₀ : 0 < γ₀) :
    ∀ᶠ l : ℕ in atTop, ∀ k : ℕ,
      let γ : ℝ := l / (k + l); let δ : ℝ := γ / 40
      γ₀ ≤ γ → γ ≤ 1 / 5 → (ramseyNumber ![k, l] : ℝ) ≤ Real.exp (-δ * k + 3) * (k + l).choose l :=
  ramseyNumber_le_exp_mul_choose_of_le_fifth hγ₀

/-- `RN_commute`: `RN m n = RN n m`. -/
theorem rn_commute (m n : ℕ) : ramseyNumber ![m, n] = ramseyNumber ![n, m] := ramseyNumber_comm m n

/-- `RN_le_choose_strong`: `RN k l ≤ (k + l - 2) choose (k - 1)`. -/
theorem rn_le_choose_strong (k l : ℕ) : ramseyNumber ![k, l] ≤ (k + l - 2).choose (k - 1) :=
  ramseyNumber_le_binomialBound k l

/-- `RN_le_choose`: `RN k l ≤ (k+l choose k)`. -/
theorem rn_le_choose (k l : ℕ) : ramseyNumber ![k, l] ≤ (k + l).choose k := by
  rcases Nat.eq_zero_or_pos k with rfl | hk
  · simp [ramseyNumber_zero_left]
  refine (rn_le_choose_strong k l).trans ?_
  obtain ⟨j, rfl⟩ : ∃ j, k = j + 1 := ⟨k - 1, by omega⟩
  calc (j + 1 + l - 2).choose (j + 1 - 1) ≤ (j + l).choose j :=
        Nat.choose_le_choose _ (by omega)
    _ ≤ (j + 1 + l).choose (j + 1) := by
        rw [show j + 1 + l = (j + l) + 1 by omega, Nat.choose_succ_succ]; omega

/-- `RN_le_power4`: `RN i i ≤ 4 ^ (i-1)`. -/
theorem rn_le_power4 (i : ℕ) : ramseyNumber ![i, i] ≤ 4 ^ (i - 1) := by
  refine (rn_le_choose_strong i i).trans ?_
  calc (i + i - 2).choose (i - 1) ≤ 2 ^ (i + i - 2) := Nat.choose_le_two_pow _ _
    _ = 4 ^ (i - 1) := by
        rw [show i + i - 2 = 2 * (i - 1) by omega, pow_mul]; norm_num

/-- `RN_le_argpower`: `RN i j ≤ j ^ (i-1)`. -/
theorem rn_le_argpower (i j : ℕ) : ramseyNumber ![i, j] ≤ j ^ (i - 1) := by
  rcases Nat.eq_zero_or_pos i with rfl | hi
  · simp [ramseyNumber_zero_left]
  rcases Nat.eq_zero_or_pos j with rfl | hj
  · simp [ramseyNumber_comm i 0, ramseyNumber_zero_left]
  rw [ramseyNumber_comm]
  exact ramseyNumber_le_pow_pred hj hi

/-- `RN_times_lower`: `RN (Suc m) (Suc n) > m*n`. -/
theorem rn_times_lower (m n : ℕ) : m * n < ramseyNumber ![m + 1, n + 1] := by
  simpa using mul_lt_ramseyNumber (r := m + 1) (s := n + 1) (by omega) (by omega)

/-- `RN_lower_self`: `k ≥ 3 ⟹ RN k k > k`. -/
theorem rn_lower_self {k : ℕ} (hk : 3 ≤ k) : k < ramseyNumber ![k, k] := by
  have h := mul_lt_ramseyNumber (r := k) (s := k) (by omega) (by omega)
  have : k ≤ (k - 1) * (k - 1) := by
    obtain ⟨j, rfl⟩ : ∃ j, k = j + 3 := ⟨k - 3, by omega⟩
    simp only [show j + 3 - 1 = j + 2 by omega]; nlinarith
  omega

/-- `RN_lower`: `k ≥ 3 ⟹ RN k k > 2 powr (k/2)`. -/
theorem rn_lower {k : ℕ} (hk : 3 ≤ k) : (2 : ℝ) ^ ((k : ℝ) / 2) < ramseyNumber ![k, k] :=
  two_rpow_half_lt_ramseyNumber hk

/-- `RN_lower_nodiag`: `k ≥ 3 ⟹ l ≥ k ⟹ RN k l > 2 powr (k/2)`. -/
theorem rn_lower_nodiag {k l : ℕ} (hk : 3 ≤ k) (hkl : k ≤ l) :
    (2 : ℝ) ^ ((k : ℝ) / 2) < ramseyNumber ![k, l] :=
  two_rpow_half_lt_ramseyNumber_of_le hk hkl

/-- `RN_lower_off_diag`: `s ≥ 3 ⟹ t ≥ 3 ⟹ RN s t > exp ((s - 1) * (t - 1) / (2*(s+t)))`. -/
theorem rn_lower_off_diag {s t : ℕ} (hs : 3 ≤ s) (ht : 3 ≤ t) :
    Real.exp (((s : ℝ) - 1) * ((t : ℝ) - 1) / (2 * ((s : ℝ) + t))) < ramseyNumber ![s, t] :=
  exp_lt_ramseyNumber hs ht

/-- Consistency of the two sides: the CGMS upper bound and Erdős's lower bound together give
`2^(k/2) < R(k, k) ≤ (4 - 1/2000)^k` for all large `k`. -/
example : ∀ᶠ k : ℕ in atTop,
    (2 : ℝ) ^ ((k : ℝ) / 2) < ramseyNumber ![k, k] ∧
      (ramseyNumber ![k, k] : ℝ) ≤ (4 - 1 / 2000) ^ k := by
  filter_upwards [ramseyNumber_le_four_sub_pow, eventually_ge_atTop 3] with k hk hk3
  exact ⟨rn_lower hk3, hk⟩

end CGMSTest.Isabelle
