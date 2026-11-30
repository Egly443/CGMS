# CGMS

An exponential improvement for diagonal Ramsey numbers, formalised in Lean 4 with Mathlib.

> The proofs are a translation of Lawrence C. Paulson's Isabelle/HOL formalisation in the
> [Archive of Formal Proofs](https://isa-afp.org/entries/Diagonal_Ramsey.html), released here
> under Apache-2.0 with his permission; see [Licence](#licence).

## The theorem

Campos, Griffiths, Morris and Sahasrabudhe proved that there is `ε > 0` such that the diagonal
Ramsey number satisfies `R(k, k) ≤ (4 - ε)^k` for all sufficiently large `k`. This was the first
improvement of the exponential base `4` of the Erdős–Szekeres bound.

The paper states the theorem with an unspecified `ε > 0` (and mentions `ε = 2^(-10)` and
`ε = 2^(-7)` for its two proofs). Paulson's Isabelle development proves it with `ε = 0.00134`. The
headline of this library uses the round constant `ε = 1/2000`:

```lean
theorem SimpleGraph.ramseyNumber_le_four_sub_pow :
    ∀ᶠ k in atTop, (ramseyNumber ![k, k] : ℝ) ≤ (4 - 1 / 2000) ^ k
```

It is proved in `CGMS/Main.lean` and depends only on the standard axioms (`propext`,
`Classical.choice`, `Quot.sound`). `SimpleGraph.ramseyNumber_le_four_sub_pow_paulson` states
Paulson's constant exactly, and `CGMS/Sharp.lean` evaluates the final numerical steps of the same
argument more tightly to get `4 - 1/519`. Neither is new mathematics: Gupta, Ndiaye, Norin and Wei
have since optimised the method to `R(k, k) ≤ 3.8^(k+o(k))`.

The off-diagonal results ("far from" and "closer to" the diagonal) and the book algorithm are
exposed as reusable API, not only as steps towards the headline theorem.

## Provenance

* **Mathematics:** M. Campos, S. Griffiths, R. Morris and J. Sahasrabudhe, *An exponential
  improvement for diagonal Ramsey*, Annals of Mathematics **203** (2026), no. 3, 869–932;
  [arXiv:2303.09521](https://arxiv.org/abs/2303.09521).
* **Formal source:** L. C. Paulson, *An Exponential Improvement for Diagonal Ramsey*, Archive of
  Formal Proofs, September 2024, <https://isa-afp.org/entries/Diagonal_Ramsey.html>. The Lean
  proofs follow this Isabelle development theory by theory; each module's documentation names the
  Isabelle theory it translates. Lemmas of the classical bounds come from Paulson's companion
  entry *Ramsey Number Bounds*, Archive of Formal Proofs, August 2024,
  <https://isa-afp.org/entries/Ramsey_Bounds.html>.
* **Prior formalisations:** Bhavik Mehta formalised the theorem first, in Lean 3 (announced
  November 2023), and is porting it to Lean 4 (`b-mehta/ExponentialRamsey`, in progress). Mathlib's
  edge labellings, on which this library builds, come from that work. This library is an
  independent translation of Paulson's Isabelle proof; see [docs/PRIOR-WORK.md](docs/PRIOR-WORK.md).
* **Original material:** the base layer (`CGMS.Basic`: two-colourings, Ramsey numbers, the
  Erdős–Szekeres and Erdős bounds) and any module marked as such are original work, not
  derived from the Isabelle development.

The Lean code was AI-generated with human guidance.

## Citation

See [CITATION.cff](CITATION.cff). Please also cite the paper of Campos, Griffiths, Morris and
Sahasrabudhe and Paulson's Isabelle/HOL formalisation, from which this library is translated.

## Licence

Apache License 2.0 (see [LICENSE](LICENSE)). The original version of these proofs is
Lawrence C. Paulson's Isabelle/HOL formalisation in the Archive of Formal Proofs, distributed under
a BSD licence. Paulson has given permission for this Lean 4 version to be published on condition
that he and the Archive of Formal Proofs are credited for the original version; his permission,
the attribution and the verbatim AFP licence are recorded in [NOTICE](NOTICE). Neither Paulson nor
the Archive of Formal Proofs endorses this work.

## Building

```sh
lake exe cache get
lake build
```

Pinned to Lean `v4.36.0` and Mathlib `v4.36.0`, matching LeanPool.

## Testing

```sh
lake test             # definition audit, downstream-use tests, axiom locks (CGMSTest/)
scripts/check.sh      # every quality gate; add --replay for a kernel replay
```

`CGMSTest/Definition.lean` proves that the library's Ramsey number equals a from-scratch
textbook definition, so the headline can be checked without reading the library's definitions.
See [docs/VALIDATION.md](docs/VALIDATION.md) for what each check establishes.

## Using it

Add to your `lakefile.toml`:

```toml
[[require]]
name = "cgms"
git = "https://github.com/Egly443/CGMS"
rev = "main"
```

and `import CGMS`. The public API is `CGMS/Main.lean` (namespace `SimpleGraph`). The `rev` line is
needed: without it Lake looks for a `master` branch, which this repository does not have. Use the
same Lean toolchain (`v4.36.0`). The library uses Lean's module system, so Lake suggests starting
importing files with `module`; plain files work too.

## Design

See [DESIGN.md](DESIGN.md) for the module layout, naming and the quality gates every file meets.
