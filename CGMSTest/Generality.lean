/-
Copyright (c) 2026 Brian Sanders. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Brian Sanders
-/
module

import CGMS

/-!
# Tests: the book algorithm works over any finite vertex type

The book algorithm's structures `CGMS.NoCliques` and `CGMS.Book` bundle an arbitrary finite
vertex type `V` (with decidable equality) rather than `Fin n`. These tests build a `NoCliques`
from a colouring of an arbitrary finite type, instantiate it on a concrete type that is not of
the form `Fin n` (`Bool`), and restrict it to a vertex subset, whose vertex type is the subtype.
-/

open SimpleGraph

namespace CGMSTest

/-- A `NoCliques` from a colouring of any finite vertex type with no red `k`-clique and no blue
`l`-clique. -/
def noCliquesOf {V : Type} [Fintype V] [DecidableEq V] (C : TwoColoring V) (k l : ℕ)
    (hlk : l ≤ k) (hr : ¬ HasRedClique C k) (hb : ¬ HasBlueClique C l) : CGMS.NoCliques where
  V := V
  C := C
  k := k
  l := l
  l_le_k := hlk
  noRedClique := hr
  noBlueClique := hb

/-- Its vertex count is the cardinality of the vertex type. -/
example {V : Type} [Fintype V] [DecidableEq V] (C : TwoColoring V) (k l : ℕ) (hlk : l ≤ k)
    (hr : ¬ HasRedClique C k) (hb : ¬ HasBlueClique C l) :
    (noCliquesOf C k l hlk hr hb).n = Fintype.card V := rfl

/-- A concrete instance on the vertex type `Bool`: any colouring of the two vertices has no
monochromatic triangle. -/
def boolNoCliques (C : TwoColoring Bool) : CGMS.NoCliques :=
  noCliquesOf C 3 3 le_rfl
    (not_hasMonochromaticClique_of_card_lt C (by simp))
    (not_hasMonochromaticClique_of_card_lt C (by simp))

example (C : TwoColoring Bool) : (boolNoCliques C).n = 2 := rfl

/-- Restricting to a vertex subset gives a `NoCliques` on the subtype, with as many vertices as
the subset. -/
example (P : CGMS.NoCliques) (U : Finset P.V) : (P.restrict U).n = U.card := by simp

/-- The Ramsey bridge of the book algorithm applies to any finite vertex type. -/
example {V : Type} (C : TwoColoring V) (X : Finset V) (m l : ℕ)
    (hX : ramseyNumber ![m, l] ≤ X.card) :
    ∃ K : Finset V, K ⊆ X ∧
      (CGMS.SizeClique (EdgeLabeling.labelGraph C true) m K ∨
        CGMS.SizeClique (EdgeLabeling.labelGraph C false) l K) :=
  CGMS.exists_clique_subset_of_ramseyNumber_le C hX

end CGMSTest
