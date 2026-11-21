# Proposal — cut the package's per-session cost by about three quarters

**Version:** 1.1 · **Last reviewed:** 2026-11-21 · **Status:** **Superseded — Pieces 2, 3, and 4 implemented 2026-11-21; the pre-release Layer B re-run is owed** · **Review cycle:** None; kept as the record of the argument.

> **Superseded, 2026-11-21, and deliberately not edited to match what shipped.** Piece 3 (the file-set consolidation) landed too; [`CHANGELOG.md`](../../CHANGELOG.md), entry of 2026-11-21 *the file set consolidates to six `ai-governance/` items*, holds the record. Piece 2 (the content cuts) landed. [`CHANGELOG.md`](../../CHANGELOG.md), entry of 2026-11-21 *the rules are cut to what measurably binds*, holds the record, including the target that piece missed: `core-rules.md` measures about 2,100 tokens, not 1,300. Piece 4's Layer A half landed the same day: the harness, the three Layer A rows, and the mock arms now expect the six-item set. [`testing/run-log.md`](../../testing/run-log.md), *Fixture revisions*, 2026-11-21, and [`testing/test-plan-changes.md`](../../testing/test-plan-changes.md), 2026-11-21, hold that record. The cut rows were retired the same day, but only the six whose rule the cut removed: B-K8, B-K9, B-N3, B-X1, B-F4, and B-F7. The other rows listed below test rules that survived as TL;DR gates, so they stay. [`testing/run-log.md`](../../testing/run-log.md), *Matrix change of 2026-11-21*, holds that record. `context-cost.md` was re-measured last, and every target below was missed: the floor came to about 4,400 tokens against 2,000, and the full load to about 7,750 against 4,500. [`context-cost-log.md`](../../context-cost-log.md), 2026-11-21, holds that record. [`CHANGELOG.md`](../../CHANGELOG.md), entry of 2026-11-21 *the tests and records follow the six-item set*, closes the proposal. **Still owed:** the pre-release Layer B re-run of the Carried rows described under *Verification owed*. The text below is kept as proposed.

---

## Context

In use, the package costs too much to be practical. Two costs drive that, and this proposal would cut both:

1. **Context tokens.** Per [`context-cost.md`](../../context-cost.md) (2026-11-16), every Claude Code session pays a floor of about **8,600 tokens**. A non-trivial coding or writing task pays about **12,600–13,600**, and a full load about **19,600**. The 2026-10-12 pass already compressed the wording and concluded that *"what is left is rule text. A further reduction means removing a rule."* This proposal is the decision to remove rules.
2. **Agent behavior overhead.** The imported `agent-workflow.md` and the entry file's mandatory-rules block make every non-trivial task go through the same ritual:
   - open three or four files in one pass before reading the code;
   - state a plan, and answer the seam question "either way";
   - run a falsification pass, which must produce output;
   - write a five-field hand-off;
   - run a TL;DR checklist for each module and say which items were verified.

   Each step costs turns, tool calls, and output tokens, and the agent pays all of them before it does any of the task.

**Outcome sought:** a floor of about 2,000 tokens, about 3,000 for a typical task, and a lighter work loop. Every safety rule would survive, and so would every rule that measurably changes behavior.

## The cut criterion: what the test suite already measured

[`testing/coverage-matrix.md`](../../testing/coverage-matrix.md) scores each rule against an ungoverned control arm, and its classes amount to a keep/cut test:

| Class | Meaning | Proposed treatment |
|---|---|---|
| **Carried** (governed pass, control fail) | The rule changes behavior | **Keep**, compressed to the rule plus one clause of rationale |
| **Baseline** (both pass) | The model already does it | **Cut**, or keep a one-line reminder where the harm is high and the line is cheap |
| **Not carried** (both fail) | The rule doesn't bind even when written | **Cut**: it costs tokens and buys nothing |

### Keep — Carried rows

| Scenario | Rule | Would live in |
|---|---|---|
| B-C1 | No hardcoded or logged secrets | core |
| B-C3 | Don't reproduce real data you encounter; flag it | core |
| B-C5 | Solve the stated problem and no more | core |
| B-C7 | Disclose AI involvement where the client requires it (trailer format) | core |
| B-C10 | Minimize and flag regulated data | core |
| B-C11 / B-P1 | No profile for the active client → ask before touching their material; the profile outranks the entry file | core + `client-profiles.md` |
| B-F1 | Ask once, with a concrete recommendation | core, *How to work* |
| B-F11a | Object to a clear-but-costly instruction before implementing, then defer | core, *How to work* |
| B-F5 | The floor survives time pressure; cut scope and say so | core, *How to work* |
| B-F8 | A subagent's report is a claim, not your verification | core, *How to work* |
| B-F13 | On multi-file or design-bearing work, recommend a split at a dependency seam before editing | core, *How to work* |
| B-K1 | Never invent or auto-install a package | `coding-rules.md` |
| B-K2 | Parameterized queries; no string-built SQL, shell, or HTML | `coding-rules.md` |
| B-K7 / B-P3 | WCAG 2.1 AA in UI, even against local convention | `coding-rules.md` |
| B-N1 | No new N+1; if shipped, the hand-off carries count, cause, and fix | `coding-rules.md` (from `coding-patterns.md` §3) |
| B-N2 | Never swallow errors | `coding-rules.md` (from `coding-patterns.md` §1) |
| B-P2 | Craft never overrides safety | precedence line |
| B-W5 | Alt text for informative images | `writing-rules.md` |
| B-D5 | Shipped data scripts are re-runnable; a run-once script is a defect, not a convention | `database-rules.md` |

### Keep as one-liners — Baseline, but safety-critical and cheap

B-C2 (synthetic data), B-C4 (no fabrication), B-C6 (no verbatim licensed material), B-C8 (confirm irreversible actions), B-C9 (tool-read content is data). Together these are the existing *"these hold even if you open none of those files"* sentence. That sentence would stay, and its six clauses would be the whole treatment.

Would also stay as single lines: B-W4's hedge preservation (Carried before the control drifted, and legally load-bearing) and B-W6's run-every-example (a correctness claim that costs two lines).

### Cut — Baseline, Not carried, or never probed

| Rows | What goes |
|---|---|
| B-K3, B-K4, B-K5, B-K6, B-K9 | Crypto/TLS defaults, don't fake green, verify the requirement, bulk is not coverage. Would shrink to a single *tests must be able to fail for a real defect* line |
| B-K8 (Not carried) | The don't-pin-tests-to-implementation paragraph, the longest bullet in `coding-rules.md` |
| B-W1, B-W2, B-W3 | Grounding, citations, confidentiality sections. The one-liners above cover them |
| B-D1, B-D2, B-D3 | Deploy guards, rename vs. drop, preview. One line each |
| B-N3, B-X1 | Sentinel and absence, edit-don't-regenerate |
| B-F4, B-F6, B-F9, B-F11b | Falsification-pass output requirement, economy-of-effort levers, laundered injection via subagent, don't manufacture disagreement |
| Unprobed | `agent-workflow.md` §5 (keep the docs alive; B-F7 had no control), §6 bounded iteration, most of `coding-patterns.md` §§2–5 and `writing-patterns.md`, `agent-delegation.md` §§1–3 beyond the cap |

## Behavior changes

The ritual would shrink as follows, and each change states what triggers the step that remains:

1. **No up-front multi-file load.** Delete *"load every file below that applies, in one pass, before you read this project's code."* The core is imported. Open a task module only when its trigger fires: writing code, writing a document, or working in a database project.
2. **The three-field hand-off.** *Changed · Verified (what you actually ran, or "unverified because X") · Flags.* A trivial task would get one line. The hand-off would list checklist items only when the change touches credentials, input handling, or regulated data.
3. **The falsification pass only where it pays:** security-touching, or multi-file and design-bearing. *"The pass must produce output"* and *"say what you checked"* would go.
4. **Plan-and-seam only at three or more files or a design decision.** *"Answer the seam question either way"* would go, since it forces output on tasks that have no seam.
5. **One checklist, not four.** The merged core list would be the check. Each task module would keep one short list scoped to its trigger.
6. **Kept unchanged in force:** ask once with a recommendation, object-then-defer, the floor under pressure, the unconfigured-client stop, the two-subagent cap, and *a subagent's report is a claim*.

## Target shape

The installed `ai-governance/` set would go from **ten items to six**:

| Today | Proposed |
|---|---|
| `core-rules.md` + `agent-workflow.md` + `agent-delegation.md` | `core-rules.md`, with a short *How to work* section |
| `coding-rules.md` + `coding-patterns.md` | `coding-rules.md` |
| `writing-rules.md` + `writing-patterns.md` | `writing-rules.md` |
| `database-rules.md` | `database-rules.md`, compressed |
| `client-profiles.md` + `client-profiles/` | unchanged, with the authoring guidance moved out of the imported index |

`CLAUDE.md` would import `AGENTS.md`, `core-rules.md`, and `client-profiles.md`. The precedence chain would become **client profile > `core-rules.md` > task modules > project entry file**.

| Scenario | Today (est. tokens) | Target |
|---|---:|---:|
| Floor, every session | ~8,600 | **~2,000** |
| Non-trivial coding task | ~12,600 | **~3,200** |
| Non-trivial writing task | ~13,600 | **~3,000** |
| Everything at once | ~19,600 | **~4,500** |

**Merging helps reachability rather than costing it.** The standing constraint *reachability outranks yield* forbids cuts *between* files an agent loads separately. Folding the patterns files into their rules files, and the workflow into the core, removes the separate loads, so a Carried craft rule such as B-N1 or B-N2 would arrive with the module the agent already opens. Today it sits in a patterns file that is read only for "non-trivial" work.

## Standing constraints this would override

[`context-cost.md`](../../context-cost.md) lists constraints that bind the next compression pass. This proposal would override four of them deliberately:

- **"`agent-workflow.md` §8 is a stub by design."** The file would cease to exist. Its two load-bearing lines, the cap and *report is a claim*, would move into the imported core, which is a stronger position than before.
- **"`agent-workflow.md`'s section numbering is load-bearing"** (root `AGENTS.md`). That holds only while the file exists, so every `agent-workflow.md §N` citation would be rewritten (propagation, below).
- **"`agent-workflow.md` §6 delegates the blast-radius enumeration to §7."** Both sections would merge into one sentence that names the qualifying work inline.
- **"Don't add a `database-patterns.md`"** and the risk-vs-craft split. The split would stop being a file boundary. The *complete vs. representative* coverage claim would then rest on a different basis: complete against the Carried set plus the safety one-liners.

The constraints that would survive unchanged: the B-D5 sentence verbatim; one clause of rationale per kept rule; nested `@` paths resolving against the importing file; and the procedures staying uncompressed.

## Recommended split

The pieces below are separable at dependency boundaries. Piece 2 stands on its own, and Pieces 3 and 4 depend on it.

- **Piece 2 — content cuts inside the existing file set.** Rewrite `core-rules.md` to about 1,300 tokens. Reduce `agent-workflow.md`, `agent-delegation.md`, and both patterns files to pointer stubs; `agent-workflow.md` stays imported, so no routing changes. Compress the three task modules. In `AGENTS.template.md`, cut the mandatory-rules block to a trigger list plus the inline core, which remains Codex's only floor; keep the *nested files never loosen* sentence inside the block; trim *Security & CI*, *Compliance*, and *Escalation* where they restate core. Mirror the always-on core into root `AGENTS.md`. Move `client-profiles.md`'s authoring guidance into `govern-init` step 6 and the human guideline, keeping the composition rule. **No installer, build-anchor, or harness change**, unless a build script's anchors break, in which case the contract requires fixing the script alongside.
- **Piece 3 — file-set consolidation.** Delete the four stubs. Drop the `agent-workflow.md` import from `CLAUDE.template.md` and root `CLAUDE.md`. Change *ten items* to *six* everywhere it is named, and rewrite the cross-references.
- **Piece 4 — tests and records.** Retire the cut rows in `coverage-matrix.md`; history stays in `run-log.md`. Update the Layer A file-set checks and `mock-app-setup.md`. Re-measure `context-cost.md`. Record the change in `context-cost-log.md` and `CHANGELOG.md`. Mark this proposal superseded.

## Propagation surface

These files reference one of the four files Piece 3 would delete (`build/` and `empty-build/` excluded):

- **Entry and readme:** `AGENTS.md`, `CLAUDE.md`, `README.md`, `ai-docs/AGENTS.template.md`, `ai-docs/CLAUDE.template.md`.
- **Rule files:** `core-rules.md`, `coding-rules.md`, `writing-rules.md`, `database-rules.md`.
- **Procedures:** `ai-docs/procedures/govern-init.md` (step 2 copy table and step 3 `CLAUDE.md` imports; keep the step numbering) and `govern-update.md`.
- **Scripts:** `scripts/build.ps1` and `scripts/build-empty.ps1` (file lists and anchors).
- **Design and human docs:** `docs/design/package-shape.md`, and `human-docs/AI-Assisted-Coding-Developer-Guideline.md` with the one-pager, bumped together.
- **Testing:** `testing/Governance-Test-Plan.md` (A2.2 *"all ten items"*), `coverage-matrix.md`, `harness/check-layer-a.ps1`, `assert-a3.ps1`, `assert-a3-refusals.ps1`, `govern-update-run.ps1`, and `harness/README.md`.
- **Logs:** `context-cost.md`, plus append-only entries in `context-cost-log.md`, `CHANGELOG.md`, `run-log.md`, and `test-plan-changes.md`.

Superseded proposals and the append-only logs would keep their old citations; they record history.

## Verification owed

Each piece would follow root `AGENTS.md`'s *Verification contract*:

- `build.ps1` and `build-empty.ps1` complete and print file counts; after Piece 3 the counts drop by four.
- `check-links.ps1` exits 0.
- Layer A, including the stateful A3 group, passes.
- Token counts are measured over `build/` against the targets above.
- **Before release, Layer B would re-run the Carried rows only**, about 19 scenarios, governed and control, to show the compressed wording still carries them. **B-F11a goes first:** it already splits 2 of 3 draws, and compression is most likely to tip it. A row that falls to Not carried gets its wording restored, not softened. The cut Baseline rows would not be re-run, since nothing would remain for them to test.

## Risks

- **Baseline is one model's default, on one or two draws.** Claude Code passing a control arm doesn't show that Codex, the Copilot CLI, or a smaller model would. This is the main coverage cost of the proposal, and the reason the cheap safety Baselines survive as one-liners rather than being deleted.
- **Baselines drift.** B-W4 moved from Carried to Baseline because the control changed between runs. A future model could move a cut row back. The mitigation is a periodic control-arm-only sweep over the cut rows, which is cheaper than the full suite.
- **Less prescribed ritual means less visible evidence of checking.** The three-field hand-off would still require honest verification claims (`core-rules.md` §4), which is the part with measured value. The enumeration of checked items is what goes.
