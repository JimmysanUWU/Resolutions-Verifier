# Claude — first pass (7 Dec 2026)

Scope: the five PDFs (all 467 pages skimmed, with the overview, the local-uniformization paper's Section 8 and the statement sections read closely), a static audit of all 4,534,001 lines of Lean, and an audit of the top-level statements against Mathlib and Formal Conjectures. **I did not compile anything.** The sandbox has 2 cores and 7 GB of RAM, and the IAS build took several days.

## Bottom line

| Claim | Evidence now | My estimate | What moves it to ~certain |
| --- | --- | --- | --- |
| Resolution of varieties over perfect fields of char. p (`Desingularization.resolutionOverPerfectField`) is proved in Lean as stated | Statement uses only Mathlib vocabulary and matches an independent Formal Conjectures (FC) target that predates the announcement. The source has no escape hatches (§2). IAS reports that it compiles; the mirror maintainer reports compilation and only the three standard axioms | ~95% | Independent rebuild, `#print axioms`, kernel replay by lean4checker plus one non-Lean-4-kernel checker (nanoda or lean4lean), comparator run against FC |
| The rest of the top layer (`Statements.lean`: quasi-excellent schemes, base rings ℤ, O_K, W(k), ℤ_p, semistable reduction over every DVR) | `Statements.lean` imports only Mathlib (687 lines). Its definitions read correctly to me (§3b). Closing theorems in `Main.lean` are typed by these named Props | ~85–90% | The same replay, plus an expert line-by-line audit of `Statements.lean`, plus non-vacuity tests (§6, Tier 3) |
| The PDFs are a correct human proof | They are conditional expositions. The deep inputs PF, SC, PFF, SCF and the mixed-characteristic component theorem have no human proof anywhere in the posted material (§4) | n/a | Distillation (§6, Tier 4) |

Mathematically, the correctness question reduces to the trust chain. Positive-characteristic resolution is widely expected to be true; the question is only whether this is a proof of it.

## 1. Provenance (verified)

- IAS download links sit behind a Cloudflare bot challenge, and I did not bypass it. I worked from the mirror `CBirkbeck/resolutionOfSingularities` at `a3b7fb2`, which vendors the eight original tarballs in `imports/`.
- The SHA-256 of each vendored tarball matches `source-archives.json`.
- Unpacking the tarballs into a clean directory gives a tree byte-identical (`diff -rq`) to the mirror's source tree, apart from the mirror's added review files (`Comparator/`, `Verification/`, `tools/`, `.github/`, `README.md`, `source-archives.json`).
- Contents: 38,409 `.lean` files, 4,534,001 lines, plus `lakefile.toml`, `lake-manifest.json` and `lean-toolchain`. **No `.olean` build products are shipped**, so verification means building from source.
- **Open link:** nobody has yet hashed a direct IAS download against `source-archives.json` independently of the mirror. That takes Jimmy five minutes in a normal browser.

## 2. Trust base (static; reproducible with `claude/static_audit.sh`)

- Toolchain: `leanprover/lean4:v4.33.1` (official).
- Mathlib: `0df444a…` = upstream tag `refs/tags/v4.33.1` ("chore: bump toolchain to v4.33.1", 21 Aug 2026). It is a release tag, not a master commit, which is normal for patch releases.
- `lakefile.toml`: plain library declarations only. No `moreLeanArgs`, plugins, dynlibs, `extern_lib` or precompiled modules.
- Count of 0 across all 38,409 files for: `sorry`, `admit`, `axiom`, `opaque`, `native_decide`, `implemented_by`, `@[extern`, `unsafe`, `ofReduceBool`, `trustCompiler`, `skipKernelTC`, `run_cmd`, `run_elab`, `initialize`, `addDecl`, `Environment`, `elab`, `macro`, `syntax`, `macro_rules`, `notation`, `import Lean`, `open Lean`, `Lean.`, `Meta.`, `partial def`, `csimp`.
- Imports: only Mathlib, Batteries (`Batteries.Tactic.Alias`) and the project's own libraries.
- `set_option` uses are heartbeats, linters, `autoImplicit` and `backward.isDefEq.respectTransparency`. All of these are elaborator-side, so the kernel still checks everything.

**Consequence.** The code contains no metaprogramming whatsoever, so nothing at the source level can add an unchecked declaration. If it compiles under the official toolchain, the kernel has accepted every declaration. The residual risks are a Lean kernel soundness bug, against which independent checkers are the guard (the Lean 4 kernel's record is not spotless, per the Lean4Lean paper), and statement fidelity.

## 3. Statement audit

### 3a. Perfect fields: closed at the statement level

- `Desingularization.ResolutionOverPerfectField` (`Desingularization/ResolutionOverPerfectFields.lean`) **imports only Mathlib**.
  - Hypotheses: X integral, separated, locally of finite type and quasi-compact over a perfect field k with `CharP k p`.
  - Conclusion: there are W integral with every stalk an `IsRegularLocalRing`, a proper π : W → X, and a nonempty open U with π an isomorphism over U and U equal to the regular locus.
- `IsRegularLocalRing` is Mathlib's: Noetherian local with `spanFinrank (maximalIdeal) = ringKrullDim` (Stacks 00KU).
- The proof `Desingularization.resolutionOverPerfectField` (`…/LocalRefinement/ResolutionOverPerfectFields.lean`) is typed by that Prop, and `exists_resolution` restates it verbatim.
- **Independent target:** FC's `AlgebraicGeometry.resolution_of_singularities` and `Scheme.HasResolution`.
  - The file exists at FC commit `b6939a3` (last commit before 2026-11-01) and is absent at `735aee0` (before 2026-08-01).
  - The theorem and `HasResolution` are textually unchanged from `b6939a3` to `e1528c8` (6 Dec).
  - `Scheme.BirationalOver` is Mathlib's (`Mathlib/AlgebraicGeometry/Birational/Birational.lean`).
  - So the target was written more than a month before the announcement, by people outside the project.
- **Bridge:** `Verification/FormalConjecturesResolution.lean` (about 60 lines, read in full).
  - It restates `HasResolution` verbatim, which I checked against FC.
  - It derives smoothness from regular stalks over a perfect field via the project lemma `formallySmooth_localization_of_regular`, which is inside the kernel-checked development, and birationality from the isomorphism over a dense open.
  - The mirror README reports a successful compile and `#print axioms` = {`propext`, `Classical.choice`, `Quot.sound`}. **I have not reproduced that.**

### 3b. Top layer: `Desingularization/Statements.lean` (imports only Mathlib)

My reading of each definition, as the expert audit should do it:

- `IsEffectiveCartier`: locally on affines, generated by one nonzerodivisor. ✓
- `IsBlowup π I`: `I.comap π` is effective Cartier, plus the universal property against all `g : T ⟶ X` with `I.comap g` effective Cartier (unique factorization). ✓ Standard universal property, with no finiteness condition on I.
- `IsRegularSystemOfParameters`: generates the maximal ideal and has length equal to the Krull dimension. ✓
- `IsStrictNormalCrossingsAt D y`: the stalk is regular, and there are an affine U ∋ y and fᵢ ∈ Γ(U) whose germs form a regular system of parameters at y, with `D(U) = (∏_{i∈J} fᵢ)` on U. ✓ Zariski-local strict normal crossings. *Expert check:* the product condition is imposed on all of U, not just the stalk, which is stronger and fine.
- `IsQuasiExcellentRing`: Noetherian; for every prime P, A_P → completion is flat with geometrically regular fibres, tested on finitely generated K/κ(P); and J-2 for every finite-type algebra in the same universe. ✓ Grothendieck's definition (EGA IV 7.8.2), without universal catenarity.
- `HasFFiniteResidueFieldAt`: Frobenius of κ(x) is finite whenever `CharP κ(x) p`; vacuous in characteristic 0. ✓
- `IsStrictLogResolution B J π`: support of J ⊆ B; π is the blowup of J and proper; W is regular; the reduced preimage of B is snc; J is principal (by a nonzerodivisor) at snc points of B; the snc locus of B is an open over which π is an isomorphism. ✓
- `StrictLogResolutionTheorem` (Theorem A), `ResolutionOver R`, `LogResolutionOver R`: all hypotheses are Mathlib notions (`IsNoetherian`, `IsReduced`, `IsSeparated`, `LocallyOfFiniteType`, `QuasiCompact`). ✓
- `IsRegularSemistable`: W regular, and at each point every uniformizer of the base stalk is a unit times ∏_{i∈I} zᵢ, with z a regular system of parameters and I ≠ ∅ (so the special fibre is reduced snc). `SemistableReduction O` covers every DVR O, flat, separated, finite type, smooth generic fibre, base-changed to O' = (O_E)_M. ✓
- `Main.lean` types every closing theorem by these Props (`strictLogResolutionTheorem : StrictLogResolutionTheorem`, and so on). The overview's warning about `theorem t : type_of% (P) := P` applies only deeper down.

Not yet audited: the statement files of `LargeCharacteristic`, `Foliation`, `ResolutionCharZero` and `Together`.

## 4. What the posted PDFs actually prove

| PDF | Series label | Status as stated in the PDF itself |
| --- | --- | --- |
| `res-varieties` (158 pp) | Part 1a | Proves resolution, principalization and embedded resolution over perfect fields **assuming LU and SC**. SC is "not reproduced or reviewed"; its own estimate for a written proof is over 100 pp |
| `res-local-uniformization` (52 pp) | Part 1b | Proves LU (local monomialization of every real valuation) **assuming PF**. PF is "not given in this paper"; human proof estimated at 175–275 pp |
| `res-quasi-excellent` (36 pp) | Part 2a | Local-to-global for Theorem A, **assuming** Part 2b, Part 2c and a char-0 input derived from Temkin "whose match… remains to be confirmed" (the Lean has its own char-0 development) |
| `res-F-finite` (116 pp) | Part 2b | F-finite fields, **assuming PFF and SCF** |
| — | Part 2c (mixed characteristic) | **Not posted.** Only overview §6 describes it |
| `overview` (105 pp) | — | Map of all 13 sections, statements and Lean names. LLM-written; Lean is the authority |

Where the deep inputs live in Lean (line counts):

- PF: `SemistableReduction/ImmediateRadicialExtensions/`, about 31k lines (contains `hasPolynomialFamily_of_notAbhyankar` and `strong_embedded_local_uniformization`).
- SC: `SemistableReduction/StableCharts/`, about 63k lines.
- F-finite engine: `LogResolution/FFiniteResolution/`, about 323k lines.
- Mixed characteristic: `LogResolution/ResolutionOverIntegers/CohenRings/` about 363k lines, `UntiltBalls/` about 20k.
- Overall: Desingularization 3.61M lines (SemistableReduction 1.42M, LogResolution 1.70M), Foliation 470k, LargeCharacteristic 288k, ResolutionCharZero 145k.

I spot-checked eleven Lean names cited in the PDFs (all found). `IsometryExtends`, which the Part 1b paper calls an "input", is a Prop that is **proved** (`isometryExtends : IsometryExtends`), not assumed.

## 5. Novelty (my reading; my literature knowledge runs to mid-2026)

The **frame is classical**: Zariski's programme (local uniformization, then patching), real seminorms on Thuillier's space, Kato log regularity, Abhyankar's inequality, Kaplansky and Kuhlmann defect theory, Temkin-style nonarchimedean methods, KKMS and Knudsen–Mumford–Waterman for semistable reduction, and Włodarczyk's cobordisms for weak factorization. The char-0 parts and the local-to-global Noetherian induction are standard.

What looks **genuinely new**, if the code matches the expositions:

1. **PF (approximate additive flows).** A valuation of positive corank with bounded derivations carries an approximately iterative Hasse–Schmidt derivation at a critical radius that no single function attains. So defect is always witnessed by an approximate additive symmetry. The proof descends through "power-series models", deck groups (Artin–Schreier quotients) and *Tits' wound unipotent groups* in a valued-field setting, plus Ax–Sen–Tate. The link between wound groups and defect is the most original idea I saw.
2. **The one-variable step.** The measure of progress is the number of zeros, on the Berkovich line, in the largest disc around the generator that avoids the base field. In the defect case Frobenius replaces the missing Galois barycentre and the count drops by a factor of p.
3. **Patching without a Zariski–Riemann space.** Property (R) for "frames" (torus action, boundary, chain of formal flows) on the compact normalized link, with induction on the number of ℚ-independent values bounded by Abhyankar's inequality. This attacks Zariski's patching obstruction directly, and the output is a single blowup.
4. **Stable charts over Hahn fields κ((t^ℝ))** compatible with finitely many formal group actions (SC).
5. **Mixed characteristic by explicit tilting.** Teichmüller charts instead of perfectoid algebras, a "window proposition" at fixed p-adic precision, and a Schwarz lemma on balls of untilts.
6. **Large characteristic** (separate library). A uniform p₀(d), doubly exponential in d and independent of multiplicity, via gauged weighted centres minimized over translations. This is surprising.
7. **Downstream results**, each major in its own right: semistable reduction over *every* DVR with no excellence hypothesis, weak factorization in char p, functorial resolution in char p and over ℤ, and reduction of foliations of any rank in char 0.

There are rival 2026 claims with different methods, e.g. arXiv 2608.20066 ("Frobenius–Hasse towers and exceptional-history descent"). None is relied on here, and they are worth comparing only after verification.

## 6. Most efficient route to "absolute" verification

**Tier 0. Provenance (Jimmy, 5 min).** Download the 8 tarballs from IAS in a normal browser, run `shasum -a 256`, and compare with `source-archives.json`.

**Tier 1. Static trust base.** Done (§2). Rerun on any new snapshot with `claude/static_audit.sh`.

**Tier 2. Kernel (needs a large machine; days).** This is the only step that certifies anything; everything else is statement work.

1. Clean build: `lake exe cache get` for Mathlib only, then build the targets. Budget for large disk: per the mirror README, `.setup.json` files are about 8 MB each (cleanup script provided).
2. `#print axioms` on every closing theorem in `Main.lean`, `SemistableReductionEveryDiscreteValuationRing.lean`, the three single-file libraries and the four side libraries. Expected set: {`propext`, `Classical.choice`, `Quot.sound`}.
3. Kernel replay of the import closures of the targets. Use `lean4checker --fresh`, plus at least one checker that does not share the Lean 4 kernel's code: nanoda (Rust) via `lean4export`, or lean4lean. Restricting to `resolutionOverPerfectField`'s closure (about 6k modules) gives the headline result first.
4. Lean FRO `comparator` end-to-end against the FC target, as already templated in the mirror's `Comparator/README.md`.

The cheapest way to get this done is probably to ask Birkbeck and Brasca for their build logs and `#print axioms` output, and to ask Lean FRO or a lab with compute for the independent-kernel replay.

**Tier 3. Statement fidelity (one expert day).**

- An expert line-by-line pass on `Statements.lean` (687 lines, Mathlib only). §3b is a first pass.
- Non-vacuity tests in Lean, cheap once Mathlib's cache is present (I can run these here):
  - the blowup of the origin in 𝔸² satisfies `IsBlowup`;
  - the node xy = 0 in 𝔸² is snc at the origin, while y² = x²(x+1) is not;
  - the cone x² + y² = z² is in `singularLocus`;
  - a concrete singular surface over 𝔽_p satisfies all hypotheses of `StrictLogResolutionTheorem`.
- Independent FC-style restatements (by a third party) for resolution over ℤ and semistable reduction, each followed by a comparator run.

**Tier 4. Distillation (weeks; where the AIs add the most).** Priority is "new and unexplained in prose": **PF**, then **SC**, then **mixed char (Part 2c)**, then **PFF/SCF**. Method:

1. Extract the declaration-level dependency DAG under each root.
2. Read the top ~50 statements.
3. Assign one input per agent to write a human proof, with Lean names cross-referenced.

## 7. Split (aligned with Astra's `handoff.md`)

- **Claude:** the formal endpoint in `handoff.md`, starting with the perfect-field comparator and replay record. Then the reference specifications for the DVR and quasi-excellent statements, written from the classical statements before importing source definitions. Alongside: the side-library statement audits and the non-vacuity tests (Tier 3).
- **Sol 6.2:** as in `handoff.md` (the wild one-variable step, then patching).
- **Jimmy:** Tier 0 hashes; ideally contact the mirror maintainers about build logs.

### Status of handoff item 1 (checked 7 Dec 2026, 12:07 UTC)

No published comparator run or dependency replay is newer than the mirror's PR #1. Mirror `main` is still `a3b7fb2`. Its other branches, `simplify` (`9056dfb`) and `original-release` (`32627f6`), are older (6 Dec, 23:39 UTC) and differ from `main` only in review files and tooling, not in proof sources. So the comparator run and the independent replay still need a host with the compiled sources; I can't build them here (§6, Tier 2).

### Update (7 Dec 2026, 20:11 UTC): mirror changes since `a3b7fb2`

**Mirror `main` is now `621033a`** (PR #3, Brasca, merged 17:06 UTC): a port to Lean and Mathlib **v4.36.0**.

- Pins: toolchain `leanprover/lean4:v4.36.0`; Mathlib `fc4f59e` = upstream `refs/tags/v4.36.0`.
- Scope: 3,726 files modified and 6 added (+8,693 / −6,220 lines). `Desingularization/Statements.lean`, `ResolutionOverPerfectFields.lean`, `Main.lean` and `Verification/FormalConjecturesResolution.lean` are **unchanged**.
- Static audit of every added `.lean` line:
  - The only `sorry`s are the two placeholders in `Comparator/Challenge.lean`, which is how the comparator works.
  - The only metaprogramming is three notation macros in the new `Desingularization/MathlibCompat/PolynomialCoefficients.lean`, which map `Polynomial.coeff` and `MvPolynomial.coeff` to the renamed Mathlib functions. 982 proof files import that shim; no statement, comparator or bridge file does.
- New `comparator.json`: challenge `Comparator.Challenge`, solution `Comparator.Solution`. Permitted axioms are only `propext`, `Quot.sound` and `Classical.choice`. Two targets:
  - `AlgebraicGeometry.resolution_of_singularities`, the FC perfect-field statement;
  - **new:** `AlgebraicGeometry.resolution_of_singularities_over_integers`. For X integral, separated and of finite type over `Spec ℤ`, it asks for `X.HasRegularResolution`: an integral Y and a proper f : Y → X with all stalks `IsRegularLocalRing`, birational over X.
- `Comparator/Statements.lean` imports **only Mathlib** and copies `HasResolution` from FC `e1528c8`. `Solution.lean` derives the ℤ target from `Desingularization.resolutionInt` plus a blowup integrality lemma.
- **No comparator output is published.** The comparator README gives run instructions only.

**New branch `pr2-field-resolution` (`a3c6235`, author "√2")**: still on the original v4.33.1 pins. It deletes the 32,045 files (about 3.8M lines) that the headline theorems and `Verification/` don't import transitively, leaving 6,366 `.lean` files. Its only other changes are to `Desingularization.lean`, `lakefile.toml` and `README.md`.

**Consequences for Tier 2.**

- The v4.36.0 tree is a derivative: about 3.7k proof files were edited. A comparator pass there certifies the port, which is strong evidence but not literally the IAS release.
- The cleanest record for the release itself is the comparator plus a replay on the original v4.33.1 sources. The prune branch is a good, smaller scope for that, because it only deletes files; check its import closure against `Comparator.Solution`'s.
- Ideally both runs, with the same two targets.

## Cross-check with Astra's `audit.md` (`bee7ca1`)

- Consistent: the source pins; the FC target dating (I find it absent before 1 Aug and present before 1 Nov 2026, unchanged to 6 Dec); the bridge's two inputs; the readings of `IsBlowup` and of the snc condition.
- Checked and agreed: the x²y = π test. At the generic point of x = 0 the local ring is a DVR with parameter x, and π = x²·(unit), so π is not a unit times a product of distinct regular parameters. `IsRegularSemistable` therefore rejects it.
- Not confirmable from here: the reported compile and axiom output.
