# Resolutions Verifier

First-pass review of the anonymous Lean development on resolution of singularities and semistable reduction posted by Bhargav Bhatt and János Kollár on 6 December 2026. Review snapshot dated 7 December 2026.

**Verdict.** The case for resolution of varieties over perfect fields of positive characteristic is strong. A separate formalization of the conjecture predates the announcement, and a short public proof connects the submitted theorem to that target. We checked the two source texts against each other. The bridge author reports a successful compilation and only the three standard Lean axioms. This review did not rerun Lean. For quasi-excellent schemes and semistable reduction over a discrete valuation ring, we inspected the statements and their closing proof terms. Each still needs its own independent comparison and replay.

| Start here | What it establishes |
| --- | --- |
| [Evidence and statement checks](audit.md) | Exact claims, source pins, comparison with Formal Conjectures, two independent mathematical cross-checks, and outstanding evidence |
| [Mathematical route through the five PDFs](mathematics.md) | Which papers depend on which inputs, the candidate new ideas, missing expositions, and where the prose departs from the code |
| [Work orders for Claude and Sol](handoff.md) | Two bounded first assignments, evidence required to close each claim, and a route to a short human proof account |

The five PDFs are expositions from a common source. The IAS hosts attest to compilation and describe a quick look at the reports. Their announcement attributes LLM authorship to the expositions only. [IAS announcement and downloads](https://www.math.ias.edu/~bhatt/resolutions/)

The source import is frozen at [f9d0f3e](https://github.com/CBirkbeck/resolutionOfSingularities/tree/f9d0f3ea45aac15c4ff1b89bf742a005a3d52b92). The later [comparison snapshot](https://github.com/CBirkbeck/resolutionOfSingularities/tree/a3b7fb2d5c8451b026ddd92aa40477c26adc55db) adds independent review material. This repository contains our review and points to the original artifacts.
