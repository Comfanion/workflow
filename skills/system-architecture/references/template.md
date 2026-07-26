---
type: system-architecture                     # controlled vocab — primary filter for agents
title: {{system}} — System Architecture
description: {{one line — the system landscape this doc maps}}
domain: {{system/platform name}}              # dedup axis: one system-architecture per system
status: draft                                 # draft | approved | deprecated | superseded
tags: [{{tag}}, {{tag}}]                       # free-form filter labels
id: SYS-ARCH-001
version: 1.0
timestamp: {{YYYY-MM-DDThh:mmZ}}                 # OKF timestamp — last meaningful change
related: [docs/PRD.md]                        # cross-links; prevents orphan duplicates
---

# {{system}} — System Architecture

> Write to `{DOCS_ROOT}/architecture.md`. This IS the system architecture — the
> root document, not one item inside an `architecture/` directory.
>
> Each part's own internals live in `{DOCS_ROOT}/<parts term>/<name>/architecture.md`,
> where `<parts term>` is the word declared below.

---

## 1. Overview

One paragraph: what the system does, the chosen topology, and why.

**Topology:** monolith | modular monolith | microservices | event-driven (justified in ADR-{{N}})

### How this system divides

| Field | Value |
|---|---|
| **Parts term** | {{domains \| modules \| services \| contexts \| components}} |

Fill the row with the word THIS system actually uses for its parts, and use that
word for the rest of this document. It is a design decision, not a formality: it
names the directory each part's documents live in
(`{DOCS_ROOT}/<parts term>/<name>/`), and the platform records it in
`project-state.yaml`. Leave the row out only when the system has no parts to
divide into — then this document is the whole architecture and there is no
per-part layer at all.

A part is one addressable piece of the system that owns its own documents. It is
not necessarily a service: a modular monolith divides into modules, and one
domain may contain several services.

## 2. Context (C4 — Level 1)

```
[External users / systems] ──▶ [ {{system}} ] ──▶ [external dependencies]
```

Who/what uses the system and what it depends on. (See diagram-creation for the diagram file.)

## 3. Parts Inventory

> Rename this heading and the first column to the parts term declared in §1 —
> "Module Inventory" / "Module", "Domain Inventory" / "Domain", and so on.
> Delete this whole section if §1 declares no parts term: the system does not
> divide, and §§4-5 below then describe the one part there is.

| Part | Owns (one capability) | Why it is a separate part | Deployed | Docs |
|------|----------------------|---------------------------|----------|------|
| {{name}} | {{capability}} | {{driver: independent scaling / team autonomy / fault isolation / domain boundary / rate of change}} | separately \| with the rest of the system | `{DOCS_ROOT}/<parts term>/{{name}}/architecture.md` |

> One capability per part. No part owns two; no capability spans two. That rule
> holds whether the part is a separately deployed service or a module compiled
> into one binary — it is about ownership, not about deployment.
>
> **Deployed** decides which questions below apply to that part. A part that
> ships with the rest of the system answers no network question: no protocol, no
> timeout, no per-part database.
>
> **Docs** is where that part's own architecture document lives. Normally that
> is this repository, under the parts-term directory. If the part is documented
> next to its own code in another repository, write that repository's name and
> the path inside it — the level of the part and the repository holding it are
> independent, and a part one level down may still live one repo over.

## 4. Data Ownership

| Data / Entity | Owning part | Read by | How others access |
|---------------|-------------|---------|-------------------|
| {{entity}} | {{part}} | {{parts}} | {{part}}'s API / events — never its tables directly |

> Exactly one owner per datum, at every topology. Name the owner even when
> every part shares one database — "who is allowed to write this table" needs an
> answer whether or not a network sits between the parts.
>
> **Separately deployed parts:** no shared database. Two services on one
> schema cannot change it independently, which is the coupling the split was
> supposed to remove.
> **Parts inside one deployable:** one database is normal and expected. The
> rule that survives is the access path — a part reads another part's tables
> through the owning part's interface, not with its own query. Record the
> owned tables (or schemas) per part here so a reviewer can check that.

## 5. Communication Between Parts (C4 — Level 2, Container)

> Rename to match the parts term ("Communication Between Modules").

| From → To | Sync/Async | Mechanism and contract | Failure handling |
|-----------|-----------|------------------------|------------------|
| {{A}} → {{B}} | sync | {{in-process call to B's exported interface \| REST/gRPC — contract `{{name}}`}} | {{the error the callee returns and what A does with it \| timeout + retry / circuit breaker}} |
| {{A}} → {{C}} | async | {{in-process event bus \| broker topic `{{topic}}`}} — event `{{EventName}}` | at-least-once; idempotent consumer |

> Every edge names a contract, whatever the mechanism: for an in-process part
> that is the exported interface (the package's public API), for a deployed one
> the wire protocol and its schema. An edge with no named contract is a part
> reaching into another part's internals.
>
> Timeout, retry and circuit breaker are answers to a network failing mid-call —
> fill them only for edges that cross a network. For an in-process edge, put the
> error contract in that column instead.
>
> Check the graph of parts for cycles. A cycle between services blocks
> independent deploy; a cycle between modules blocks independent build and test.
> Either way, break it before this document is done.

Transactions spanning parts: {{one database transaction (parts in one deployable) \| Saga choreography/orchestration (separately deployed parts) \| none — no transaction spans parts}}.

## 6. Deployment Topology

What actually ships, and as how many units. If the system ships as one unit,
say that in one line and move on — do not invent units that do not exist. For
separately deployed parts: where each runs, its scaling unit, and the network
boundaries between them (those boundaries are where §5's resilience patterns are
required). (Deployment diagram for LARGE+.)

## 7. System-wide Cross-Cutting Concerns

- **AuthN/AuthZ:** {{approach}} — {{where it is enforced: gateway, shared middleware, per-part check}}
- **Observability:** {{tracing / log correlation across parts}}
- **Consistency:** {{where eventual consistency is accepted and why — "none, one transactional store" is a valid answer}}

## 8. System NFR Compliance

| NFR | System-level support |
|-----|----------------------|
| {{scaling}} | {{which part scales independently and how — or "the system scales as one unit"}} |
| {{availability}} | {{HA/failover topology}} |
| {{fault isolation}} | {{what contains a failure: separate processes, bulkheads, or an in-process boundary such as a timeout/circuit around one module}} |

## 9. Decision Summary

| Category | Decision | Rationale | ADR |
|----------|----------|-----------|-----|
| Topology | {{monolith \| modular monolith \| microservices \| event-driven}} | {{driver}} | → ADR-{{N}} |
| Parts term | {{the word from §1}} | {{why the system divides this way}} | → ADR-{{N}} |
| Messaging | {{sync calls \| in-process events \| broker}} | {{driver}} | → ADR-{{N}} |

## 10. References

→ PRD: `{DOCS_ROOT}/PRD.md`
→ Requirements: `{DOCS_ROOT}/requirements.md`
→ Per-part architecture: `{DOCS_ROOT}/<parts term>/<name>/architecture.md`, one per
row of §3 — except the rows whose **Docs** cell points at another repository;
link those by repository and path.
