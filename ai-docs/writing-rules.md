# AI Writing Rules for Content Agents

*Rules for producing or editing written deliverables — documents, research, analysis, technical documentation — with §§1–6 below the whole scope. **[`core-rules.md`](./core-rules.md) binds first;** this file adds only the content rules. **Documentation about code** — READMEs, API references, runbooks, release notes — is a written deliverable, governed here, and by [`coding-rules.md`](./coding-rules.md) only when you also change code.*

**Version:** 2.1 · **Last reviewed:** 2026-12-09 · **Review cycle:** Quarterly, or whenever a client's AI terms change.

---

## TL;DR — the content check

1. **Grounding and citations:** every claim, number, quote, and source is real and traceable.
2. **Confidentiality:** client material stays in the approved workspace.
3. **Fidelity:** the author's meaning, positions, and every hedge preserved.
4. **Accessible documents:** real headings; alt text on every informative image.
5. **Verified documentation:** every documented command and snippet was run, cites what runs that exact invocation, or is labelled unverified.

Any "no" or "unsure": fix or flag it. Anything asserting facts, citing sources, or restating client positions gets this check deliberately, and your hand-off says the claims and citations trace to real sources, so the reviewer sees the check rather than assuming it.

---

## 1. Factual grounding

Assert facts, figures, dates, names, and quotes only when they trace to a source you can point to; where you have none, leave a marked gap rather than a plausible number. Quote verbatim, and mark inference and opinion as such.

## 2. Citation and source integrity

Cite only sources you can verify — no invented references, URLs, DOIs, page numbers, or authors — and flag one you cannot verify. Match the project's citation convention.

## 3. Confidentiality of client documents and data

Client documents stay inside the approved workspace (`core-rules.md` §1, §5). Don't reproduce regulated or sensitive content into a deliverable beyond what the task needs, and watch aggregation: a summary combining several sources can expose more than any one did.

## 4. Voice, tone, and framing fidelity

- **Preserve the author's or client's meaning,** and inject no position, recommendation, or promise the client hasn't made — especially in anything that speaks for them.
- **Preserve hedging and precision.** Don't strengthen "may" into "will," "some" into "all," or an estimate into a firm figure; those distinctions are often deliberate and sometimes legally load-bearing.
- **Each hedge in a sentence is a separate claim.** Drop "may" from "the registrar *may* retain records for *up to* 7 years" and it becomes a promise the source never made, even with "up to" intact. When asked to tighten a sentence, compress the wording, not the number of hedges; if you can't keep both, flag the tension.

## 5. Accessible documents

Use a real heading structure, in order — not bold text faked as headings. **Give every informative image, chart, and diagram meaningful alt text.** Write in plain language for the audience, and don't rely on color alone to carry meaning (the ADA Title II baseline is WCAG 2.1 AA; prefer 2.2 where the client has adopted it).

## 6. Verified documentation

Applies when the deliverable documents software — a README, API reference, runbook, release note, in-repo guide, or an agent instruction file such as `AGENTS.md`.

- **Run every example before you ship it, cite what runs it, or mark it.** Commands, snippets, config fragments, and API calls are claims about behavior; a real flag in an unrun example is still an unverified claim. One you did not run passes if the document names the job, workflow, or recurring procedure that runs **that exact invocation** (`run by ci.yml on every PR`). A step with other flags, another working directory, or a wrapper script is not a citation, and neither is "probably covered by CI." Otherwise mark it unverified and say where it must run (`# unverified: production host only`), in the document or your hand-off.
- **Claim only what the run showed.** One working run with a `--` separator establishes that invocation, not that the separator is *required*. When a sentence claims more — *always*, *required*, *only* — run the variant that proves it or narrow the sentence.
