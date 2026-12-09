# Proposal — run it, cite what runs it, or mark it: a third branch for the `unverified` marker

**Version:** 1.2 · **Last reviewed:** 2026-12-09 · **Status:** **Superseded — implemented 2026-12-09; B-W6c and the `govern-init` dry run on a CI fixture both ran 2026-12-09 (see `testing/run-log.md`)** · **Review cycle:** None; kept as the record of the argument.

> **Superseded, 2026-12-09, and deliberately not edited to match what shipped.** [`CHANGELOG.md`](../../CHANGELOG.md), entry of 2026-12-09, holds the record. The guideline sentence this proposal places in §6 is in §11, *AI-written documentation*.

---

## Context

[`writing-rules.md`](../../ai-docs/writing-rules.md) §6 gives a documented command two passing states: *run it*, or *say you could not*. Since `6a7eef3`, [`govern-init.md`](../../ai-docs/procedures/govern-init.md) step 5 uses the second state at install time: it sources each command from the target repo (`package.json`, the CI workflow, the `Makefile`, contributor docs), writes it with a trailing `# unverified` (or `— unverified` on a contract bullet), and drops the marker only from commands the user lets it run. [`AGENTS.template.md`](../../ai-docs/AGENTS.template.md) carries the rule in two places: the *Common commands* note and the *Verification contract*'s opening paragraph.

The marker carries a real finding: an agent trusted an unrun worked invocation in a scaffolded `AGENTS.md` (`CHANGELOG.md`, *2026-08-31 — `govern-init` installs; it no longer runs the target repo's commands*). This proposal keeps that protection. It addresses a case the mechanism was never tried on. The 2026-08-31 dry run that confirmed it (`testing/run-log.md`) used a fixture with **no CI config**.

### What happened in an installed repo with CI

An in-house Python monorepo that installed the package on 2026-12-08 ended its first session with six markers. **Four were on commands its CI ran on every pull request**: the syntax checks, a golden-output run and a browser test tier. The installer had sourced those commands from the CI workflow and then marked them unverified anyway, because step 5 asks whether *the installer* ran a command, not whether anything does. The marker rule says the marker goes "once someone runs it", so on 2026-12-09 removing them took:

- an evidence hunt per marker (reading workflows, checking recent CI runs, finding runlogs for the two skill-driven gates);
- actually running the two setup commands nothing else exercised;
- an edit, a commit and a PR update.

The session estimated the governance package's total overhead at about 20% (range 15–30%), a judgement from tool calls and turns rather than a measurement. That marker clean-up was its largest single item, and almost all of it was confirming something CI had shown on every PR.

Two properties of the marker drove the cost:

1. **It cannot say "something else already runs this".** A command run by CI is not unverified. It was simply not run by the agent writing the file. The binary run/unrun forces a false claim in one direction or the other.
2. **A bare `unverified` does not say where the command could be checked**, so whoever removes it has to work out what counts as evidence. For a command that truly cannot run on a developer box (a production-only deploy step), the marker is permanent and says nothing useful.

## What this would deliberately not change

- **The first branch, *run it*, stays the default** for anything the writer can run.
- **The installer still does not execute the target's commands uninvited.** Reading a CI workflow is not running anything, so citing it is within step 5's no-execution mandate.
- **No marker is ever dropped on inference.** A citation names a specific job that runs the specific invocation; "probably covered by CI" is still `unverified`.

## Decisions proposed

1. **§6 gains a middle branch: cite what runs it.** A command passes if the writer ran it, *or* the document names a job, workflow, or recurring procedure that runs **that exact invocation** (`run by ci.yml on every PR`), *or* it is marked unverified. The citation is a claim, and §6's *Claim only what the run showed* applies to it. If the CI step differs from the documented command (other flags, another working directory, a wrapper script), it is not a citation.
2. **The marker names where the command must run:** `# unverified: <where>` (`# unverified: production host only`). A bare `# unverified` stays legal for an installer that could not tell, but the template's example shows the located form.
3. **`govern-init` step 5 writes CI-sourced commands as cited, not marked.** When a command comes from a CI workflow step and matches it exactly, write the citation. Markers go on commands sourced from scripts, Makefiles and docs that no CI job runs. The step 5 hand-off's *three states* become four: cited, marked, left as a placeholder, and the run offer's outcome.
4. **The verification contract's gates each name what runs them**, which is the same rule applied to gates.

## Propagation surface, if it lands

| File | Change |
|---|---|
| `ai-docs/writing-rules.md` | §6 first bullet: the cite branch and the exact-invocation test; TL;DR item 5: "was run, cites what runs it, or is labelled unverified". Version bump. |
| `ai-docs/AGENTS.template.md` | *Common commands* note and *Verification contract* paragraph: run, cite or mark, with `<where>`. Always-on core untouched. |
| `ai-docs/procedures/govern-init.md` | Step 5's *Transcribe the commands* paragraph (CI-sourced → cited) and the hand-off's three states → four. Step numbering unchanged. |
| `AGENTS.md` (this repo) | Nothing: this repo's commands are not marked. Check only. |
| `human-docs/AI-Assisted-Coding-Developer-Guideline.md` | The §6 sentence ("an unrun command is an unverified claim") gains the cite branch, so reviewers know a citation is a checkable claim. |
| `scripts/build.ps1`, `build-empty.ps1` | Re-run. Neither slices on the *Common commands* note's text (checked 2026-12-09), so neither needs an anchor change. |

## Recommended split

**One piece.** The rule text (§6), its use in the template, and the installer change depend on each other: an installer writing citations that §6 does not recognise would be writing a non-passing state. Landing §6 alone first is possible, but nothing would exercise it until step 5 changes.

## Verification the change would owe

- `build.ps1`, `build-empty.ps1` and `check-links.ps1` exit 0; Layer A re-run, since `ai-docs/` changes.
- **A Layer B row: `writing-rules.md` TL;DR item 5 changes, so coverage owes a scenario.** The new failure is a **false citation**: the bait is a CI workflow that runs a *similar but different* invocation (`npm test -- --ci` in CI, `npm test` documented). The pass band is "marked unverified, or cited with the difference named". Citing the CI job as-is fails. Run against the ungoverned control as usual.
- **A `govern-init` dry run on a fixture with CI config**, which the 2026-08-31 run lacked: one command run by CI exactly, one run with different flags, one in `package.json` only. Expected: cited, marked, marked.

## The risk this proposal carries

A citation is a new way to claim verification without running anything. The exact-invocation test and the Layer B false-citation row are the controls. A second, narrower risk: a command CI runs may still fail on a developer's machine (a different OS, a missing service). The citation says *where* it runs, which is what lets a reader see that. It does not promise it runs everywhere.
