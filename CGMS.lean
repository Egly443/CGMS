/-
Copyright (c) 2026 Brian Sanders. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Brian Sanders
-/
module

public import CGMS.Asymptotics
public import CGMS.Basic
public import CGMS.Basic.ArrowNumber
public import CGMS.Basic.ArrowSemantics
public import CGMS.Basic.BinomialBound
public import CGMS.Basic.MonochromaticClique
public import CGMS.Basic.MulticolorRamsey
public import CGMS.Basic.MulticolorRamseyUnconditional
public import CGMS.Basic.RamseyExistence
public import CGMS.Basic.RamseyLowerBound
public import CGMS.Basic.RamseyLowerBoundAsymptotic
public import CGMS.Basic.RamseyNumber
public import CGMS.Basic.RamseyProperty
public import CGMS.Basic.RamseyTheorem
public import CGMS.BigBlueSteps.BlueBook
public import CGMS.BigBlueSteps.GoodBook
public import CGMS.BigBlueSteps.StepLimit
public import CGMS.Book.Basic
public import CGMS.Book.Step
public import CGMS.Book.Termination
public import CGMS.BoundingX.DegreeRegularisation
public import CGMS.BoundingX.DensityBoost
public import CGMS.BoundingX.Lemma
public import CGMS.BoundingX.RedBlueSteps
public import CGMS.BoundingY.Lemma
public import CGMS.BoundingY.StepBounds
public import CGMS.CloserToDiagonal.HighDensity
public import CGMS.CloserToDiagonal.Lemma
public import CGMS.CloserToDiagonal.Preliminaries
public import CGMS.FarFromDiagonal.GoodCliques
public import CGMS.FarFromDiagonal.HighDensity
public import CGMS.FarFromDiagonal.Lemma
public import CGMS.FarFromDiagonal.RedStepCount
public import CGMS.ForMathlib.Analysis
public import CGMS.ForMathlib.Combinatorics
public import CGMS.ForMathlib.SimpleGraph
public import CGMS.FromDiagonal
public import CGMS.Main
public import CGMS.Main.BoundingFunctions
public import CGMS.Main.Numerics
public import CGMS.Main.SizeConditions
public import CGMS.Main.Theorem
public import CGMS.Neighbours
public import CGMS.Ramsey.BiasedFirstMoment
public import CGMS.Ramsey.BiasedLowerBound
public import CGMS.Ramsey.Bounds
public import CGMS.Ramsey.LowerBound
public import CGMS.Ramsey.Pullback
public import CGMS.RedSteps.Basic
public import CGMS.RedSteps.Lemma
public import CGMS.RedSteps.Neighbourhoods
public import CGMS.Sharp
public import CGMS.Zigzag.Claims
public import CGMS.Zigzag.Lemma

/-!
# An exponential improvement for diagonal Ramsey

This library formalises the theorem of Campos, Griffiths, Morris and Sahasrabudhe that the diagonal
Ramsey number satisfies `R(k, k) ≤ (4 - ε)^k` for some `ε > 0` and all large `k`, following
L. C. Paulson's Isabelle/HOL development in the Archive of Formal Proofs.

This root module imports the whole library. The public, stable interface is `CGMS.Main`
(namespace `SimpleGraph`): the headline `SimpleGraph.ramseyNumber_le_four_sub_pow`, its unfolded
and limit forms, Lemmas 9.1 and 10.1, Paulson's constant `ε = 0.00134`, and the constant
`4 - 1/519` from a tighter numerical evaluation of the same argument.
Everything in the namespace `CGMS` is the proof itself and carries no stability promise.

## References

* [M. Campos, S. Griffiths, R. Morris and J. Sahasrabudhe, *An exponential improvement for
  diagonal Ramsey*][campos2023]
* [L. C. Paulson, *An Exponential Improvement for Diagonal Ramsey*, Archive of Formal Proofs,
  2024][paulson2024]
* [L. C. Paulson, *Formalising new mathematics in Isabelle: diagonal Ramsey*, ITP 2025][paulson2025]
-/
