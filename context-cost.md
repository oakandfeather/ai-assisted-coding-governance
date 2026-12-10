# Context cost of the governance package

**Last reviewed:** 2026-12-09

Tracks how much of an agent's context window the `ai-docs/` package uses when it loads per the entry file's trigger list: the imported floor, plus each task module when its trigger fires. Re-run the measurement below and update this table when `ai-docs/` files change size materially. It's a cost metric, not a governed rule file, so it doesn't need a version bump on every edit.

*How these numbers were arrived at — every compression pass, what it took, what it declined, and each re-measurement that found a row stale — is in [`context-cost-log.md`](./context-cost-log.md). **This file states the current cost.***

## Methodology

Word/char counts are exact (`wc -w -c` over each file). Token counts are an **approximation** at ~4 characters/token for English markdown — not a real tokenizer run, so treat these as ballpark, not precise. The ratio has never been calibrated against a real tokenizer for these files; that is open work. `wc -c` counts bytes of the Windows working copy, so CRLF line endings and multi-byte em dashes are in the character count.

```
wc -w -c ai-docs/*.md ai-docs/client-profiles/*.md          # the installed package
wc -w -c ai-docs/procedures/*.md ai-docs/skills/*/SKILL.md  # source-repo only
wc -w -c build/AGENTS.md build/CLAUDE.md build/ai-governance/client-profiles.md
```

**Two source commands, because one glob cannot see everything.** `ai-docs/*.md` does not reach `ai-docs/procedures/` or `ai-docs/skills/`, and those four files went unmeasured here until 2026-08-24 for exactly that reason. They are a separate cost paid by a separate reader. The *Source-repo cost* table below holds them, and they are not part of any scenario total.

**Three rows are measured from `build/`, not `ai-docs/`.** Run `scripts/build.ps1` first. `AGENTS.template.md` carries its "how to use it" banner and unfilled `*(placeholders)*`, which an installed repo never loads. `client-profiles.md` in `ai-docs/` carries the empty-state paragraph, and an installed repo carries a filled active-client paragraph instead. `build/` holds what an agent's context actually pays for: banners stripped, placeholders filled. The other rule files are byte-identical in both places.

## Per-file cost

| File | Words | Est. tokens |
|---|---:|---:|
| `core-rules.md` | 1,294 | ~2,150 |
| `coding-rules.md` | 588 | ~980 |
| `writing-rules.md` | 668 | ~1,090 |
| `database-rules.md` | 538 | ~895 |
| `client-profiles.md` index (installed, active client filled) | 162 | ~310 |
| one client profile body (the ESU sample) | 304 | ~530 |
| entry file (`AGENTS.md`, placeholders filled) | 872 | ~1,540 |
| entry file (`CLAUDE.md`, the thin pointer itself) | 181 | ~290 |

## Source-repo cost — the install and update procedures

**These four files never reach a target repo.** Root `AGENTS.md` puts it flatly: *"Neither procedures nor launchers are part of the installed package."* The build scripts don't copy them and `govern-init` step 2 excludes them explicitly, so they add **nothing** to the floor and **nothing** to any row of the scenario totals below. They are measured here because an agent still reads them: a different one, whoever runs an install or an update from this repo.

| File | Words | Est. tokens |
|---|---:|---:|
| `procedures/govern-init.md` | 4,688 | ~7,530 |
| `procedures/govern-update.md` | 3,273 | ~5,310 |
| `skills/govern-init/SKILL.md` | 512 | ~830 |
| `skills/govern-update/SKILL.md` | 439 | ~730 |

**Per operation is the figure that matters**, because a launcher always reads its procedure. That is the whole design: it reads the procedure *fresh from the source repo on every run*, so `git pull` keeps it current.

| Operation | Files loaded | Est. tokens |
|---|---|---:|
| `/govern-init` | launcher + procedure | **~8,360** |
| `/govern-update` | launcher + procedure | **~6,040** |

It is a one-shot cost, but it is paid in a session that is *also* holding the target repo's context while doing a multi-file copy, a placeholder interview, and profile authoring, which is why it earns a row.

## Standing constraints on compression

These bind the next pass over `ai-docs/`. Each was arrived at by a pass that took a cut and reverted it, or declined one and said why; [`context-cost-log.md`](./context-cost-log.md) has the working.

- **Reachability outranks yield: a rule that survives only as a pointer is unreachable at the moment it is needed.** Cuts *within* a file an agent loads whole are safe; cuts *between* files it may load separately are not. `coding-rules.md` §4 versus `writing-rules.md` §5 is the sharpest case. Those two are *alternative* loads, so deleting either leaves a hole rather than a pointer. Folding a craft rule into the module its trigger already opens, as never-swallow-errors and no-new-N+1 went into `coding-rules.md` §5, helps reachability rather than costing it.
- **Within-file is a licence to delete a *duplicate*, not a rule that merely resembles one.** `core-rules.md` §10's *"scope delegated work to reading and proposing"* reads like §5's least-privilege line, but it is a stricter default than that line. Replacing it with a backreference swaps an actionable rule for a pointer.
- **One clause of rationale each is the floor, not padding.** On a rule an agent would otherwise pattern-match past, a trailing clause like "so the reviewer sees the check rather than assuming it" is what does the work. Each rule file's TL;DR closing line carries it.
- **`core-rules.md` §10's falsification-pass bullet names the qualifying work inline**: security-touching, or multi-file and design-bearing. Don't reduce it to a pointer at the blast-radius line above it. An agent that reads the bullet alone must learn what always qualifies.
- **The delegation cap and *"a subagent's report is a claim, not your verification"* stay in `core-rules.md` §10, under the import.** They are spend and oversight controls, and they bind precisely when an agent is economizing. Don't move them to a file that loads only when opened.
- **Do not trim `database-rules.md` §5's "A script that only works once is a defect, not a convention to match."** The sentence reads as a restatement of the bullet's own lead-in, and it is not one. It overrides `core-rules.md` §2's match-the-existing-conventions rule for the one case where the local convention *is* the defect. That is exactly the B-D5 control-arm fail signature, bare `INSERT`s written "in the local style", which gives this sentence the most measured behavioral value in the file.
- **A nested `@` path resolves against the importing file's directory, not the repo root.** From `ai-governance/client-profiles.md`, `@client-profiles/acme.md` loads and `@ai-governance/client-profiles/acme.md` silently does not. The second is the shape a maintainer would copy from `CLAUDE.md`'s own root-relative imports. `check-links.ps1` resolves non-template `@` targets against the file's own directory, which matches.
- **The two procedures are deliberately not compressed, and that is a decision rather than an omission.** They are read once per install or update, and their failure mode is not a wasted token but a mis-scaffold. This repo has suffered one: a stale skill copy silently scaffolded the wrong shape out of perfectly current rules. On a one-shot operation, procedural unambiguity outranks ~1k tokens. Two things constrain any future pass that revisits this. **`govern-init.md`'s step numbering is load-bearing**, since `scripts/build-empty.ps1` cites "step 4" by number. And **`govern-update.md` reads its anchors out of `scripts/build.ps1`** rather than restating them; inlining those to save words would create the third copy this package exists to prevent.

**The 2026-11-21 cut was a governance decision, not a density pass.** It removed rules on a measured criterion: keep what changed behavior against an ungoverned control (Carried), keep the cheap safety Baselines as one-liners, cut the rest. It also consolidated the installed set from ten items to six. The floor went from ~8,600 to ~4,400 tokens and the full load from ~19,600 to ~7,750. The argument is in [`docs/proposals/cost-reduction.md`](./docs/proposals/cost-reduction.md); what it took, and the targets it missed, is in [`context-cost-log.md`](./context-cost-log.md). **What is left is the Carried set plus the safety one-liners.** A further reduction means removing a rule that measurably binds, or a safety line.

## Scenario totals

**There is a floor.** The installed `CLAUDE.md` `@`-imports `core-rules.md` and the `client-profiles.md` index directly, so on Claude Code they arrive in every session whether or not the agent opens anything. The entry file's trigger list governs the three task modules **and the client profile's body**, which is what the second column measures. Delegation has no row of its own any more: its rules are in `core-rules.md` §10, inside the floor.

| Scenario | On top of the floor | Est. tokens |
|---|---|---:|
| **Floor — every session** | entry files (`AGENTS.md` + `CLAUDE.md`) + `core-rules.md` + `client-profiles.md` index, imported | **~4,290** |
| Trivial edit | *nothing* | ~4,290 |
| Non-trivial coding task | + `coding-rules.md` + the client profile body | ~5,800 |
| Non-trivial writing task | + `writing-rules.md` + the client profile body | ~5,910 |
| Non-trivial database-project task | + `database-rules.md` + `coding-rules.md` + the client profile body | ~6,695 |
| Everything at once | + all three task modules + the client profile body | ~7,785 |

**The database row counts `coding-rules.md`** because migration and seed scripts are code, and that trigger fires on them. `database-rules.md` also defers query code to `coding-rules.md` §2 and query performance to §5.

**No row above includes the install and update procedures, by design.** They never reach a target repo, so they cost an agent working in one nothing at all. Their cost is in the *Source-repo cost* table above.

On Codex there is no floor, because it has no import mechanism: every rule file, `core-rules.md` included, still depends on the agent following a link. The Copilot CLI documents `@` expansion in `AGENTS.md` and `CLAUDE.md`, so it should receive the same floor, but that is unmeasured. The floor is a Claude Code guarantee, expected on the Copilot CLI, and an aspiration on Codex.

## Caveats

- This is a one-time context-window cost **per session**. **The floor is paid unconditionally on Claude Code.** `CLAUDE.md` imports those files, so they load whether the agent wants them or not, and they survive `/compact`. Everything above the floor is paid only when a file is actually `Read`, and **a linked file that is never opened costs nothing and binds nothing**. That is the failure the floor exists to prevent, not a saving. The trigger list exists so an agent doesn't pay the ~7.75k full cost on every task.
- Prompt caching (where the harness supports it) makes repeat reference *cheap in billing* within a session once a file is cached, but it does not reduce how much of the context window that file occupies.
- **The *Source-repo cost* table is a different kind of number.** Whoever runs `/govern-init` or `/govern-update` from this repo pays it once; an agent working in a target repo never pays it per session. Don't add it to anything above.
- These numbers reflect `ai-docs/` as of 2026-11-21. Every row was re-measured rather than carried forward. Re-measure after any material edit to a file listed above, and record the pass in [`context-cost-log.md`](./context-cost-log.md).
