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

## Goals

> Every row must be measurable and dated to a release or milestone. An undated aspiration belongs in the PRD's vision, not here.

| Goal | Measure | Target Release/Milestone | Owning part |
|------|---------|---------------------------|--------------|
| {{goal_1}} | {{how success is measured}} | {{release or milestone}} | {{part, or blank if system-wide}} |
| {{goal_2}} | {{how success is measured}} | {{release or milestone}} | {{part, or blank if system-wide}} |

<!-- e.g. (system altitude)
| Goal | Measure | Target Release/Milestone | Owning part |
|------|---------|---------------------------|--------------|
| Event-driven order notifications | OrderPlaced consumed by notifications with < 1s p95 lag | v1.2 | (orders, notifications) |
| Search index migration off catalog DB | catalog reads no longer hit search tables directly | v1.4 | catalog |
-->

<!-- e.g. (part altitude — the "catalog" part)
| Goal | Measure | Target Release/Milestone | Owning part |
|------|---------|---------------------------|--------------|
| Retire legacy XML feed ingestion | 0 XML-format imports in production logs | v2.0 | catalog |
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
→ **The system roadmap** (part altitude): `{DOCS_ROOT}/roadmap.md`

---

## Document Changelog

| Version | Date | Author | Changes |
|---------|------|--------|---------|
| 1.0 | {{date}} | {{author}} | Initial roadmap |
