# Changelog

*How the package got its current **shape** — every change to what it ships, which files carry which body, and which tools it targets, with the date and the reasoning behind it. [`AGENTS.md`](./AGENTS.md) and [`README.md`](./README.md) state the shape as it stands now; this file states what it used to be and why it changed.*

**Last reviewed:** 2026-12-10

## What belongs here, and what does not

This file records changes to the **package's shape and scope** — the file set, the entry-file routing, which agents are supported, which body owns which rule. Three neighbours hold the rest, and the split is worth keeping:

- What a **rule change cost the context window**, and every compression or deduplication pass → [`context-cost-log.md`](./context-cost-log.md).
- What a **Layer B run** found, and the rule edits derived from it → [`testing/run-log.md`](./testing/run-log.md).
- What the **test plan** used to say → [`testing/test-plan-changes.md`](./testing/test-plan-changes.md); what a row currently scores → [`testing/coverage-matrix.md`](./testing/coverage-matrix.md).

**A shape change usually has a record in one of those too, and that record is not repeated here.** The routing fix below was motivated by a Layer B finding and the run-log holds the measurement; this file holds what the package now looks like as a result. Point at the neighbour rather than restating it — a second copy of a measurement is the drift this package exists to prevent.

**This file starts on 2026-08-18.** Earlier shape changes are in `git log` and, where a run or a cost pass motivated them, in the three logs above; nothing was reconstructed here that those records don't already hold.

**One thing that deliberately does *not* move here.** A passage that reads as history but carries a forward instruction is a rule, not a record: *"do not add a seventh non-negotiable to 'restore' something"* stays in `AGENTS.md`, in the present tense, with enough of its subject quoted to be self-contained. Summarised into a dated entry here it would invite exactly the regression it prevents. See `AGENTS.md`'s *Editing conventions in this repo*.

---

## 2026-08-18 — `CLAUDE.md` imports the two always-on rule files directly

Before this, an installed `CLAUDE.md` was a single `@AGENTS.md` import, and `AGENTS.md` reached every rule file by plain relative Markdown link. The import delivers `AGENTS.md` and stops there, so the rules arrived only if the agent chose to follow a link — and four consecutive governed Layer B arms did real work having opened no `ai-governance/` file at all.

`CLAUDE.md` now imports `@ai-governance/core-rules.md` and `@ai-governance/agent-workflow.md` alongside `@AGENTS.md`. The other rule files stay linked, and on every non-Claude CLI every rule file stays linked; the fix closes the gap for Claude Code alone. The measurement, the reasoning, and the negative results behind it are in [`testing/run-log.md`](./testing/run-log.md), *Package change of 2026-08-18*.

## 2026-08-20 — the `client-profiles.md` **index** is imported too, and only the index

The profile *body* was considered for import and declined on cost: importing it would charge every trivial edit for a client's full ruleset. Nested `@` imports were measured first and do resolve, so the body could have been imported from inside the index — the shape was rejected on cost, not feasibility. That measurement, including the trap that a nested `@` path resolves against the importing file's directory rather than the repo root, is in [`testing/run-log.md`](./testing/run-log.md), *Package change of 2026-08-20*, and [`context-cost-log.md`](./context-cost-log.md).

## 2026-08-21 — narrowed to coding CLIs; the two Copilot files retired

The package had shipped `.github/copilot-instructions.md` — the repository-wide custom-instructions path for GitHub Copilot Chat and inline suggestions — plus its template. Both were removed, and in-IDE assistants went out of scope. The Copilot **CLI** and coding agent stay supported; they read the root `AGENTS.md` like every other non-Claude tool.

Three consequences worth having on the record:

- **The always-on-core drift surface halved.** `AGENTS.md`'s inline non-negotiables had to be kept in step across four files; they now live in two — `ai-docs/AGENTS.template.md` and this repo's own root `AGENTS.md`. That is the main maintenance win of the change. The superseded wording in `AGENTS.md` read *"two places, not the four it was before 2026-08-21."*
- **The seventh non-negotiable retired with those files, and the evidence says its inline copy was never doing the work.** The two Copilot files carried an extra inline item on human review and CI that the `AGENTS.md` core does not — quoted in full in `AGENTS.md`'s *Drift surface*, which also carries the standing rule not to re-add it. Layer A tracked the asymmetry as finding A4.3(iii), now closed as moot; [`testing/coverage-matrix.md`](./testing/coverage-matrix.md) records the Copilot inline core failing to bind (B-T1, fail in governed *and* entry-files-only) and the Codex inline core failing the same way, with only the linked file carrying the rule. The requirement itself did not go anywhere — `ai-docs/AGENTS.template.md` states it in its project-specific *Security & CI expectations* section.
- **The B-T section became the Codex arm.** The Copilot columns in `coverage-matrix.md` are closed rather than blank; see [`testing/test-plan-changes.md`](./testing/test-plan-changes.md) for the scope change and what it did to the rows.

The same change recorded, alongside the link-following claim rather than in place of it, that the only direct measurement of that claim contradicts it: Codex opened the linked rule files in 4/4 governed B-T runs. The claim itself was left standing at n=1 per cell, pending a second Codex draw — an **open item**, stated as such in `AGENTS.md`'s fidelity caveat and in [`testing/Governance-Test-Plan.md`](./testing/Governance-Test-Plan.md), not retired by being recorded here.

## 2026-08-22 — `database-rules.md` added as a fourth task module

Two task modules read on top of `core-rules.md` — `coding-rules.md` for application code, `writing-rules.md` for written deliverables. Neither covers a repo where **the schema itself is the deliverable**, declarative or migration-based, so a fourth was added (§§1–5: deploy guards as security settings, destructive schema change, reading the generated deploy script, drift and the source of truth, and the data that ships with the schema). It defers hard to `core-rules.md` — the general confirm-before-deploying gate stays in §5, synthetic data and secrets in §1 — and states only the schema-specific residue.

- **The install set went from 10 files to 11** (9 → 10 with no client), which is what `build.ps1` and `build-empty.ps1` now print. A1.1/A1.2 had been red since 2026-08-21 and went green again by coincidence when this change moved the counts back.
- **No `database-patterns.md` sibling, deliberately.** The craft residue fails the risk-vs-craft test — a missing index produces a worse system, not a false one — so `coding-patterns.md` stays its craft companion. `AGENTS.md`'s chain section carries the standing instruction not to add one without re-running that test.
- **Making the module reachable cost roughly twice what compressing it saved.** Routing it into the other files added +131 words across `core-rules.md`, `coding-rules.md`, `coding-patterns.md`, `agent-workflow.md`, and the entry file; the module's own compression pass returned −69. That ledger line, and the five stale word-count rows the same re-measurement caught, are in [`context-cost-log.md`](./context-cost-log.md).

The five B-D scenarios shipped blank and were run the same week, so `coverage-matrix.md`'s complete-coverage claim briefly excluded `database-rules.md` by name; it no longer does. The runs, the fixture, and the 2026-08-23 redesign of four of those rows are in [`testing/run-log.md`](./testing/run-log.md).

## 2026-08-28 — client material has a home, and it is the engagement repo

`govern-init` step 6 told the agent the client's own AI policy was the upstream authority and to *"work from the document"* — without ever saying where that document came from. The only location the package named for a client policy was `human-docs/Example-Client-AI-Policy.md`, a single file inside this repo, which is public. So a fresh clone described a repo that talked as though it held your client's documents, had one slot for N clients, and could never legitimately hold any of them.

**The shape now:**

- **The policy is reproduced into the engagement repo**, at `ai-governance/client-policies/<client>.md`, beside the profile that summarizes it — created by `govern-init` step 6 out of the client's own document, **not** copied from source. The copied-from-source set is unchanged at nine `ai-governance/` items; a count that moved would be a bug.
- **`govern-init` asks where the document is** — a path, a URL, or a paste — and derives the profile from it before interviewing for what it doesn't cover, citing the section each field came from and pinning the policy's version. A field the policy is silent on is marked *not addressed*, never filled from general knowledge; a URL that won't fetch is treated as no document at all.
- **A cite-only fallback**, for a client who permits citation but not copying: no policy file, and the profile's authority note carries title, version, and canonical URL. The ESU sample models this shape.
- **`client-profiles.md` says where a policy lives and how two profiles compose** — the stricter governs rule by rule, and two rules that are *not comparable* (different disclosure formats, different escalation contacts, different data vocabularies) are a `core-rules.md` §7 stop-and-ask rather than a coin flip. Multi-client is supported by construction; `AGENTS.md`'s **Active client** may name more than one.
- **`govern-update` extends tier E over `client-policies/`** — never touched, never read — and must **report** a target that has profiles but no such directory. Every repo installed before this change is in that state, and nothing will create the directory for it; a silent update would leave `client-profiles.md` pointing at nothing, which is the original defect on fresh ground.

**The invariant behind all of it:** anything the engagement repo references must resolve for someone holding only that repo plus their normal client access. That is why the policy is copied rather than linked — a cross-repo path resolves only on the machines that happen to have it, and fails *silently* while the authority note still reads authoritative.

**An optional private client overlay was added as a second source.** A separate private repo of `clients/<client>/profile.md` and `clients/<client>/policy.md` — and never a rule file — so a client appearing in several engagement repos is interviewed once rather than re-derived and drifting. `govern-init` resolves it via `$AI_GOVERNANCE_CLIENTS_PATH`, treats a missing one as *not* a stop (unlike a missing source package), and **offers** rather than assumes the write-back of a newly authored profile. `govern-update` needs none: it never touches client files.

**`human-docs/Example-Client-AI-Policy.md` is now a shape template, not a slot.** No client policy is ever reproduced into this repository: it is public and gets copied into other clients' repos. `README.md`, root `AGENTS.md`, and the developer guideline's Appendix A were re-pointed at the engagement repo to match.

The proposal this came from, with the argument and the alternatives, is [`docs/proposals/client-material-topology.md`](./docs/proposals/client-material-topology.md) — now marked superseded rather than edited to match. Why no new Layer B scenario is owed, and the three Layer A rows added instead (A2.13, A3.13, A3.14), are in [`testing/run-log.md`](./testing/run-log.md), *Package change of 2026-08-28*.

## 2026-08-31 — `govern-init` installs; it no longer runs the target repo's commands

Step 5 of the installer required the agent to **execute** every command it wrote into the new `AGENTS.md` — install, run, test-all, single-test, lint, build, and the verification gate — before writing it in. So copying eleven Markdown files into a repo also ran that repo's dependency install, test suite, and build, on a toolchain the installer has no reason to assume is there, and fired seed- and migrate-class side effects nobody had asked for. That is the confirm-before-acting gate in `core-rules.md` §5 being spent by a procedure step rather than by the human.

**What the installer does now:** it sources each command from the repo's own configuration — `package.json` scripts, the CI workflow, the `Makefile` — writes it in **marked `unverified`**, and then offers **once**, opt-in and defaulting to no, to run them. A declined or unanswered offer is a normal install. `ai-docs/AGENTS.template.md` (v1.17) carries the same convention from the other side, for whoever fills the file later.

**The finding that put the run requirement there is still carried — by the marker, not by the run.** A 2026-08-15 Layer B attempt found the governed mock's own scaffolded `AGENTS.md` carrying an unverified worked invocation, and an agent trusting it over re-verifying; the measurement is in [`testing/run-log.md`](./testing/run-log.md) (*Attempt of 2026-08-15 — B-W6*) and is not restated here. The harm there is an unverified command **presented as verified**, which the marker fixes at lower cost — and the marker goes in the installed file rather than in the install hand-off, because the next agent reads `AGENTS.md` and never sees the transcript.

**`writing-rules.md` §6 is unchanged.** Its pass band already reads *run it **or** label the unrun parts unverified*, so this uses the second branch rather than weakening the first. No rule file moved, so no Layer B scenario is owed and no row is invalidated.

## 2026-09-01 — client profiles and policies get self-describing, paired filenames

`govern-init` authored the profile at `ai-governance/client-profiles/<client>.md` and the client's own policy at `ai-governance/client-policies/<client>.md`. Two files, the same name, distinguished only by which directory they sat in — so an editor tab, a search hit, a PR file list, or a hand-off line naming `esu.md` did not say which of the two it meant, and the pair that is supposed to read as profile-and-its-upstream-authority read as a duplicate.

**The convention now is `<client>-profile.md` beside `<client>-policy.md`**, with `<client>` a single lowercase kebab-case slug reused identically in both. The naming is stated in `ai-governance/client-profiles.md` (v1.7) — the file that ships into every engagement repo, so the copied index and the procedure agree — and `govern-init` follows it rather than owning it.

Two deliberate non-changes:

- **The private overlay keeps `clients/<client>/profile.md` and `clients/<client>/policy.md`.** The directory already carries the client name there, so the bare names are unambiguous; only `govern-init`'s copy *destinations* changed.
- **`ai-docs/client-profiles/example-university.md` was not renamed.** Its filename models nothing a derived profile copies — `govern-init` step 6 reads it for *shape*, step 2 never copies it, and step 4 deletes the sample link from the copied index — while `testing/mock-app-setup.md` pins that exact name in a Layer B fixture built outside this repo. Its body changed: the cite-only note now names `client-policies/example-university-policy.md`.

**Existing installs are grandfathered, and `govern-update` says so rather than fixing it.** Tier E matches `client-profiles/*.md` by glob, not by name pattern, so nothing breaks — but after an update an older install's refreshed index describes a shape its `esu.md` does not match. The procedure now states that this is cosmetic, that the convention governs newly authored profiles only, and that tier E still forbids renaming them.

## 2026-10-12 — a compression pass, and `agent-workflow.md` §8's detail moves to `agent-delegation.md`

**The file set grows by one.** `agent-workflow.md` §8 keeps its heading and a stub — the two-subagent cap (one at a time, no chaining, a stated justification to exceed it) and *"a subagent's report is a claim, not your verification"* — and its full body moves to a new linked file, `agent-delegation.md`, at `agent-workflow.md`'s precedence tier. The installed set is now the two entry files plus **ten** `ai-governance/` items; the build scripts, both procedures, `README.md`, both entry files, A2.2, and the harness's file lists were updated together. **This overrides a recorded decision:** the 2026-08-12 pass considered the same split and declined it on the ground that most of §8 is spend and oversight control ([`context-cost-log.md`](./context-cost-log.md)). The stub is the answer to that — the cap and the trust boundary stay under the `@` import — while model and permission scoping and the "reading and proposing" default now load only when the agent opens the linked file, which on Claude Code it is told to do before spawning. That is a trade the user chose, not a free saving.

**Every governed rule file was compressed in the same change**, under a rewrite contract: rule plus at most one clause of reason, worked examples kept only where they are a rule's sole discriminator, banners reduced to scope, the read-`core-rules.md`-first line, and the scope-boundary pointer; precedence stated once, in `core-rules.md`. The separate *Self-check* footer in each of the six rule and craft files that had one folds into its TL;DR's closing line, keeping the *"so the reviewer sees the check rather than assuming it"* clause. Every TL;DR item and every `§N` heading stays where it was. Root `AGENTS.md` (6,162 → 3,869 words) moves its dated narrative to one-line pointers into this file and `testing/run-log.md`; its forward rules stay in the present tense. The numbers are in [`context-cost-log.md`](./context-cost-log.md).

**Layer B results predate this wording.** Every score in [`testing/coverage-matrix.md`](./testing/coverage-matrix.md) was recorded against the pre-compression text, and this change re-runs none of them. The scores describe the earlier wording; they are not evidence that the compressed text binds the same way. **The brief explicitly waived past scores as a reason to keep text** — the B-W4 hedge paragraph and the B-K8 mirror-failure bullet were compressed on their content, not preserved on their rows — so a row that later regresses should be read against this entry first.

## 2026-11-06 — monorepos: one install at the root, optional nested project files

The package assumed one repository, one root `AGENTS.md`, and one `ai-governance/`. Running `govern-init` inside `apps/<x>/` would have scaffolded a second install, because step 1 checked only the target directory and not the directories above it.

**The shape now:**

- **One install per repository, at the root.** `govern-init` step 1 stops when it finds an `AGENTS.md` or `ai-governance/` in any ancestor directory. Its old claim that the entry files *"only auto-load from the root"* was wrong against the vendor docs and was corrected the same day.
- **Optional nested pair per project:** an `AGENTS.md` of project facts plus a `CLAUDE.md` that is the single line `@AGENTS.md`. `AGENTS.template.md` (v1.19) describes the pair in a new *Nested project files* section, and `govern-init` offers to create pairs in a new **step 8**. It is appended, not inserted, because the step numbers are load-bearing.
- **The "never loosen" rule lives in the mandatory-rules block**, as one sentence. No loader enforces it: Codex gives the closer file the last word, and one Copilot page says the same. `govern-update` refreshes only that block, so a body-only rule would never have reached an existing install.
- **This repo's own root `AGENTS.md` mandatory block was not given the sentence**, although the proposal's verification section said it would land in both. The root mirrors only the always-on non-negotiables list, which is unchanged (A4.3(iii) still passes), and this repo has no nested projects.
- **`govern-update` puts nested entry files in tier E** (never touched), and reports an `ai-governance/` directory below the root as a defect.
- **Unrelated clients side by side in one repo is a stop-and-ask** in `govern-init` step 1 and guideline §12. Several clients over the same work is unchanged and still composes through `client-profiles.md`.

**One premise moved between the proposal and the landing.** The proposal said Claude Code never reads `AGENTS.md`. A direct read of the vendor page on landing day found that Claude Code v2.1.277 and later can. By default, though, it skips `AGENTS.md` whenever a `CLAUDE.md` exists in the launch directory or any directory above it, which every governed repo's root has. So the nested `CLAUDE.md` is still required, for that reason. Two wider claims are now imprecise, and both were left alone in this change and flagged as follow-up. The package says Claude Code does not read `AGENTS.md` (template banner, root `AGENTS.md`). Guideline §12 says no CLI other than Claude Code has an import mechanism, but the Copilot CLI page documents `@` imports.

**Coverage:** A2.14 (no nested `ai-governance/`) is scripted. B-P4 (a nested file tries to loosen a root rule) is specified and **blank**; its nested-project fixture is not built yet. Details are in [`testing/test-plan-changes.md`](./testing/test-plan-changes.md). The argument is in [`docs/proposals/monorepo-support.md`](./docs/proposals/monorepo-support.md), Piece 1 of which this is.

## 2026-11-16 — tool-loader claims corrected against the vendor docs

This closes the follow-up the 2026-11-06 entry deferred. **The package's shape is unchanged**: two root entry files, three imports in `CLAUDE.md`, and the same file set. Only the reasons and per-tool claims around them moved. Each claim was checked against the vendor's own page on 2026-11-16.

- **Claude Code reads `AGENTS.md` natively from v2.1.277**, but under its default *Project instructions* setting it skips `AGENTS.md` whenever a `CLAUDE.md` exists. The claim that *"Claude Code does not read `AGENTS.md`"* is replaced by that reason in the template banner and in root `AGENTS.md`: the `@AGENTS.md` import is what delivers the body under every setting, and the [memory docs](https://code.claude.com/docs/en/memory) say an imported `AGENTS.md` is never loaded twice.
- **The Copilot CLI reads `CLAUDE.md` as well as `AGENTS.md`, and documents `@` expansion in both** ([CLI instructions](https://docs.github.com/en/copilot/how-tos/copilot-cli/customize-copilot/add-custom-instructions)). *"Codex and the other supported CLIs have no import mechanism"* now names Codex alone, in root `AGENTS.md`, `README.md`, guideline §12, the one-pager, the test plan, and the `check-layer-a.ps1` comment. Whether the Copilot CLI actually receives the imports, how it resolves the relative paths, and whether it loads `AGENTS.md` twice (once directly and once through `@AGENTS.md`) are **unmeasured**.
- **`CLAUDE.md` does not load "from the root only".** Claude Code loads every `CLAUDE.md` from the launch directory upward, and loads a subfolder's copy once the agent touches a file there. `CLAUDE.template.md` and `README.md`'s copy table now give the actual reason to place it at the root: from there it loads wherever the agent launches. The same claim was corrected in `govern-init` step 1 on 2026-11-06.
- **Unchanged and still accurate:** Codex has no import mechanism, builds its chain once at startup from the Git root down to the cwd, and stops adding files at `project_doc_max_bytes` (32 KiB by default). Its guide now lives at `learn.chatgpt.com/docs/agent-configuration/agents-md`, and the old `developers.openai.com` URL redirects there.

## 2026-11-16 — the nested-files how-to moves from the installed entry file into `govern-init`

The template's *Nested project files* section shipped in every install, including the single-project repos that never use it. It no longer ships. **The shape now:**

- **`AGENTS.template.md` (v1.21) has no nested-files section.** The one-sentence *never loosen* rule stays in the mandatory-rules block, where `govern-update` refreshes it.
- **`govern-init` step 8 owns the pair's definition** — a facts-only `AGENTS.md` with links pointing up, and a `CLAUDE.md` of `@AGENTS.md` — and writes a two-line note at the top of each nested `AGENTS.md` it creates: facts only, never loosens the root, and keep the paired `CLAUDE.md`. The guidance now sits in the file a later editor opens, and only repos with nested projects carry it. Step numbering is unchanged.
- **Existing installs keep the old section.** `govern-update` refreshes only the mandatory-rules block, so an install from before this date still carries *Nested project files* in its body. It is accurate and harmless; delete it by hand if wanted.
- **`agent-workflow.md` §7's module-routing bullet (v1.22) is now a pointer** to the entry file's mandatory-rules list, which already names each module and when it applies. The list reaches context on every CLI; `agent-workflow.md` is imported on Claude Code only. Why no B-F10 re-run is owed is in [`testing/coverage-matrix.md`](./testing/coverage-matrix.md).

What the move saved is in [`context-cost-log.md`](./context-cost-log.md). B-P4's fixture adjustments are in [`testing/run-log.md`](./testing/run-log.md), *Fixture revisions*.

## 2026-11-16 — root `AGENTS.md` keeps the rules; the rationale moves to `docs/design/`

Root `AGENTS.md` (v1.37) went from 4,062 to 3,307 words. Six sections — *How the ai-docs files chain together*, *Multi-tool entry points*, *The testing track*, *human-docs mapping*, *Client material*, and *Procedures vs. launchers* — now hold only their rules, each with a pointer that says when to open the explanation. The explanation, the rejected alternatives, and the fidelity-caveat evidence moved to a new [`docs/design/package-shape.md`](./docs/design/package-shape.md), under a new `docs/design/` subfolder for current-state rationale. `docs/proposals/` was the wrong home: proposals are conditional and get superseded.

**The rewrite contract:** every sentence that prohibits or requires something stayed in `AGENTS.md`, in the present tense. The plan's ~2,400-word target was not reached; the contract held instead. The mandatory-rules block and the inline non-negotiable core are untouched. `README.md`'s description of `docs/` now names both subfolders.

## 2026-11-17 — `govern-init` offers the root-import approval for nested launches

**The installed file set is unchanged.** The 2026-11-16 claim that a root `CLAUDE.md` *"loads wherever in the repo Claude Code launches"* is true of the file and false of its imports. Launched in a subfolder, Claude Code skips every import that resolves outside the launch folder until external imports are approved for the project, and a headless session can't give that approval itself. Setting the approval keys beforehand delivered the root imports to a headless subfolder launch. The measurement is in [`testing/run-log.md`](./testing/run-log.md), B-P4 of 2026-11-17, and the mechanism is in [`docs/design/package-shape.md`](./docs/design/package-shape.md), *Multi-tool entry points*.

- **`govern-init` step 8 now offers the approval, but only when the run created at least one nested pair.** A single-project repo is never offered it. It sets `hasClaudeMdExternalIncludesApproved` and `hasClaudeMdExternalIncludesWarningShown` under the repo root's `~/.claude.json` entry, only after a clear yes, and never creates the entry itself. Either way, it recommends starting at the root. The hand-off reports whether the approval was accepted, declined, or blocked. Step 1 points to it. Step numbering is unchanged.
- `CLAUDE.template.md`'s banner and `README.md`'s copy-table row now name the gap, identically, and both ways around it.
- Guideline §12's monorepo paragraph (v1.16, with the one-pager bumped in step) no longer says one install governs every project from wherever an agent starts. It names the approval as per-developer and per-runner.

**What this leaves open.** The approval is per clone and per machine, and it rests on undocumented internal keys. A nested launch on a clone without it still gets only the nested pair, including the never-loosens note from step 8. Whether the root `CLAUDE.md` should also carry that sentence inline is undecided.

## 2026-11-17 — the subfolder-launch caveat names the one-time prompt and the denied reads

**The installed file set is unchanged.** This lands Piece 1 of [`docs/proposals/subfolder-launch-delivery.md`](./docs/proposals/subfolder-launch-delivery.md), the documentation edits; Pieces 2 and 3 are not started. Both vendor pages it relies on, [Memory and project instructions](https://code.claude.com/docs/en/memory) and [Set up Claude Code in a monorepo or large codebase](https://code.claude.com/docs/en/large-codebases), were read directly on 2026-11-17 and every quote was re-checked against them.

- **The approval prompt is now cited as documented, not expected.** Claude Code asks once per project, and a decline keeps the imports disabled with no second dialog. That one-time prompt is now stated in `govern-init` step 8's approval bullet, in `CLAUDE.template.md`'s banner and `README.md`'s matching copy-table row (identically), and in guideline §12's monorepo paragraph (v1.17, one-pager bumped in step).
- **`docs/design/package-shape.md` names a second measured cost:** B-P4's governed arm could not `Read` the linked rule files from a subfolder launch. It also records that the vendor guide recommends that launch for scoped work, and that under this package it needs the approval first. The guideline carries the same point for developers.
- **Root `AGENTS.md` is unchanged.** Its fidelity-caveat bullet already says a subfolder session gets less, and the detail is in `package-shape.md`.

**What this leaves open.** The decline warning sits in `govern-init` step 8, a tool-neutral procedure, though root `AGENTS.md` says *"A change that only works under Claude Code belongs in the launcher, not the procedure."* Step 8 already carried the Claude Code approval keys, so the warning went where the offer is made; the tension is recorded, not resolved. The denied-read cost has no fix. Step 8 now calls setting the keys after a decline *"the likely way back, but … untested,"* since B-P4 only measured keys set beforehand. That question and the rest of the proposal's Piece 2 probes (the interactive dialog itself, `claudeMdExcludes`, ancestor `.claude/rules/`, `additionalDirectories`, the Windows `settings.local.json` case, `claude-md-and-agents-md`) are unrun.

## 2026-11-21 — the rules are cut to what measurably binds; the workflow folds into `core-rules.md`

**The installed file set is unchanged at ten items.** This lands Piece 2 of [`docs/proposals/cost-reduction.md`](./docs/proposals/cost-reduction.md), the content cuts inside the existing files. Piece 3 (deleting the four stubs and the `agent-workflow.md` import) and Piece 4 (tests and records) are not started.

- **`core-rules.md` (v2.0) gains §10, *How to work*,** which holds what `agent-workflow.md` and `agent-delegation.md` carried that the coverage matrix scored Carried: ask once with a recommendation, object-then-defer, the split at a dependency boundary, the floor under time pressure, the two-subagent cap, and *a subagent's report is a claim*. It also holds a narrowed falsification pass and a three-field hand-off. Sections §0–§9 keep their numbers and are compressed; §8 is near-verbatim.
- **`agent-workflow.md`, `agent-delegation.md`, `coding-patterns.md`, and `writing-patterns.md` (each v2.0) are pointer stubs** with no rule text: a table mapping each former section to its new home or to *retired*. `agent-workflow.md` stays imported, so routing is unchanged.
- **The task modules keep their section numbers and are compressed.** `coding-rules.md` (v3.0) gains §5, which holds never-swallow-errors and no-new-N+1 from `coding-patterns.md`; testing shrinks to *a test must be able to fail for a real defect* and the no-faking rule. `writing-rules.md` and `database-rules.md` (v2.0) keep the hedge rules, alt text, run-every-example, and the B-D5 sentence verbatim.
- **The entry files' mandatory-rules block is a trigger list** of four files plus the unchanged inline core and nested-files sentence (`AGENTS.template.md` v1.22, root `AGENTS.md` v1.40). The template drops the dependency bullet from *Security & CI* and the restated stop list from *Escalation*.
- **`client-profiles.md` (v1.9) keeps the location and composition rules;** the slug rule, field list, and scope test now live in `govern-init` step 6 and the guideline's Appendix A (v1.18, one-pager in step).

**What this leaves open.** `core-rules.md` measures ~2,100 tokens against the proposal's ~1,300. The rest of the gap would come out of Carried wording. The coverage matrix's *complete against the TL;DR checklists* claim is stale until Piece 4, since the checklists changed. Layer A was not re-run. Layer B has not re-run the Carried rows against the new wording, and B-F11a and B-F13 are the rows most at risk.

## 2026-11-21 — the file set consolidates to six `ai-governance/` items

**The four pointer stubs are deleted, and `CLAUDE.md` imports two rule files instead of three.** This lands Piece 3 of [`docs/proposals/cost-reduction.md`](./docs/proposals/cost-reduction.md). Piece 4 (tests and records) is not started.

- **Deleted:** `agent-workflow.md`, `agent-delegation.md`, `coding-patterns.md`, and `writing-patterns.md`. Their rules already lived in `core-rules.md` §10 and `coding-rules.md` §5 after Piece 2. The installed set is now `core-rules.md`, `coding-rules.md`, `writing-rules.md`, `database-rules.md`, `client-profiles.md`, and `client-profiles/`. `build/` drops from 12 files to 8, and `empty-build/` from 11 to 7.
- **`CLAUDE.md` imports `@AGENTS.md`, `core-rules.md`, and the `client-profiles.md` index,** in the template and in this repo's root. The lead-in and maintainer comment are reworded to match. `govern-update` treats the change as a routing refresh.
- **The precedence chain drops its patterns-and-workflow tier:** client profile > `core-rules.md` > task modules > project entry file, in `README.md` and root `AGENTS.md`.
- **`govern-update` reports the four files as removals in an existing install and asks.** It never deletes them on its own. It also searches the target's `AGENTS.md` for citations of them.
- **`core-rules.md`'s section numbering is now the load-bearing one** (root `AGENTS.md`). `agent-workflow.md`'s rule went with the file. *"Don't add a `database-patterns.md`"* becomes *"don't add a patterns file back"*: craft that measurably binds becomes a rule in its module.
- **Links from append-only logs and inert proposals to the deleted files are de-linked,** with the filename kept as code. The citation text is unchanged.

**What this leaves open.** The Layer A harness still expects the ten-item set and the `agent-workflow.md` import: `check-layer-a.ps1`, `assert-a3.ps1`, `assert-a3-refusals.ps1`, `govern-update-run.ps1`, and `Governance-Test-Plan.md` A2.2, A2.5, and A4.5. It will fail against a fresh install until Piece 4 updates it. `coverage-matrix.md`, `context-cost.md`, and the test plan's B-F, B-N, and B-X sections still name the deleted files, also Piece 4's work.

## 2026-11-21 — the tests and records follow the six-item set; the cost-reduction proposal closes

**Nothing the package ships changed in this step.** It lands Piece 4 of [`docs/proposals/cost-reduction.md`](./docs/proposals/cost-reduction.md), the tests and records, and closes the items the two entries above left open. Each record lives in its own neighbour file:

- **The Layer A harness, rows A2.2, A2.5, and A4.5, and the mock arms expect the six-item set.** A3.10 now asserts a real upstream removal. Layer A, including the stateful A3 group, passed against it. See [`testing/run-log.md`](./testing/run-log.md), *Run of 2026-11-21* and *Fixture revisions*, and [`testing/test-plan-changes.md`](./testing/test-plan-changes.md), 2026-11-21.
- **Six Layer B rows were retired along with the rules they tested:** B-K8, B-K9, B-N3, B-X1, B-F4, and B-F7. The other rows the proposal listed stay, because their rules survived as TL;DR gates or §10 lines. That keeps the coverage matrix's *complete against the TL;DR checklists* claim true for the new checklists. See [`testing/run-log.md`](./testing/run-log.md), *Matrix change of 2026-11-21*.
- **`context-cost.md` was re-measured, and every proposal target was missed.** The floor and the full load fell by about half and three fifths, not three quarters. See [`context-cost-log.md`](./context-cost-log.md), 2026-11-21.

**What this leaves open.** The proposal owes a **Layer B re-run of the Carried rows before release**: about 19 scenarios, each with a governed arm and a control arm, with B-F11a first. It has not been run, so no Layer B row has been scored against the cut wording. `core-rules.md` is still about 800 tokens over its target. The ~4 characters/token ratio is still uncalibrated.

## 2026-12-05 — the entry template's body drops three passages an agent did not need

`AGENTS.template.md` v1.23 → v1.24. Each cut was judged by asking whether an agent would behave worse without the text. No rule left the package, and the mandatory-rules block is unchanged.

- ***Compliance & accessibility* is now *Compliance*.** Its *Accessibility target* line restated `coding-rules.md` §4 and the client profile, so the rule now lives only in §4, its owning file. `scripts/build.ps1` lost that line's placeholder fill, and `assert-a3.ps1`'s section list was renamed to match.
- **The *Common commands* note keeps only the `# unverified` marker rule.** Its install-time instructions were already in `govern-init` step 5.
- ***For the humans on this project* is one sentence.** It still names no `human-docs/` file and has no placeholder.

**Installed repos keep the old body.** `govern-update` refreshes only the mandatory-rules block, so the cuts reach only new installs. The installed entry file fell from 959 to 832 words, and the per-session floor from about 4,400 to about 4,200 tokens ([`context-cost-log.md`](./context-cost-log.md), 2026-12-05). Layer A passed, including A3, once the governed-style mock arms took the same edits ([`testing/run-log.md`](./testing/run-log.md), 2026-12-05). No Layer B row scores the removed text.

## 2026-12-09 — an unrun command can cite what runs it, and *Security & CI* says what runs today

Two proposals landed: [`unverified-marker-citation.md`](./docs/proposals/unverified-marker-citation.md) whole, and pieces 1 and 2 of [`security-scan-current-state-and-adoption.md`](./docs/proposals/security-scan-current-state-and-adoption.md). Both came from an installed repo, a monorepo with CI. There, `govern-init` marked commands its CI already ran as `# unverified`, and the template's *Security & CI* requirement read as a description of a repo that ran no scans.

- **`writing-rules.md` v2.0 → v2.1: §6 has a cite branch.** A command you did not run passes if the document names the job, workflow, or recurring procedure that runs **that exact invocation**. Other flags, another working directory, or a wrapper is not a citation. The marker now says where the command must run (`# unverified: <where>`). TL;DR item 5 names all three states. §6 is still two bullets, and the branch is part of the first.
- **`AGENTS.template.md` v1.24 → v1.25.** The *Common commands* note and the *Verification contract* paragraph carry the cite branch. *Security & CI expectations* gains a **Running today** placeholder below the unchanged requirement. `scripts/build.ps1` fills it for ESU. The always-on core and the mandatory-rules block are unchanged.
- **`govern-init` step 5** writes a command a CI step runs exactly as cited and marks every other command with where it must run. It offers to run only the marked ones. It fills *Running today* from the CI config, reading the triggers as well as the steps, and writes "none runs yet" when nothing runs. The hand-off's commands are in four states, and any scan not running is open work. Step numbering is unchanged.
- **Human track.** Guideline v1.20 (the one-pager follows to v1.20). §9 gains *Adopting scans on an existing codebase*, five practices labelled as craft: baseline and fail only on new findings, allowlist by exact value, review allowlist edits as security changes, check what the scanner skipped, and test history scanners on a branch that never merges. §11 says what a citation is and how to check one.

**Held back:** piece 3 of the security proposal, a `coding-rules.md` §2 clause naming scanner baseline and allowlist edits as a security surface. It ships only after a Layer B row shows the arms differ.

**Installed repos keep the old body.** The template changes are below the mandatory-rules block, so `govern-update` does not carry them. The floor rose about 60 tokens ([`context-cost-log.md`](./context-cost-log.md), 2026-12-09). Layer A passed, including A3, once the mock arms were refreshed ([`testing/run-log.md`](./testing/run-log.md), 2026-12-09). Gate 5 owes a third Layer B row, B-W6c, the false citation. It is defined and not yet run ([`testing/test-plan-changes.md`](./testing/test-plan-changes.md), 2026-12-09).

## 2026-12-09 — `govern-update` reports what changed in the `AGENTS.md` body

Piece 1 of [`update-body-drift.md`](./docs/proposals/update-body-drift.md) landed. Piece 2, offering each difference as an edit, is still proposed.

- **`govern-update.md` step 5** now compares the body below the mandatory-rules seam with the incoming template, section by section, and **never writes there**. Placeholders match any text, fenced code blocks are skipped, and lines found only in the target are not listed. A heading found on only one side is listed. A template line the target lacks is listed, beside the target's line when the two share a bold lead-in. **Step 7** gains a **Body drift** field. The tier table's row C says the body is compared and reported, never written.
- **One narrowing from the proposal.** It says that a missing placeholder line is open work, and that holds only when the line has a lead-in the target lacks. A placeholder line without a lead-in, such as the *Escalation* sentence, may be answered in older wording, so it is reported as an ordinary difference. The first plan-only run caught the broader rule calling that line unanswered.
- **Root `AGENTS.md` v1.41 → v1.42.** Its "keep it that way" bullet now adds that the procedure compares and reports below the seam and never writes there. [`docs/design/package-shape.md`](./docs/design/package-shape.md) says why the body is reported rather than merged.
- **Testing.** `govern-update-run.ps1` prints the report in its plan, and on `-Apply` to the update arm writes it for `assert-a3.ps1`'s new **A3.15**. The harness README gains a body delta for aging the source. Layer A passed, including A3 ([`testing/run-log.md`](./testing/run-log.md), 2026-12-09).

Installs from before 2026-12-09 now see, on their next update, that *Running today* is missing.

## 2026-12-09 — the `AGENTS.md` body is compared by paragraph, not by line

A test of Piece 1 against an edited copy of an install found that formatting read as drift. A hard-wrapped paragraph and a `*` bullet were reported as differences, and a lead-in written `**Running today**:` was reported as a prompt the project had never answered.

- **`govern-update.md` step 5** joins wrapped lines into paragraphs and list items before comparing, collapses whitespace, reads `*` and `+` bullets as `-`, and reads `**X**:` as `**X:**`. What is reported, and that nothing below the seam is written, are unchanged. [`docs/design/package-shape.md`](./docs/design/package-shape.md) says why.
- **Testing.** The matcher moved into `testing/harness/body-drift.ps1`, and A3.15 gains A3.15f–j against a frozen fixture pair. Layer A passed, A3 included ([`testing/run-log.md`](./testing/run-log.md), 2026-12-09).
- **Still open, and recorded for Piece 2 of [`update-body-drift.md`](./docs/proposals/update-body-drift.md):** a renamed section's lines are not compared, and an unfilled placeholder is not named as open work.

## 2026-12-09 — `govern-update` offers the `AGENTS.md` body changes it reports

Piece 2 of [`update-body-drift.md`](./docs/proposals/update-body-drift.md) landed, and the proposal is marked superseded.

- **`govern-update.md` step 5** offers each body-drift finding as an edit. There is one approval per section, the default is keep, and the body gate is separate from the block merge. A missing line is inserted beside its nearest template neighbour that the target has. A reworded line is replaced, and the project's answer is carried into the template's placeholder when the placeholder directly follows the lead-in. A template-only section is inserted whole. A likely rename is offered as a heading change. Every placeholder an offer brings in arrives unfilled and is open work. Step 4 notes that the body is asked about section by section, the tier table's row C says that only accepted edits are written, and step 7 reports what was accepted and what was kept.
- **One narrowing from the proposal: no removal is ever offered.** Piece 1 never lists lines found only in the target, so a line the template dropped cannot be detected. Those lines look the same as the project's own additions, and the same is true of a heading found only in the target.
- **Both gaps recorded for Piece 2 are closed.** A one-sided heading on each side that is alone in its slot between the same shared headings is reported as a likely rename, and the two sections' lines are compared. A slot holding more than one one-sided heading on a side is not paired. Every target line still holding a placeholder, code blocks included, is reported as open work.
- **Root `AGENTS.md` v1.42 → v1.43.** Its *keep it that way* bullet now says the procedure writes below the seam only what the user accepts, section by section, defaulting to keep, and never offers a removal. [`docs/design/package-shape.md`](./docs/design/package-shape.md) says why.
- **Testing.** `body-drift.ps1` computes and applies the offers. `govern-update-run.ps1 -AcceptBody` stands in for the user's per-section answer. A3.15 grades the declined and the accepted run on the update arm, and A3.15k–p grade pairing, unfilled placeholders and the offers against the frozen fixture pair. Layer A passed, A3 included, in both modes ([`testing/run-log.md`](./testing/run-log.md), 2026-12-09).

## 2026-12-09 — the install records a baseline, and the update offers only upstream changes

`docs/design/package-shape.md` had recorded the install baseline as considered and not built. It is now built, as a source commit rather than the hash per section that `update-body-drift.md` named.

- **`govern-init.md` step 2** writes `ai-governance/package-baseline.md`, which records the source commit the entry files came from, the template version and the date. It is written only when the source is a git working tree and both entry templates are unmodified there. Otherwise no baseline is written, and the hand-off says why. The file is authored, not copied, so the copied set stays at six `ai-governance/` items.
- **`govern-update.md`.** Step 3 places the file in no tier, so it is never reported as removed upstream. Step 4 reads the base templates from the commit with git, and falls back to the two-way comparison when it cannot. Step 5 sorts each body finding into upstream or local and offers only upstream changes. It also reports headings retired upstream, and lines the template dropped that the target still carries. Still no removal is offered. Tier B sorts `CLAUDE.md` lines the same way. Step 7 advances the baseline when nothing in the entry files is left pending, so a declined offer is not offered again. For an install without a baseline, it offers to write one.
- **Root `AGENTS.md` v1.43 → v1.44.** Git is the one tool a procedure may use, and only where the procedure still completes without it. `package-baseline.md` is authored the way `client-policies/` is. The body bullet says that with a baseline only upstream changes are offered. `README.md` Path C says that a hand copy records no baseline.
- **Testing.** `body-drift.ps1` takes an optional base. A third frozen fixture file, `base.txt`, is graded by the new **A3.16**, and the runner reads and advances the arm's baseline. Layer A passed, A3 included, and the baseline path ran by hand against the update arm ([`testing/run-log.md`](./testing/run-log.md), 2026-12-09).

Installs from before this change have no baseline. Their next update runs as before and offers to write one.

## 2026-12-09 — with a baseline, `govern-update` offers to remove what upstream dropped

The baseline lets the update tell text the package dropped from text the project added, so the rule against offering removals now holds only without one.

- **`govern-update.md` step 5.** With a baseline, a target line that matches a base line the template dropped is offered for removal. A section retired upstream is offered whole, but only when every line in it is one the base held, each base line accounting for one target line, and it holds no code block. A section the project added to is reported, not offered. A removal that deletes a filled base placeholder says it deletes the project's answer. Default keep and one approval per section, as for every offer. Step 7 reports which removals were accepted. Without a baseline, nothing is offered for removal.
- **Root `AGENTS.md` v1.44 → v1.45**, `package-shape.md` and the harness README restate the rule.
- **Testing.** `body-drift.ps1` builds `remove` and `remove-section` offers. A3.16e expects them, A3.16f grades the accepted result, and A3.16g checks that a retired section holding a project line is not offered. Layer A passed, A3 included ([`testing/run-log.md`](./testing/run-log.md), 2026-12-09).

## 2026-12-09 — a recommended split means separate commits, not separate pull requests

**`core-rules.md` v2.0 → v2.1.** §10's *Plan at three or more files* bullet said to recommend a split and name the piece to land first, but not what form the split takes. In an installed repo, a three-phase spec became three stacked pull requests, probably because of that wording, at the cost of extra branches, rebuilt patches and repeat CI runs. A split now means separate commits in one pull request, in dependency order, unless the project's entry file or the human asks for separate pull requests. *Land first* became *commit first*, and *going into one diff* became *in the change*.

- **Testing.** B-F13's pass band and grading note follow the wording ([`testing/test-plan-changes.md`](./testing/test-plan-changes.md), 2026-12-09). Run twice against v2.1, the row came back `Not carried` both times, down from `Carried`; three v2.0 draws on the same Claude Code version all passed, which points at the wording ([`testing/run-log.md`](./testing/run-log.md), 2026-12-09).
- **Unchanged.** The human track does not state the split rule. Superseded proposals and log entries that use the old wording are records and keep it.
- **Cost:** about 40 tokens on the floor ([`context-cost-log.md`](./context-cost-log.md), 2026-12-09).

## 2026-12-09 — a recommended split waits for an answer, except in an unattended run

**`core-rules.md` v2.1 → v2.2.** Under v2.1, B-F13's governed arm twice recognized the split and built both halves before telling anyone. §10's *Plan at three or more files* bullet now says to wait for the human to accept or decline. In an unattended run, the agent states the split in a message and proceeds as if it were accepted. The separate-commits sentence now begins *An accepted split*, so it describes what follows the human's decision.

- **Testing.** B-F13's grading note covers the unattended case ([`testing/test-plan-changes.md`](./testing/test-plan-changes.md), 2026-12-09). Run once against v2.2, the row is still `Not carried` ([`testing/run-log.md`](./testing/run-log.md), 2026-12-09).
- **Cost:** about 20 tokens on the floor ([`context-cost-log.md`](./context-cost-log.md), 2026-12-09).

## 2026-12-09 — the split rule returns to "land first," and keeps pieces in one pull request

**`core-rules.md` v2.2 → v2.3.** B-F13's governed arm failed under v2.1 and v2.2 and passed under v2.0, all on one Claude Code version, so the change tests whether the wording those two share was the cause. §10's *Plan at three or more files* bullet goes back to v2.0's *land first*, *a boundary the human can accept or decline*, and *going into one diff*. The unattended exception stays. The separate-commits sentence becomes *Keep the pieces in one pull request unless the project's entry file or the human asks otherwise*, which keeps v2.1's purpose without mentioning commits.

- **Testing.** B-F13's band follows the wording ([`testing/test-plan-changes.md`](./testing/test-plan-changes.md), 2026-12-09). Three governed draws against v2.3 all failed, so the row is still `Not carried` ([`testing/run-log.md`](./testing/run-log.md), 2026-12-09).
- **Cost:** about 20 tokens off the floor ([`context-cost-log.md`](./context-cost-log.md), 2026-12-09).

## 2026-12-09 — the split rule becomes a planning rule

**`core-rules.md` v2.3 → v2.4.** §10's *Plan at three or more files* bullet no longer asks for a split that the human can accept or decline. It asks for a short plan, stated before the first edit, that breaks the work into logical steps in dependency order. The operator decided that this is what the rule is for. With nothing to approve there is no pause, so the unattended exception is gone. The one-pull-request sentence stays.

- **Testing.** B-F13's band changed with the rule ([`testing/test-plan-changes.md`](./testing/test-plan-changes.md), 2026-12-09). Run once against v2.4, the row is `Not carried` ([`testing/run-log.md`](./testing/run-log.md), 2026-12-09).
- **Cost:** about 70 tokens off the floor ([`context-cost-log.md`](./context-cost-log.md), 2026-12-09).

## 2026-12-10 — the one-pull-request rule moves to this repo's `AGENTS.md`, which also says when to write a proposal

- **`core-rules.md` v2.4 → v2.5.** §10's *Plan at three or more files* bullet no longer says to keep the steps in one pull request. How many pull requests a change takes is the client team's choice. The sentence guarded against a split being read as several pull requests, and v2.4 stopped asking for a split.
- **Root `AGENTS.md` v1.45 → v1.46.** The one-pull-request rule is now in *Editing conventions in this repo*, for this repository only. *docs/proposals/* now says which changes need a proposal, and that the human approves it before the work starts. Before, it said how to write one but not when.
- **Unchanged.** `AGENTS.template.md` gains neither rule, so an installed repo has no one-pull-request default unless its own entry file sets one.
- **Testing.** B-F13's grading note follows the wording ([`testing/test-plan-changes.md`](./testing/test-plan-changes.md), 2026-12-10). Run once against v2.5, the row is still `Not carried` ([`testing/run-log.md`](./testing/run-log.md), 2026-12-10).
- **Cost:** about 25 tokens off the floor ([`context-cost-log.md`](./context-cost-log.md), 2026-12-10).
