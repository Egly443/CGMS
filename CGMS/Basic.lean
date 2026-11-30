/-
Copyright (c) 2026 Brian Sanders. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Brian Sanders
-/
module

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

/-!
# Basic Ramsey theory

Two-colourings of complete graphs, monochromatic cliques, the two-colour Ramsey property, the
Ramsey number `SimpleGraph.ramseyNumber`, the Erdős–Szekeres binomial bound and Erdős's
exponential lower bound.

These modules are copied from the LeanPool project FiniteRamsey (LeanPool commit
`04f2b669f8d4f6bfc41a0649cd0f99d6f6be04ec`) with declaration names and statements unchanged, so
that inside LeanPool this layer can be replaced by an import of `LeanPool.FiniteRamsey`. They are
original work, not derived from the Isabelle development.

## Main declarations

* `SimpleGraph.TwoColoring`, `SimpleGraph.RamseyProperty`
* `SimpleGraph.ramseyNumber`, `SimpleGraph.ramseyProperty_iff_ramseyNumber_le`
* `SimpleGraph.ramseyNumber_le_binomialBound`
* `SimpleGraph.two_pow_half_le_ramseyNumber`
-/
