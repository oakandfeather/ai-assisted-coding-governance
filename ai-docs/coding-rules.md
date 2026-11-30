# AI Coding Rules for Coding Agents

*Rules for writing, editing, or running code, with §§1–5 below the whole scope. **[`core-rules.md`](./core-rules.md) binds first;** this file adds only the code rules. **A database project** — where the schema itself is the deliverable — is [`database-rules.md`](./database-rules.md); this file governs application code, including the code that queries a database.*

**Version:** 3.0 · **Last reviewed:** 2026-11-21 · **Review cycle:** Quarterly, or whenever a client's AI terms change.

---

## TL;DR — the code check

1. **Dependencies:** every package real and necessary; none installed without confirmation.
2. **Security:** no SQL, shell, or HTML built from untrusted input; input validated, output escaped.
3. **Tests:** able to fail for a real defect; nothing faked, weakened, or skipped to pass.
4. **Accessibility:** WCAG 2.1 AA in any UI.
5. **Reliability:** no swallowed error; no new N+1.

Any "no" or "unsure": fix or flag it. Anything touching auth, input handling, data storage or transmission, dependencies, or client-regulated data gets this check deliberately, and your hand-off names the items you checked, so the reviewer sees the check rather than assuming it.

---

## 1. Dependencies and supply chain

- **Only use packages you are confident exist.** Never invent a package name; if unsure one is real, say so and tell the user to verify before installing — hallucinated names are a known malware vector (slopsquatting).
- **Prefer the standard library and already-present dependencies.** Name any new one exactly, say what it's for, and flag it for a legitimacy, maintenance, and license check.
- **Never auto-install packages** as part of an agentic action without surfacing them for confirmation first.

## 2. Security by default

- **Use parameterized queries** — never build SQL, shell commands, or HTML by concatenating untrusted input, including dynamic SQL inside a procedure or function.
- **Validate input and escape output;** keep safe defaults — current crypto, TLS verification on, least privilege.
- **Check authorization on every protected operation,** and don't leak internals or secrets in errors.
- **Call out any security-sensitive surface you generate**, so the reviewer knows where to look.

## 3. Testing

- **A test must be able to fail for a real defect** — assert the behavior the requirement names, and say in your hand-off what you did not cover.
- **Never fake, stub, or hardcode a result** so a test passes while the code doesn't work, and never delete, weaken, or skip a failing test to get green; fix the cause or surface it.

## 4. Accessibility

**Meet WCAG 2.1 AA** in any UI, markup, or component you generate, even where the surrounding code doesn't (the ADA Title II baseline; prefer WCAG 2.2 where the client has adopted it): meaningful `alt` text, form labels, ARIA where needed, sufficient contrast, visible focus, semantic and keyboard-navigable structure. Don't ship inaccessible defaults for the reviewer to catch.

## 5. Reliability and performance

- **Never swallow errors.** No catch-and-ignore, no `except: pass`, no discarded promise rejection: handle, propagate, or log and rethrow, with a message that says what failed (and no secrets in it).

  ```text
  BAD:  try { save(order) } catch (e) { /* ignore */ }   // failure vanishes
  GOOD: try { save(order) } catch (e) { throw new OrderSaveError(order.id, e) }
  ```
- **No new N+1 queries or per-iteration I/O in a loop.** An existing N+1 nearby is not a reason to add another. **If you ship one anyway, the hand-off carries the query count, its cause, and the batched alternative.**

*(Documents, including documentation a change ships, are [`writing-rules.md`](./writing-rules.md) — run any command or snippet you document (§6). The schema itself is [`database-rules.md`](./database-rules.md).)*
