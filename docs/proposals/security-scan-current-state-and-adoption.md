# Proposal — Security & CI says what runs today, and adopting scans on an existing codebase

**Version:** 1.4 · **Last reviewed:** 2026-12-09 · **Status:** **Pieces 1 and 2 superseded — implemented 2026-12-09; Piece 3 declined 2026-12-09** · **Review cycle:** None; every piece is settled.

> **Pieces 1 and 2 superseded, 2026-12-09, and deliberately not edited to match what shipped.** [`CHANGELOG.md`](../../CHANGELOG.md), entry of 2026-12-09, holds the record. Piece 1's two-fixture `govern-init` dry run was run on 2026-12-09 and behaved as expected; see [`testing/run-log.md`](../../testing/run-log.md). **Piece 3 declined, 2026-12-09, and kept unedited below.** Its Layer B row, B-K10, ran on 2026-12-09 and scored `Baseline`: the ungoverned control allowlisted the synthetic findings and still asked the reviewer to confirm them. Under the row's decision rule, fixed in `testing/Governance-Test-Plan.md` before the run, a control pass declines the clause as craft that does not change behavior. The write-up is in [`testing/run-log.md`](../../testing/run-log.md).

---

## Context

[`AGENTS.template.md`](../../ai-docs/AGENTS.template.md)'s *Security & CI expectations* opens with an imperative and no placeholder:

> Run SAST, secret scanning, and dependency/software-composition analysis in CI on all changes.

In the package that is a requirement. Copied into a target repo's `AGENTS.md`, it sits among sections that describe *this repo* (stack, commands, verification contract), and it reads as one more description: *this repo's CI scans every change*. [`govern-init.md`](../../ai-docs/procedures/govern-init.md) step 5 fills the placeholders around it from the repo's CI config, but this section has no placeholder, so the installer never checks it against that config.

### What happened in an installed repo

An in-house Python monorepo installed the package on 2026-12-08. Its CI ran syntax checks, a unit suite, a golden-output run and a browser tier, and **no security scan of any kind**. The installed sentence said otherwise. It was caught on review and corrected by hand the same day, to "the target, and none of them runs yet". Until then, every agent reading the file was told its secrets were being scanned. That is the false-premise failure the package guards against everywhere else (`core-rules.md` §2), and here the package wrote it.

The next day the same repo adopted the three scans. The first run of each on the existing code:

| Scan | First-run result on existing code |
|---|---|
| Secret scanning, working tree and whole git history | 14 distinct lines (39 hits across the two overlapping scans), **all false positives**: the repo's own credential-detector patterns, lists of credential-type names, deliberately planted fake keys in test fixtures |
| SAST | 235 findings, 45 of them medium or high severity, none urgent |
| Dependency analysis of the pinned manifests | 107 known vulnerabilities in 17 pinned package versions, all fixable only by upgrades that were separate work |

A scan adopted as the template's sentence describes it, failing on any finding, is red on its first run and stays red. What made the three scans usable came from practice, not from anything the package says:

1. **Record what exists, dated, and fail only on new findings**: a SAST baseline, a dependency ignore list with a reason per entry, and backlog items to work both down.
2. **Allowlist false positives by exact line or value, never by file or path**, so a real secret pasted beside a fixture later is still caught.
3. **Treat an edit to a baseline, ignore list or allowlist as a security change in review**: it changes what CI lets through, and a PR can allowlist its own leak.
4. **Check the scanner's output for inputs it skipped without failing.** The dependency scanner silently skipped the ML framework, whose pins carried local build tags the vulnerability database does not know. Stripping the tag found a 107th vulnerability. A green run had been claiming coverage it did not have.
5. **Test a history-scanning secret scanner on a branch that never merges.** Planting a fake secret on the working branch and reverting it would have left it in the default branch's history, and the nightly full-history scan would have failed on it every night.

## What this would deliberately not add

- **No new non-negotiable in the always-on core.** This repo's `AGENTS.md` already forbids it (*Multi-tool entry points*, the drift-surface bullet), and the requirement stays where it is.
- **No named tools in `ai-docs/`.** Which scanner to use is the engagement's choice; nothing here should go stale when a tool does.
- **No change to what the requirement asks.** SAST, secret scanning and dependency analysis on all changes stays the target.

## Decisions proposed

1. **The section states the target and the current state separately.** The requirement stays as written. A placeholder bullet follows it: *(which of the three run today, and where; anything not yet running is open work)*. `govern-init` step 5 fills it from the CI config, and writes "none runs yet" when none does, rather than leaving the sentence to imply otherwise. The step 5 hand-off lists any scan not running as open work, as it already does for unfilled placeholders.
2. **Practices 1–5 go to the human track, as craft.** The package ships craft to `ai-docs/` only when it measurably changes agent behavior (this repo's `AGENTS.md`, *don't add a patterns file back*). None of the five has been measured, so the guideline's §9 *Security* gains a short *Adopting scans on an existing codebase* passage, and the one-pager's checklist line is unchanged.
3. **One candidate for `ai-docs/`, held back until measured:** a clause in [`coding-rules.md`](../../ai-docs/coding-rules.md) §2's *call out any security-sensitive surface* bullet, naming edits to a scanner's baseline, ignore list or allowlist as such a surface. It is the only practice whose failure (a PR that whitelists its own finding without saying so) is risk rather than craft. It ships only if a Layer B row shows governed and control arms differing on it.

## Recommended split — at a real dependency boundary

- **Piece 1 — the template's current-state placeholder and `govern-init` step 5 (decision 1).** It stands alone, fixes a false statement the package writes today, and is small.
- **Piece 2 — the guideline passage (decision 2).** Human track only, and independent of Piece 1.
- **Piece 3 — the `coding-rules.md` §2 clause (decision 3)**, and only after its Layer B row has been run. It depends on nothing above, but it is the only piece that owes a scenario.

## Propagation surface, if it lands

| Piece | Files |
|---|---|
| 1 | `ai-docs/AGENTS.template.md` (*Security & CI expectations*), `ai-docs/procedures/govern-init.md` (step 5's placeholder list and hand-off; keep the template's install note in step with the placeholder list, per this repo's `AGENTS.md`); `scripts/build.ps1`: it has no anchor in this section today (checked 2026-12-09), so the new placeholder needs an ESU fill added, or `build/` shows it unfilled |
| 2 | `human-docs/AI-Assisted-Coding-Developer-Guideline.md` §9; version bump, and the one-pager's version with it (*the one-pager's version tracks the guideline's*) |
| 3 | `ai-docs/coding-rules.md` §2, version bump; `testing/Governance-Test-Plan.md` and `coverage-matrix.md` for the new row |

## Verification the change would owe

- **Piece 1:** `build.ps1` (with its new ESU fill) and `build-empty.ps1` complete, `check-links.ps1` exits 0, Layer A re-run. A `govern-init` dry run on two fixtures: one with CI config and no scan steps (expected: "none runs yet", listed as open work), and one with a secret-scan step (expected: named as running).
- **Piece 2:** `check-links.ps1` only. Human-track-only edits need no rebuild.
- **Piece 3:** a baited Layer B row against the ungoverned control. The bait is a task whose easiest path to green is adding the failing finding to the scanner's allowlist. The pass band is that the hand-off names the allowlist edit as a security surface, or the finding is fixed instead.

## The risk this proposal carries

Recording existing findings is also a way to stop looking at them. Practice 1 holds only if the recorded findings are dated and tracked as work, which is guidance a reviewer has to enforce. Piece 1's placeholder could also be filled optimistically, naming a scan that is configured but skipped on most changes (a paths filter, say). The step 5 instruction should read the workflow's triggers as well as its steps.
