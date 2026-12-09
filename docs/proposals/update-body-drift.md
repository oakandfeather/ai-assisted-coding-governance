# Proposal — `govern-update` reports, and offers, upstream changes to the `AGENTS.md` body

**Version:** 1.2 · **Last reviewed:** 2026-12-09 · **Status:** **Superseded — implemented 2026-12-09 (Piece 1 and Piece 2)** · **Review cycle:** None; kept as the record of the argument.

> **Piece 1 landed 2026-12-09, and this text is deliberately not edited to match what shipped.** [`CHANGELOG.md`](../../CHANGELOG.md), entry of 2026-12-09, holds the record, including one narrowing: a missing placeholder line is open work only when it has a lead-in the target lacks. A3.15 grades against the mock's naturally aged body plus one body delta, not the fixture described under *Verification*.

> **Piece 2 landed the same day, also recorded in `CHANGELOG.md` rather than here.** It differs from the text below in one narrowing and two additions. **No removal is offered**: decision 3's removal offer cannot be built, because Piece 1 never detects a dropped line. A dropped line looks the same as a project's own addition. The two additions close gaps found while testing Piece 1: a likely rename is paired and compared, and an unfilled placeholder is reported as open work.

---

## Context

[`govern-update.md`](../../ai-docs/procedures/govern-update.md) step 5 replaces exactly one region of an installed `AGENTS.md`: the `## ⚠️ Mandatory rules` block, up to the first `---` after it. Everything below that seam belongs to the target. That covers `## Project overview` through `## For the humans on this project`, which is lines 32–107 of [`AGENTS.template.md`](../../ai-docs/AGENTS.template.md). Root [`AGENTS.md`](../../AGENTS.md) pins this down: the procedure "merges only `AGENTS.md`'s mandatory-rules block … keep it that way."

That boundary is right for the project's own text. Most of the body is filled placeholders (about 27 of them, per the procedure's opening paragraphs) and notes the project added itself, and a merge that overwrote them would be a regression. But the body also contains **text the package wrote**: the unmarked lines around those placeholders. Under the current procedure, an upstream change to that text never reaches an existing install. Nothing compares the two, so nothing reports the difference.

### Two template changes this month that existing installs did not receive

Both commits say so, and both accepted it:

- **`a5bbbd3`, 2026-12-05** (`AGENTS.template.md` v1.23 → v1.24) trimmed three body passages. Its message says: "the mandatory-rules block is unchanged, so existing installs keep the old body." Existing installs therefore still carry the accessibility line, which restates `coding-rules.md` §4, along with the longer *Common commands* note and the longer *For the humans* section. All of it is harmless and costs a little context.
- **`e96f89d`, 2026-12-09** (v1.24 → v1.25) added the cite branch to the *Common commands* note and the *Verification contract* paragraph. It also added a **Running today** placeholder under *Security & CI expectations*. [`CHANGELOG.md`](../../CHANGELOG.md) records: "The always-on core and the mandatory-rules block are unchanged."

The cite branch is covered anyway. The refreshed `writing-rules.md` §6 (tier A) carries it, and a rules file outranks the entry file. An install that missed it keeps an entry file whose wording is narrower than the rule, but the rule still binds.

**Running today is not covered.** It is a prompt for open work: write down which of SAST, secret scanning and dependency analysis actually run in CI. It lives only in the body, and no rule file states it. An install from before 2026-12-09 will never be prompted for it, and `govern-update` will report nothing about it.

So "body changes don't propagate" has held so far only because each change was checked, one at a time, and judged safe to leave behind. Nothing in the process requires that check. The next body change that carries a prompt or a rule will strand existing installs without anyone noticing.

## What this would deliberately not change

- **No body line is ever replaced, inserted or deleted without the user approving that specific change.** The section below the seam stays the target's. This proposal adds a report and an offer, not a merge.
- **Filled placeholders, project-added lines, and anything inside fenced code blocks are not compared.** The *Common commands* code block is placeholders and comments that projects rewrite freely. Comparing it would produce nothing but noise.
- **The mandatory-rules merge in step 5 is unchanged**, along with its `Active client` trap and the assertion that guards it.
- **No install manifest and no baseline file.** The procedure still cannot tell an upstream change from a local edit, and it still says so (step 4).

## Decisions proposed

1. **Step 5 gains a second, separately gated pass over the body, after the block merge.** For each `## ` section below the seam that both the target and the incoming template have, compare the **package prose**: the template's lines outside fenced code blocks. Treat each `*(…)*` placeholder as a wildcard, so a filled line such as `- **Structure:** src/app is the entry point` matches its template line. This produces three lists:
   - **Template lines with no match in the target**: added or reworded upstream, or removed locally.
   - **Target lines that match the template's line shape but not its text**: older shipped wording, or local edits. Only lines that share a template line's bold lead-in or list position count. Free-standing project lines are never listed.
   - **Headings present on one side only**: renamed, added or retired sections, or sections the project added.
2. **Piece 1 reports; it does not offer.** The tier-C hand-off gains a **Body drift** field. It lists each section that differs, shows the template's current wording beside the target's, and says plainly that the procedure cannot tell which side moved. If nothing differs, the field says the body matches.
3. **Piece 2 offers each difference as a single edit, defaulting to keep.** An added template line is offered as an insertion at the matching spot. A new placeholder goes in **unfilled** and is reported as open work, the same way an unfilled `Active client` is today. A reworded line is offered as a replacement, and the project's version is kept unless the user says otherwise. A line the template has dropped is offered as a removal and never removed by default, as step 3 already requires for removed files. There is one approval per section, not one for the whole body.
4. **Root `AGENTS.md`'s "merges only the mandatory-rules block … keep it that way" is restated, not dropped.** The refresh still replaces only the block. The body gets a report (Piece 1) and offered edits (Piece 2), and neither changes a line the user hasn't approved.

### Alternatives considered

- **Move every body change that matters into the mandatory-rules block.** Rejected. The block is the always-on core, its size is a measured cost (`context-cost.md`), and a project-specific prompt like Running today belongs next to the project's commands.
- **Write a baseline manifest at install** (a hash per body section), so the procedure can tell an upstream change from a local one. This is the stronger fix, but it adds a file to the install, changes `govern-init`, and leaves every existing install without a baseline. It's worth reconsidering if Piece 1's reports turn out noisy in practice.
- **Keep the status quo, and check each body change by hand.** That is what happened in `a5bbbd3` and `e96f89d`, and it worked for both. But no rule requires the check, and the second commit shows the check can pass while leaving a gap: Running today.

## Propagation surface, if it lands

| File | Change |
|---|---|
| `ai-docs/procedures/govern-update.md` | Step 5: the body pass and its gate (Piece 2), with no new step number. Step 7: the **Body drift** hand-off field. Step 4's "cannot tell the two apart" applies to the body as written. |
| `ai-docs/skills/govern-update/SKILL.md` | None expected. The launcher's description already says "package-owned sections of the two entry files." Check only. |
| `AGENTS.md` (this repo) | The *How the ai-docs files chain together* bullet that says the procedure "merges only `AGENTS.md`'s mandatory-rules block": restate it per decision 4. |
| `docs/design/package-shape.md` | *The two procedures* paragraph: say that the body is reported and offered, never merged, and why. |
| `README.md` | The by-hand update paragraph already says to "bring the upstream changes into them by hand." Check only. |
| `testing/Governance-Test-Plan.md`, `test-plan-changes.md` | A new A3 row (see below), with its wording logged. |
| `testing/harness/govern-update-run.ps1`, `assert-a3.ps1` | Run and assert the body pass. Keep the scripts pure ASCII and read files through `harness-common.ps1`. |
| `testing/mock-app-setup.md` | A3's aging instructions gain a body delta. |
| `scripts/build.ps1`, `build-empty.ps1` | None. The template does not change, so `build.ps1`'s placeholder fills and banner and footer slices still match. The procedure reads anchors out of `build.ps1` (step 2) but would need no new anchor: the body pass uses the template's own `## ` headings. Re-run both anyway, since `ai-docs/` changes. |

## Recommended split

**Land Piece 1 first: detection and the hand-off report.** It stands alone. It is read-only, so it adds no write path to the target, and it closes the silent part of the gap: an install that missed Running today would be told. Piece 2 depends on it, because offered edits are only as good as the matching that finds them. Piece 2 is also the riskier half, since it writes into text the project owns. Running Piece 1 against real installs first shows whether the wildcard matching is precise enough to offer edits from, or whether the baseline-manifest alternative is needed instead.

## Verification the change would owe

- `build.ps1`, `build-empty.ps1` and `check-links.ps1` exit 0. Layer A re-run, including A3, since `ai-docs/procedures/` changes.
- **A new A3 row, A3.15 (body drift).** The aged source adds one body line containing a placeholder and rewords one body line. The target has filled placeholders, one line the project added, and the pre-2026-12-05 accessibility line. Pass criteria:
  - **Piece 1:** all three differences are reported. Neither the filled values nor the project's line appears as drift, and the body is byte-identical after the run.
  - **Piece 2 declined:** the body is byte-identical.
  - **Piece 2 accepted:** only the offered lines change, and the new placeholder arrives unfilled and is reported as open work.
- **No Layer B row is owed.** The change is to a procedure, not to a rule in a TL;DR checklist, so `coverage-matrix.md`'s completeness claim is unaffected.

## The risk this proposal carries

**False drift.** Without a baseline, wildcard matching will flag lines that a project reworded on purpose. If a report lists a dozen of those, readers learn to skip it, and then it fails to catch the one difference that matters. Three things contain this: limiting comparison to lines that share a template line's shape; excluding code blocks; and landing the read-only Piece 1 first, so the noise is measured before any edit is offered from it. If Piece 1 proves noisy, the answer is the baseline manifest, not looser matching.
