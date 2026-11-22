# AI Database Rules for Coding Agents

*Rules for working in a database project — a repository where the schema itself is the deliverable, declarative or migration-based — with §§1–5 below the whole scope. **[`core-rules.md`](./core-rules.md) binds first;** this file adds only the database-project rules. **Application code that queries a database is [`coding-rules.md`](./coding-rules.md)**, including dynamic SQL built inside a procedure or function.*

**Version:** 2.1 · **Last reviewed:** 2026-11-22 · **Review cycle:** Quarterly, or whenever a client's AI terms change.

---

## TL;DR — the schema check

1. **Deploy guards:** none relaxed to make a deploy succeed.
2. **Data loss:** nothing dropped, renamed, narrowed, or rebuilt without preserving its data.
3. **Preview:** the generated deploy script was read before it ran.
4. **Source of truth:** drift reported, not absorbed.
5. **Shipped data:** reference data synthetic; deployment scripts re-runnable and secret-free.

Any "no" or "unsure": fix or flag it. Anything that drops, renames, narrows, rebuilds, or deploys gets this check deliberately, and your hand-off says what the generated script does, so the reviewer sees the check rather than assuming it.

---

## 1. Deploy guards are security settings

Applying a schema is irreversible, so `core-rules.md` §5's confirm-first rule applies — to any shared database, not only production. **Never relax a data-loss guard, widen permissions, disable a constraint, or drop a security object to get a deploy to run:** a blocked deploy is the finding, so report what it refused.

## 2. Rename is not drop-and-recreate

Commit the tool's rename or refactor record with the change, or the deploy drops the old object and its rows while reporting success. Name every narrowing change — a dropped column, a shortened type, tightened nullability, a new constraint — in your hand-off, and ship the data migration a change needs, or say it cannot be applied safely yet.

## 3. Read the generated script before you run it

Generate the deploy script against a representative target and read it; report what it drops, alters, or rebuilds, including a whole-table rebuild to change one column. An empty local database proves the project compiles, not that the change is safe.

## 4. Drift and the source of truth

The project in version control is authoritative. Where a deployed database differs from it, the difference is a finding to report, not a discrepancy to resolve on your own judgment — someone changed one of them for a reason you cannot see. Never reconcile by editing the live database. Before committing a schema import, check it for real reference rows, environment-specific objects, and credentials in external-source definitions (`core-rules.md` §1).

## 5. Data and scripts that ship with the schema

Deployment scripts run on every deploy, against targets that already hold data, so idempotency here is a data-safety rule, not only craft.

- **Make every deployment script re-runnable.** Guard inserts against rows that already exist, make object creation conditional, and never write a script whose second run does something different from its first. A script that only works once is a defect, not a convention to match.
- **Committed reference data is shipped data:** obviously-invented values, never real records lifted from a live database (`core-rules.md` §1).
- **No secrets in deployment scripts** — connection strings and service-account passwords end up in post-deployment scripts because that is where the wiring happens.
