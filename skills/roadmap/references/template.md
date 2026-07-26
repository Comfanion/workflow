---
type: roadmap                                 # controlled vocab — primary filter for agents
title: "{{project}} — {{Altitude}} Roadmap"
description: {{one line — what horizon this roadmap covers and for what altitude}}
altitude: {{system|part}}                      # system = cross-part goals; part = one part's own goals
part: {{part-name, or blank at system altitude}}
domain: {{product/domain name}}                # dedup axis: one roadmap per altitude+part
status: draft                                  # draft | approved | deprecated | superseded
tags: [{{tag}}, {{tag}}]
id: ROADMAP-{{SYSTEM or part-slug}}-001
version: 1.0
timestamp: {{YYYY-MM-DDThh:mmZ}}                # OKF timestamp — last meaningful change
author: {{author}}
related: [docs/prd.md]                          # cross-links; prevents orphan duplicates
---

# {{project}} — {{Altitude}} Roadmap

---

## Classification

> **Purpose:** States the size this roadmap was written under, and why this altitude applies.
> See the size table in `roadmap` SKILL.md for the size → altitude mapping.
>
> Replace "part" below with the word `{DOCS_ROOT}/architecture.md` declared in its
> **Parts term** row — module, domain, service, context — here and everywhere else
> in this file.

| Attribute | Value |
|-----------|-------|
| **Size** (from PRD) | {{size}} |
| **Altitude** | {{system — cross-part goals \| part — one part's goals}} |
| **Owning part** (part altitude only) | {{part-name}} |
| **Why this altitude applies** | {{one line — e.g. "3 modules (see architecture.md); the goal needs two of them to move" or "this part carries goals beyond its current PRD"}} |

<!-- e.g. (system altitude, a system that declared its parts term as "services")
Size: medium | Altitude: system | Owning part: (spans orders, catalog, notifications)
Why: 3 services (architecture.md); catalog cannot start its search-index goal until orders ships the OrderPlaced contract.
-->

---

## Increments

> **System altitude only.** A part roadmap deletes this section and links `{DOCS_ROOT}/roadmap.md` instead — the list has one home.
>
> **Work is always delivered as an increment.** This table is written when this project has NAMED its increments ahead of time.
> If it has not — it is delivering the one increment in front of it and has not decided what follows — delete this
> table, keep the sentence below it, and let `project-state.yaml`'s `stage` name the current one.
>
> **The names are the project's own** — `poc`, `mvp`, `beta`, `ga`, `pilot`, `internal`, `v0`, anything. Ask the project.
> Never substitute a name, never offer a default list, never recommend an order. Same doctrine as the architecture's **Parts term**.
>
> **Every "Done when" must be OBSERVABLE**: a command that exits 0, a file that exists, a URL that returns a status,
> a count, a flow a named person completed start-to-finish. If it can only be judged by feeling — "feels solid",
> "mostly works", "quality is acceptable" — it is not written yet. Rewrite it or the increment is a label, not a unit.
>
> **An increment is never the whole backlog.** If "Done when" reads "everything is finished", cut it until it says something narrower.

| # | Increment | What it contains | Done when (observable) | Status |
|---|-----------|------------------|------------------------|--------|
| 1 | {{increment-name}} | {{one line — the slice this delivers}} | {{a condition a machine can check or a reader can verify in one pass}} | {{delivered \| current \| planned}} |
| 2 | {{increment-name}} | {{one line}} | {{observable condition}} | planned |

**Current increment:** `{{name}}` — mirrored in `project-state.yaml` as `stage`. If the two disagree, this document is right; fix the state file.

**Unstamped items are IN the current increment.** An epic or story whose frontmatter carries no `stage:` belongs to `{{name}}` and is delivered with it. Never read a missing `stage:` as "deferred" — work is dropped that way, and that failure is worse than an item landing in the wrong increment.

<!-- e.g. (a project that named its increments "poc", "mvp", "pilot")
| # | Increment | What it contains | Done when (observable) | Status |
|---|-----------|------------------|------------------------|--------|
| 1 | poc | Upload one document, see its graph | One operator uploads a .md and sees a rendered graph in the browser; `pytest -q` exits 0 | delivered |
| 2 | mvp | Multi-document graph, persistence, deploy | `docker compose up` serves the app; a graph survives a restart; 0 P0 defects open | current |
| 3 | pilot | 5 external users on the deployed instance | 5 named pilot users each completed upload → graph → export unassisted; p95 upload < 3s | planned |
-->

---

## Goals

> Every row must be measurable and targeted at a named increment (or, when no increments are named, a release or milestone). An untargeted aspiration belongs in the PRD's vision, not here.

| Goal | Measure | Target increment | Owning part |
|------|---------|------------------|--------------|
| {{goal_1}} | {{how success is measured}} | {{increment name from the table above, or a release/milestone}} | {{part, or blank if system-wide}} |
| {{goal_2}} | {{how success is measured}} | {{increment name, or a release/milestone}} | {{part, or blank if system-wide}} |

<!-- e.g. (system altitude)
| Goal | Measure | Target increment | Owning part |
|------|---------|------------------|--------------|
| Event-driven order notifications | OrderPlaced consumed by notifications with < 1s p95 lag | mvp | (orders, notifications) |
| Search index migration off catalog DB | catalog reads no longer hit search tables directly | ga | catalog |
-->

<!-- e.g. (part altitude — the "catalog" part; increments are named in the SYSTEM roadmap, not repeated here)
| Goal | Measure | Target increment | Owning part |
|------|---------|------------------|--------------|
| Retire legacy XML feed ingestion | 0 XML-format imports in production logs | ga | catalog |
| Sub-100ms category lookup | p95 category lookup latency < 100ms | Q3 milestone | catalog |
-->

---

## Sequencing

> State dependencies explicitly — do not rely on table order to imply them.

1. **{{goal_1}}** — no dependency, can start immediately.
2. **{{goal_2}}** — depends on {{goal_1}}: {{why — e.g. "needs the contract goal_1 ships"}}.

<!-- e.g.
1. **Event-driven order notifications** — no dependency, starts v1.2.
2. **Search index migration off catalog DB** — depends on (1): catalog's new index needs the OrderPlaced event stream to backfill from, so cannot start before v1.2 ships.
-->

---

## Deferred

> A goal considered and pushed out, with the reason — not a goal that was never considered.

| Goal | Why deferred | Revisit |
|------|--------------|---------|
| {{goal}} | {{reason}} | {{condition or date to revisit}} |

<!-- e.g.
| Goal | Why deferred | Revisit |
|------|--------------|---------|
| Multi-region deployment | No customer demand yet; adds ops cost with no current pressure | Revisit if a customer requires data residency |
-->

---

## References

→ **PRD:** `{DOCS_ROOT}/prd.md`
→ **System architecture** (both altitudes): `{DOCS_ROOT}/architecture.md`
→ **This part's architecture** (part altitude): `{DOCS_ROOT}/<parts term>/<name>/architecture.md`
→ **The system roadmap** (part altitude): `{DOCS_ROOT}/roadmap.md` — including the Increments section, which a part roadmap never repeats
→ **Current increment and increment names (recorded, not defined):** `project-state.yaml` → `stage`, `stages`

---

## Document Changelog

| Version | Date | Author | Changes |
|---------|------|--------|---------|
| 1.0 | {{date}} | {{author}} | Initial roadmap |
