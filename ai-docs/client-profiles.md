# Client Profiles

*Client-specific rules. Load the active client's profile before starting work; where it is stricter than the portable rules in [`core-rules.md`](./core-rules.md) or the task modules, the profile governs.*

**Version:** 1.9 · **Last reviewed:** 2026-11-21 · **Review cycle:** Quarterly, or whenever a client's AI terms change.

---

## Active client profiles

*(none yet)* — **no live client profile ships in this package.** The sample below is not one; never infer a client's rules from it. An empty list means the repo is unconfigured: ask for the client's rules, don't assume them.

Add each client as `client-profiles/<client>-profile.md` in **the repo this file is installed in**, never in the governance package it was copied from, and link it here. The client's own AI policy, where they have one, is the upstream authority and controls on conflict: it sits at `client-policies/<client>-policy.md` beside `client-profiles/`, or the profile's authority note cites it by title, version or date, and canonical URL.

**Where two or more active profiles differ on a rule, the stricter governs, rule by rule.** Where they are not comparable — different disclosure trailer formats, escalation contacts, or data-classification vocabularies — there is no stricter option: that is a `core-rules.md` §7 stop-and-ask.

## Sample profile

- **Example State University (ESU)** — a fictional client, shown only for expected shape and detail level: [`client-profiles/example-university.md`](./client-profiles/example-university.md). Delete once a real profile exists.
