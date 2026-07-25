---
type: roadmap                                 # controlled vocab — primary filter for agents
title: "{{project}} — {{Altitude}} Roadmap"
description: {{one line — what horizon this roadmap covers and for what altitude}}
altitude: {{system|service}}                   # system = cross-service goals; service = one service's own goals
service: {{service-name or blank at system altitude}}
domain: {{product/domain name}}                # dedup axis: one roadmap per altitude+service
status: draft                                  # draft | approved | deprecated | superseded
tags: [{{tag}}, {{tag}}]
id: ROADMAP-{{SYSTEM or service-slug}}-001
version: 1.0
timestamp: {{YYYY-MM-DDThh:mmZ}}                # OKF timestamp — last meaningful change
author: {{author}}
related: [docs/prds/{{slug}}/PRD.md]            # cross-links; prevents orphan duplicates
---

# {{project}} — {{Altitude}} Roadmap

---

## Classification

> **Purpose:** States the size this roadmap was written under, and why this altitude applies.
> See the size table in `roadmap` SKILL.md for the size → altitude mapping.

| Attribute | Value |
|-----------|-------|
| **Size** (from PRD) | {{size}} |
| **Altitude** | {{system — cross-service goals \| service — one service's goals}} |
| **Owning service** (service altitude only) | {{service-name}} |
| **Why this altitude applies** | {{one line — e.g. "3 independently deployable services (see architecture/system.md)" or "service carries goals beyond its current PRD"}} |

<!-- e.g. (system altitude)
Size: medium | Altitude: system | Owning service: (spans orders, catalog, notifications)
Why: 3 services (architecture/system.md); catalog cannot start its search-index goal until orders ships the OrderPlaced contract.
-->

---

## Goals

> Every row must be measurable and dated to a release or milestone. An undated aspiration belongs in the PRD's vision, not here.

| Goal | Measure | Target Release/Milestone | Owning Service |
|------|---------|---------------------------|-----------------|
| {{goal_1}} | {{how success is measured}} | {{release or milestone}} | {{service, or blank if system-wide}} |
| {{goal_2}} | {{how success is measured}} | {{release or milestone}} | {{service, or blank if system-wide}} |

<!-- e.g. (system altitude)
| Goal | Measure | Target Release/Milestone | Owning Service |
|------|---------|---------------------------|-----------------|
| Event-driven order notifications | OrderPlaced consumed by notifications with < 1s p95 lag | v1.2 | (orders, notifications) |
| Search index migration off catalog DB | catalog reads no longer hit search tables directly | v1.4 | catalog |
-->

<!-- e.g. (service altitude — "catalog")
| Goal | Measure | Target Release/Milestone | Owning Service |
|------|---------|---------------------------|-----------------|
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

→ **PRD:** `{DOCS_ROOT}/prds/<slug>/PRD.md`
→ **System architecture** (system altitude): `{DOCS_ROOT}/architecture/system.md`
→ **Service architecture** (service altitude): `{DOCS_ROOT}/architecture/<service>.md`

---

## Document Changelog

| Version | Date | Author | Changes |
|---------|------|--------|---------|
| 1.0 | {{date}} | {{author}} | Initial roadmap |
