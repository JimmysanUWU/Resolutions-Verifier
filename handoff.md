# Handoff for Claude and Sol 6.2

Read [the evidence table](audit.md) and [the mathematical map](mathematics.md) first. Both use the 6 December IAS release and the source pins in the audit. Reuse the September Formal Conjectures target and Brasca's bridge. The three headline claims need separate evidence.

## Claude — close the best-supported endpoint first

1. Start at the [September reference](https://github.com/google-deepmind/formal-conjectures/blob/e1528c85e79cbeb98f16943eeef9079c068c79e7/FormalConjectures/Wikipedia/ResolutionOfSingularities.lean) and the [December bridge](https://github.com/CBirkbeck/resolutionOfSingularities/blob/a3b7fb2d5c8451b026ddd92aa40477c26adc55db/Verification/FormalConjecturesResolution.lean). Our source comparison already established matching signatures and predicate bodies. Look for a published, pinned two-environment comparator and dependency replay newer than the record in [PR 1](https://github.com/CBirkbeck/resolutionOfSingularities/pull/1). Verify its target name, inputs and artifact before duplicating it.
2. Use a trusted challenge module with the externally specified theorem. The solution module supplies the archive proof through the bridge. Use a fresh comparison theorem name in both environments so the reference's conjectural placeholder cannot satisfy the solution. Compare exported statements and dependencies, allowing only `propext`, `Classical.choice` and `Quot.sound`. The mirror documents a name collision if both definitions of the source target are loaded together. [Upstream integration notes](https://github.com/CBirkbeck/resolutionOfSingularities/blob/a3b7fb2d5c8451b026ddd92aa40477c26adc55db/Comparator/README.md#L54) · [Comparator](https://github.com/leanprover/comparator)
3. For independent machine confirmation, use stock pinned tools and verify source provenance against the IAS files. On a suitable verification host, replay the transitive proof dependencies or check an exported proof using an independently implemented compatible kernel. Focus initially on the perfect-field bridge. Archive the exact input pins, tool versions, invocation, complete output, verified target and evidence for the imports' provenance. An already published reproducible record can supply this evidence. No local build by the project owner is needed.
4. Record the result in one paragraph: classical target, comparator outcome, axiom set, replay outcome and remaining limitations. If any piece is unavailable, say exactly which one and retain the positive evidence already obtained.

**Next formal target.** Prioritize the DVR theorem since its multiplicity-one requirement is independent of ordinary resolution. Write the reference specification from the classical statement before importing source definitions. Compare finite extension and chosen place, agreement on the full generic fibre, and the local étale model. Then do the same for the quasi-excellent statement, especially the geometric regularity of formal fibres, the F-finiteness boundary quantifier and the preserved strict-crossings locus.

For a machine **already holding** the pinned compiled sources, the mirror's first smoke check is:

```sh
lake env lean Verification/FormalConjecturesResolution.lean
```

For the two other endpoints, a small audit file in the same checkout can use the following. The imports and identifiers were checked against source in this pass. We have not executed this snippet.

```lean
import Desingularization.SemistableReductionEveryDiscreteValuationRing

#print Desingularization.StrictLogResolutionTheorem
#print Desingularization.SemistableReduction
#print axioms Desingularization.strictLogResolutionTheorem
#print axioms Desingularization.semistableReductionTheorem
```

The DVR module also imports `Desingularization.Main`. Save actual outputs for each root. An axiom list is a quick first result before the independent comparison and replay. [DVR module](https://github.com/CBirkbeck/resolutionOfSingularities/blob/a3b7fb2d5c8451b026ddd92aa40477c26adc55db/Desingularization/SemistableReductionEveryDiscreteValuationRing.lean)

## Sol — extract one mathematically decisive lemma

**First assignment: why the wild one-variable step terminates.** Read [local uniformization §§4–5](https://www.math.ias.edu/~bhatt/resolutions/res-local-uniformization.pdf#page=14), then the §8 statement of PF and its [Lean assembly](https://github.com/CBirkbeck/resolutionOfSingularities/blob/a3b7fb2d5c8451b026ddd92aa40477c26adc55db/Desingularization/SemistableReduction/ImmediateRadicialExtensions/PolynomialFamilyOfNonAbhyankar.lean#L124). Trace the [actual application of PF to local monomialization](https://github.com/CBirkbeck/resolutionOfSingularities/blob/a3b7fb2d5c8451b026ddd92aa40477c26adc55db/Desingularization/SemistableReduction/ImmediateRadicialExtensions/EmbeddedLocalUniformization.lean). Return:

- The starting valued field, the one-variable presentation and the exact disc defining the integer potential. Specify open versus closed disc and how roots on the boundary are counted.
- One wild step. Work out how the Frobenius multiplicity bound lowers that integer, or identify the precise alternative progress measure if this particular step preserves it.
- The map back to the original function field. The proof permits working in a larger ambient field and changing the smaller presentation field. Explain how its final local ring gives a birational chart for the initial problem.
- Which part follows from the elementary root calculation, which part uses PF, and the first named Lean lemma whose proof still needs a human reconstruction. Record a page, declaration, and source path for each.

**Second assignment: patching.** Start at varieties Def. 5.21 and Thm. 8.4. Give a worked two-region example of property (R). Locate exactly where stable charts establish the conditions labeled P4 and P8, and how the argument preserves the already-controlled region. If following the F-finite proof, use its own chart theorem and follow the changed ground field and thickness hypotheses. [Perfect-field patching](https://www.math.ias.edu/~bhatt/resolutions/res-varieties.pdf#page=54) · [F-finite root](https://github.com/CBirkbeck/resolutionOfSingularities/blob/a3b7fb2d5c8451b026ddd92aa40477c26adc55db/Desingularization/LogResolution/FFiniteResolution/FiniteFrobeniusLogResolution/LogResolutionFiniteFrobenius.lean)

## Subsequent work in order of evidential value

| Question | What would close it |
| --- | --- |
| Does the mixed-characteristic argument genuinely produce a centre on the original base? | Trace the ideal-descent direction in the window proposition through one mixed/tilted chart. Identify the invariant transferred up to powers or integral closure, how it yields a blowup ideal downstairs, and why the strict-crossings and support tests survive. Link both the conditional window lemma and the closed component theorem supplying its hypotheses. [Window](https://github.com/CBirkbeck/resolutionOfSingularities/blob/a3b7fb2d5c8451b026ddd92aa40477c26adc55db/Desingularization/LogResolution/ResolutionOverIntegers/CohenRings/WindowPropositions/WindowProposition.lean) · [Component](https://github.com/CBirkbeck/resolutionOfSingularities/blob/a3b7fb2d5c8451b026ddd92aa40477c26adc55db/Desingularization/LogResolution/ResolutionOverIntegers/LogResolutionOverDedekind/LocalToGlobalLogResolution/MixedCharLogResolution/ComponentLogResolutionMixedChar.lean) |
| How does the DVR proof improve a toroidal model to a semistable model? | Trace the finite base extension, the subdivision giving multiplicity one, and descent of the model to a finite level. Explain where the choice of a single maximal ideal occurs. Check that the whole base-changed generic fibre survives. [Overview §8, Table 7](https://www.math.ias.edu/~bhatt/resolutions/overview.pdf#page=65) |
| Which mathematical innovation survives comparison with the literature? | For each candidate, give the closest prior theorem, the exact extra hypothesis it needed or the weaker conclusion it achieved, and a proof of the new increment or a precise unresolved lemma. Start with PF, stable charts, property (R) and transfer of centres. |
| Are there defects in the explanatory PDFs? | Track them separately with a page, exact claim, Lean declaration and mathematical effect. In the F-finite paper start with §14 and Appendix B's all-degree versus bounded-degree premise for Theorem 1.3. A gap in a rewritten argument requires a separate dependency check before it affects a Lean endpoint. |

A result can be machine-verified and still await a readable derivation or historical comparison. Record each achievement against its own named theorem.
