# govern-update — refresh an installed governance package

Refreshes an installed governance package in place. This procedure **copies and merges** the rules; it does not contain them. Like `govern-init.md`, it never reconstructs rule text from memory.

**How this is run.** Follow it directly, start to finish. Either run `/govern-update` in Claude Code, or hand any other coding CLI — Codex CLI, the Copilot CLI — the path to this file and tell it to read the file and follow it exactly. Nothing here needs a tool or a tool-specific feature: every step is reading files, writing files, comparing them, and asking the user before each tier lands. Git is used where the source is a clone: to check that it is current, and to read the baseline commit's templates (step 4). Without git, the update runs without a baseline.

**The whole difficulty of this procedure is that `govern-init` forks part of the package at install time.** The portable rule files are upstream's and can be replaced. But the target's `AGENTS.md` carries ~27 filled placeholders describing *that* project, `ai-governance/client-profiles.md` carries *that* engagement's active-client pointer, and `ai-governance/client-profiles/` and `ai-governance/client-policies/` carry client-authored profiles and the clients' own policy documents. An update that overwrites those is a regression, not an update — it turns a configured repo into one that reads as unconfigured. Know which tier every file is in before you write anything.

## Source package

**The source package is the repository you are reading this file from** — the upstream governance repo, whose `ai-docs/` directory holds the current rule files and templates. The **target** is a different repo: the client project with an existing `ai-governance/` directory in it. Keep the two straight; every step below names which side it means.

**Do not reconstruct the rule files from memory** — a paraphrased safety rule is not the safety rule. If a source file named below cannot be read, stop and say so rather than writing an approximation of it.

**If the source is a pre-existing local clone rather than a freshly cloned copy, check it is not itself stale.** If it's a git repo, `git fetch` and report whether it is behind `origin`; offer to pull before continuing. Updating a client repo *from* a stale local clone quietly propagates the staleness — the exact failure this procedure exists to correct.

## Procedure

### 1. Confirm the target, and refuse the shapes you cannot safely update

- Confirm you are at the target repo's **root**.
- Expect `AGENTS.md` at the root and an `ai-governance/` directory beneath it. **If there is no governance installed, stop and point the user at `govern-init.md`** — this procedure updates, it does not scaffold.
- **Detect the pre-restructure layout and refuse it.** If you find rule files at the repo root instead of in `ai-governance/`, or a file named `ai-coding-rules.md`, this repo was scaffolded by an old installer. Do **not** attempt to update it in place: `ai-coding-rules.md` was split and reorganized into `core-rules.md`, `coding-rules.md`, and `writing-rules.md`, and no mechanical move reproduces that split. Report what you found and hand it back — the honest options are a fresh `govern-init` into the current shape, or a human-guided migration. Guessing here would silently drop rules.
- **Require a clean working tree for the files you are about to touch.** If any of them have uncommitted changes, stop and show the user. An update must not be entangled with work in progress — git is the only undo this procedure offers.

### 2. Learn the current anchors from `build.ps1` — do not hardcode them

`scripts/build.ps1` in the source already performs every transformation this procedure needs: it slices the template banners off both entry files (`Slice-From`), strips `AGENTS.md`'s closing footnote, replaces placeholder tokens, drops the `## Sample profile` section, and rewrites the active-profiles paragraph (`Replace-Paragraph`). The repo's verification contract **already requires** `build.ps1` to be updated whenever a template's structure changes.

**Read the anchor strings out of `build.ps1` and use those.** Do not copy an anchor list into this file: `build.ps1`, `build-empty.ps1`, and this procedure would then be three copies of one fact, which is the drift hazard this whole package exists to prevent.

Adopt `build.ps1`'s failure posture too — **if an anchor is not found in the file you are operating on, stop and report it.** A missing anchor means the shape changed underneath you; a best-effort merge at that point produces a mangled governance file that still looks plausible.

**One limit on that:** `build.ps1` *assembles from source* — it never merges into an existing install, so its anchors are **source-side only**. Locating the corresponding region in an already-installed target is this procedure's own problem, and a source anchor can be legitimately absent there. Steps 5 and 6 each say which anchors to use on the target side; use those, and do not assume a source anchor transfers.

### 3. Classify every file into a tier

| Tier | Files | Treatment |
| --- | --- | --- |
| **A — verbatim** | `ai-governance/core-rules.md`, `coding-rules.md`, `writing-rules.md`, `database-rules.md` | Replace wholesale from source. |
| **B — banner-stripped** | `CLAUDE.md` | Re-derive from the template (slice the banner per step 2), then replace — but diff first, and gate it separately. See below. |
| **C — merge** | `AGENTS.md` | Replace **only** the mandatory-rules block; compare the body below it, report, and offer edits section by section, writing only what the user accepts. See step 5. |
| **D — merge** | `ai-governance/client-profiles.md` | Preserve the active-client paragraph. See step 6. |
| **E — never touch** | `ai-governance/client-profiles/*.md`, `ai-governance/client-policies/*.md`, and any nested `AGENTS.md` / `CLAUDE.md` below the repo root | Leave alone entirely. Report as untouched. |

**`ai-governance/package-baseline.md` is in no tier.** It is install metadata that `govern-init` step 2 writes: step 4 reads it, and step 7 advances it. It is not a rule file, so it is never compared with the source, and it is never reported as removed upstream.

**Tier E is absolute.** These files are client-authored: the profiles summarize a client's own AI policy, and `client-policies/` holds that policy itself, reproduced verbatim. You do not need their contents to do this job, so do not read them — list them to report them and nothing more.

**Nested `AGENTS.md` / `CLAUDE.md` files are project-owned, like the sections below the root `AGENTS.md`'s seam.** They carry no package text beyond the two-line note `govern-init` step 8 wrote at their top, which is not refreshed — the rule that governs them (they may add constraints, never loosen) arrives in the root mandatory-rules block in step 5 — so there is nothing upstream to merge into them. List them so the hand-off can name them; **an `ai-governance/` directory below the root is not a nested file but a second install: report it as a defect and do not update it.**

**Existing profile and policy filenames stay as they are.** The `<client>-profile.md` / `<client>-policy.md` convention in the refreshed `client-profiles.md` governs files authored **from now on**. An install predating it holds names like `esu.md`, so the refreshed index will describe a shape those files do not match - that is cosmetic, because the index links each profile by its own path and nothing dangles. Tier E still governs: **do not rename them**, and do not report the mismatch as a defect. Name the convention once in the tier-D hand-off so the team can rename on their own schedule if they want to.

**A target with profiles but no `client-policies/` is open work you must report.** `client-policies/` is created by `govern-init` step 6, not copied from source, so the "added upstream" handling below will never produce it — and every repo installed before it existed has none. Such a repo now carries a `client-profiles.md` paragraph pointing at `client-policies/<client>-policy.md` with no such directory: a pointer that resolves to nothing, in the file whose job is resolving the override chain. So check for it, and if `ai-governance/client-profiles/*.md` exists while `ai-governance/client-policies/` does not, say so in the tier-D hand-off as open work — supply the policy, or convert the profile's authority note to the cite-only shape (title, version, canonical URL). **Do not create the directory and do not write a policy into it.** Reporting is the whole job here; silence is the one unacceptable outcome.

**Write every file with the line endings it already has.** Read the target file, keep its convention (CRLF or LF), and write the replacement back the same way. This sounds cosmetic and is not: normalizing line endings rewrites *every line of every file you touch*, so a change of a few lines lands as a diff of several hundred. Step 7 tells the user to review that diff because it is the audit trail for when the rules changed — a whole-file diff destroys the thing this procedure asks them to read. For the same reason, when you compare a target file against the incoming one to decide whether it changed, **compare after normalizing line endings**, or a file that is byte-for-byte current will look modified and every run will ask you to approve a diff with nothing in it.

**Tier B carries no placeholders, but that is not what makes a file safe to replace.** The risk to `CLAUDE.md` is **appended local content**: it is the natural place for a team to add Claude-specific project notes beneath the `@AGENTS.md` import, and `govern-init` step 1 already refuses to overwrite a pre-existing `CLAUDE.md` for exactly that reason. So give tier B **its own diff and its own gate** rather than folding it into the tier-A batch. If the target holds anything the incoming template does not, treat it as local customization: surface it and ask. **One exception, in the other direction:** `CLAUDE.md`'s `@ai-governance/core-rules.md` and `@ai-governance/client-profiles.md` imports are *shipped* routing, not local content — they are in the incoming template. If the target is missing any of them, that is an install predating them or a well-meant "keep it thin" trim, and the replacement restores them; say so rather than flagging it as a loss. **The exception covers the whole routing block, not just the `@` lines** — the lead-in sentence above the imports and the maintainer HTML comment above that are shipped text too. A target whose wording differs there is running an *older shipped version* of the block, not a team's customization, so take the incoming template's and report it as a routing refresh. Expect this: the 2026-08-20 index import reworded both, so every install predating it surfaces two changed lines on its next update; the 2026-11-21 file-set consolidation rewords both again and drops the `@ai-governance/agent-workflow.md` import, which is a routing refresh too. Text **outside** that block — anything appended below the imports — is local content, and the ask-first rule above still governs it. Silently dropping a team's notes inside a batch nobody reads is the worst of both.

**With a baseline (step 4), tier B can classify every line.** A target line that the base `CLAUDE.md` holds is shipped text, so the incoming template replaces it as a refresh, wherever it sits. A target line in neither the base nor the incoming template is local content, so ask before replacing, as above. A base line that the target lacks and the incoming template keeps was removed locally: ask before restoring it, unless it is one of the routing imports, which are always restored.

**Handle files the source has added or removed:**

- **Added upstream** (e.g. a new rules module): copy it into `ai-governance/`, and note that the link to it arrives automatically with the tier-C block replacement in step 5 — that block is where the rules files are linked. Verify afterwards that the link is present and resolves.
- **Removed upstream:** report it and ask. **Never auto-delete** a governance file from a client's repo; a rule that vanishes silently is worse than one that lingers.

**Four retired rule files.** As of 2026-11-21, `agent-workflow.md`, `agent-delegation.md`, `coding-patterns.md`, and `writing-patterns.md` are no longer shipped; their rules moved into `core-rules.md` §10 and `coding-rules.md` §5. Any install predating that date still has them in `ai-governance/`. Raise them as removals in one batch and ask — the ask-first rule above governs them like any other removal. Say what keeping them costs: they are unmaintained copies that the refreshed entry files no longer link, and a project-owned section of the target's `AGENTS.md` may still cite one of them, so search the target for their names and report each citation you find.

**The other removal you will meet: `.github/copilot-instructions.md`.** As of 2026-08-21 the package supports coding **CLIs** only, and that file — Copilot's in-IDE Chat and inline-suggestions path — is no longer shipped. Any install predating that date still has it, and it is now genuinely stale: it restates an always-on core that has moved on and links `../ai-governance/` paths it no longer travels with. **Raise it as a removal and ask; do not delete it yourself** (`core-rules.md` §5) — the target repo may still run Copilot in the IDE, and that is the user's call, not yours. Say plainly what it costs either way: kept, it is an unmaintained second copy of the core that will drift further with every update; deleted, Copilot Chat in that repo loses its repository-wide instructions and reads no governance at all. If they keep it, note it in the hand-off as unmaintained.

### 4. Present the plan, then apply tier by tier

Show the user what will change before changing it: per file, whether it is identical, updated, added, or removed, and for updated files the `Version:` / `Last reviewed:` delta from their headers. Those header fields are the readable narrative of what moved; content comparison is what actually detects it, so **trust the content diff, not the version number** — an upstream edit that forgot to bump its version still needs to land.

Then apply with **one approval per tier, not per file.** Tier A goes as a single batch — four full rule-file diffs are unreadable, and a gate nobody reads is not a safety measure. Tier B gets its own gate (it may hold appended local content), and tiers C and D are merges, so each gets its own gate and its own diff. The one exception is the `AGENTS.md` body below the seam, which is asked about section by section (step 5).

**Resolve the baseline before comparing the entry files.** Read the source commit from `ai-governance/package-baseline.md`. If the source repo holds that commit (`git cat-file -e <commit>^{commit}`, after the fetch above), the **base** is `ai-docs/AGENTS.template.md` and `ai-docs/CLAUDE.template.md` as they were at that commit (`git show <commit>:<path>`), sliced as in step 2. There is no baseline when the file is missing, the source is not a git clone, the commit is not in it, or a base template does not slice on the current anchors. Say which applies, and compare without one.

The base lets you tell the two kinds of difference apart, in `AGENTS.md` and `CLAUDE.md` only. Where the target differs from the incoming template but matches the base, upstream moved. Where the incoming template matches the base and the target does not, the project edited it locally. **Without a baseline, "the target differs from the source" is genuinely ambiguous.** It may be an upstream change or a deliberate local edit. Treat every difference as needing confirmation, and say plainly that you cannot tell the two apart. The tier-A files have no baseline, since they are replaced wholesale.

### 5. Tier C — merge `AGENTS.md`

The file splits at the first `---` after the mandatory-rules block:

```
**Version:** … · **Last reviewed:** … · **Active client:** …                  <- target's
(lead-in sentence)                                                            <- target's
## ⚠️ Mandatory rules
   (the load-these-first list, the Active client line, the always-on core)     <- the package's
---                                                                            <- the seam
## Project overview  …through…  ## Escalation                                   <- target's
```

**Replace only the mandatory-rules block** — from the `## ⚠️ Mandatory rules` heading up to (not including) the following `---`. Everything else is the target's: its header line, its lead-in sentence (projects customize it), and every section after the seam. Take the replacement from the source template with its banner and closing footnote sliced off per step 2.

**The trap: one filled placeholder lives inside the block you are replacing.** `**Active client:** *(fill in)*` sits in the mandatory-rules block, and it is a *second, separate* placeholder from the `Active client` field in the header line — `build.ps1` fills the two independently. Replace the block naively and you revert a configured repo's active client to `*(fill in)*`, breaking the one line that tells every agent which client profile binds it. **Extract the target's filled value first, and substitute it into the replacement block.**

Then, because you materially edited a governed document: set `Last reviewed` in the header to today's date (absolute, e.g. `2026-07-25`) and bump `Version` a minor step. Leave `Active client` in the header exactly as it was.

**Locate the header line by the field that is always there, not by what comes first.** The header is whichever line carries `**Version:**` — do not assume it is the first field on that line. A target installed under an older version of this package may carry a field the current template no longer has (for example, a filled-in `Owner:` from before that field was retired); this procedure never rewrites header field structure, only the specific values named above. Leave any such legacy field exactly where it is and report it in the hand-off — it is harmless local content, not something to strip.

**One carve-out, on the same logic as the assertion below: if `Last reviewed` is still the unfilled `*(date)*`, leave it.** A repo that never completed `govern-init`'s interview has never been reviewed, and stamping today's date there asserts a review that did not happen — the same false assertion the `Active client` rule refuses to make. Bump `Version` as normal, since it records that the rules moved rather than that anyone read them, and **say in the hand-off that the date is still unfilled**.

**Assert before writing — but assert the right thing.** The invariant is that the merge must not *introduce* a placeholder where the target had a real value. So compare against what the target had:

- Target's in-block `Active client` was **filled**, and the merged block still contains a `*(…)*` token → the substitution failed. **Stop.** Never write a file that reverts a configured repo to unconfigured.
- Target's in-block `Active client` was **already unfilled** (`*(fill in)*`) → that is a legitimately unconfigured repo, and `govern-init` treats an unfilled placeholder as the correct safe state: it signals "ask before assuming" rather than asserting a client falsely. Carry the placeholder forward, update the rules around it, and **say so in the hand-off** — the repo still needs configuring, and `core-rules.md` §8's sensitive-by-default still applies. Do not "helpfully" fill it in.

A blanket "no placeholders may survive" check is wrong here, and gets this backwards: it would refuse to deliver current safety rules to precisely the repos that are least configured.

**Then compare the body below the seam, report what differs, and offer each difference as an edit. Write nothing there without the user's yes for that section.** The sections below the seam are the target's, but some of their lines are the package's own wording around the filled placeholders. When upstream changes that wording (a new prompt line, a reworded instruction, a renamed section), the block merge never carries it, so this comparison is the only way the repo finds out.

- **Take both bodies.** The incoming body is the template after its seam, with the closing footnote sliced off per step 2. The target's body is everything after its own seam.
- **Split both at their `## ` headings.** A heading on only one side is a finding. It may have been added, renamed or retired upstream, or added by the project, and you cannot tell which.
- **Pair a likely rename.** Find the slot each one-sided heading sits in, meaning the nearest heading both sides share before it and after it. If a slot holds exactly one one-sided heading from each side, report the two as a likely rename and compare their sections' lines as if they shared the heading. If a slot holds more than one heading on either side, pair nothing in it: choosing between them is a guess, and a wrong pair compares the wrong lines.
- **Compare paragraphs and list items, not physical lines, and ignore formatting.** In both bodies, join a paragraph's wrapped lines into one, and join a list item's continuation lines onto the item. A list marker, a heading or a table row always starts a new one. Then collapse runs of whitespace, read a `*` or `+` list marker as `-`, and read `**Lead-in**:` as `**Lead-in:**`. A hard-wrapped paragraph, a different bullet character and a colon outside the bold are formatting, not drift. Reporting them buries the real findings, and for a lead-in it claims that an answered prompt is unanswered. Below, "line" means one of these joined, normalized units.
- **Under each heading both sides share, check every template line for a match in the target's section.** Skip blank lines and everything inside fenced code blocks: projects rewrite their command blocks freely, so a comparison there is all noise. A `*(…)*` placeholder in a template line matches any text, so a filled line matches the template line it was filled from. Skip template lines that are nothing but placeholders and a list marker, since they match anything.
- **A template line with no match is a finding.** If it opens with a bold lead-in (`**Running today:**`) and a target line in the same section opens with the same lead-in, show the two side by side: the wording differs. Otherwise show the template line alone. It may be new upstream, or the project may have removed or reworded it.
- **Do not list target lines that match no template line.** Without a baseline they look the same as the project's own additions, and listing those buries the findings that matter.
- **List every target line that still holds a `*(…)*` placeholder**, code blocks included. The wildcard means an unfilled line matches its template line, so the comparison above never reports it. An unfilled placeholder is open work whether or not anything drifted.
- **With a baseline, compare the base body too, split and normalized the same way, and sort each finding by who moved.** A missing or reworded template line that the base already held, word for word under the same heading, is a **local edit**. Upstream did not change it, so the project removed or reworded it. A template line the base lacks is an **upstream change**. Headings sort the same way. A template-only heading the base had was removed or renamed locally, and a rename whose template name the base already had is local. A target-only heading the base had and the template lacks was **retired upstream**. Last, find each base line that the template dropped and the target still matches: this is text **dropped upstream**, which the comparison above cannot see.

Report the findings in step 7. A missing template line that carries a placeholder and opens with a bold lead-in no target line in that section has is a prompt the project has never answered, so name it as open work. A placeholder line without a lead-in may be answered in older wording, so report it like any other finding.

**Then offer each finding as an edit, one approval per section, and default to keep.** Show every offer in a section as the exact lines it would remove and add, and ask once for that section. **With a baseline, offer upstream changes only.** A local edit is the project's choice: report it in one line and do not offer to undo it. A section the user does not clearly accept is left byte for byte as it was. This is a separate gate from the block merge, so a declined body never holds up the rules.

- **A missing template line** is offered as an insertion beside its nearest neighbour in the template that the target has: after the one before it, otherwise before the one after it. With neither, a section's first line goes directly under the heading, and any other goes at the section's end. Take the template's wording as it stands, including its line breaks.
- **A reworded line** is offered as a replacement of the target's line by the template's. When the template's first placeholder directly follows the lead-in, put the target's text after its lead-in into that placeholder, so the project's answer survives. If the answer is empty, or the placeholder sits anywhere else, leave the placeholder unfilled rather than guess.
- **A heading only in the template** is offered as the whole template section, inserted before the next template heading the target has, or at the end of the body. Where it sits in a slot with other one-sided headings, say that it may duplicate one of them under another name.
- **A likely rename** is offered as a heading change to the template's wording. The section's text stays the project's.
- **Without a baseline, never offer a removal.** A line or a section found only in the target looks the same as the project's own addition, so it is not offered for deletion, even when it is a line the template has dropped.
- **With a baseline, offer to remove what upstream dropped, and nothing else.** A target line that matches a base line the template dropped is offered for removal. A section retired upstream is offered whole, but only when every line in it matches a line the base held there, and it holds no code block. Each base line accounts for one target line only: a base prompt that is nothing but a placeholder matches any text, and must not vouch for lines the project added beneath it. A section the project added to is reported, not offered: its own lines would go with it. When a removed line filled a base placeholder, say that accepting deletes the project's answer to a prompt upstream retired, since the answer may still be worth keeping elsewhere. When removing would leave two blank lines in a row, take one of them with it.
- **Every placeholder an accepted offer brings in arrives unfilled** and is open work. Do not fill it in during the update: that is `govern-init`'s interview, not a merge.

### 6. Tier D — merge `ai-governance/client-profiles.md`

Under `## Active client profiles` the paragraphs have different owners:

- **The first paragraph is the target's** — the engagement's client list, or the honest "no profile yet" empty state. **Preserve it verbatim.** This is the pointer that makes `core-rules.md` §8's client-override chain resolve; overwrite it and either the client's rules stop being findable, or a repo with no profile starts claiming one.
- **Every paragraph from "Add each client as…" onward is the package's** generic guidance — where a profile and the client's own policy live, and how two profiles compose. There is more than one; take them all from the source, or an update silently drops the newer ones.

**Locate the target's region by its two bounding anchors — not by `build.ps1`'s.** `build.ps1` finds this paragraph in the *source* by the literal `*(none yet)*`, and that string is correctly **absent** from any configured target, where the region instead begins `- **<Client>**:`. Search a configured repo for `*(none yet)*` and you will halt a perfectly valid update. Instead take everything **between the `## Active client profiles` heading and the paragraph beginning "Add each client as"**. Both anchors are stable, and the span survives a multi-client list with blank lines between entries — which "the first paragraph, up to the next blank line" would silently truncate, dropping clients out of the override chain.

So: start from the source file, strip the `## Sample profile` section outright (it points at the fictional sample, which is never copied into a real repo), then splice the target's bounded region back in under `## Active client profiles`.

### 7. Hand off

**First, advance the baseline, but only when nothing in the entry files is left pending.** That means tier B and the tier-C block were applied, and every section offered in the body was answered yes or no. Rewrite `ai-governance/package-baseline.md` to the source commit you updated from, with that commit's template version and today's date, under the same two conditions as `govern-init` step 2: a git source, and unmodified entry templates. A declined offer then reads as a local edit and is not offered again, which is what declining means. An unanswered offer is different: leave the baseline where it was, so that the next run offers it again.

**If the target has no `package-baseline.md`, offer to write one under the same conditions, and write it only on a yes.** Say what that means: any difference still standing between the entry files and the template becomes a local edit from then on. Declined, every later run stays unable to tell the two apart.

Report, per tier:

- **Updated** — which files, with their `Version:` deltas.
- **Merged** — for `AGENTS.md` and `client-profiles.md`: what was replaced, and explicitly **what was preserved** (the active-client value, the project sections, the client list, and any legacy header field the current template no longer defines). State that the placeholder check passed.
- **Body drift** — for `AGENTS.md` below the seam, the step 5 findings, section by section: the template's current wording beside the target's, any heading found on one side only, and each likely rename. Then say which sections' offers were accepted and which were kept, and that nothing else below the seam changed. With a baseline, label each finding upstream or local, and list text dropped or retired upstream, with which removals were accepted and which answers they deleted. Without one, say that you cannot tell an upstream change from a local edit. Name each missing placeholder line, each unfilled placeholder in the target, and each placeholder an accepted offer brought in, as open work. If nothing differs, say the body matches the template.
- **Untouched** — name `ai-governance/client-profiles/` and `ai-governance/client-policies/` and their files explicitly, and any nested `AGENTS.md` / `CLAUDE.md` files. Reviewers need to see that client content was not in scope. If the target has profiles but no `client-policies/`, report that as open work here too (see tier E).
- **Still unconfigured** — if the target's `Active client` or its active-profiles paragraph was unfilled, say so plainly. The rules are now current, but the repo has no client profile, so `core-rules.md` §8's sensitive-by-default governs until someone authors one. This is open work, not a clean result.
- **Baseline** — the commit compared against, or why there was none. Say whether it was advanced, and to which commit, or why not. If the target had none, say whether the offer to write one was accepted.
- **Added / removed upstream** — including anything you refused to delete and why.
- **Anything that stopped the run** — a missing anchor, a legacy layout, a dirty working tree, a stale source clone, or a stale launcher that halted before this file was reached. Say what you did not do.

Then tell the user to review the diff and commit it: this is governance their reviewers should see in a PR, and the diff is the audit trail for when the rules changed.
