---
name: system-architecture
description: "Use when designing or reviewing the architecture of a system AS A WHOLE — what it is, whether and how it divides into parts, what each part owns, how the parts communicate, and where it all runs. This writes the ROOT architecture document, `{DOCS_ROOT}/architecture.md`, and it applies at EVERY project size — a TOY single-binary app has a system architecture just as an enterprise landscape does. How many parts there are, and whether they are deployed separately, is a question this document ANSWERS; it is not a precondition for using this skill. Fire when the user is choosing monolith vs modular monolith vs microservices vs event-driven, naming the parts a system divides into (domains, modules, services, bounded contexts) and what each owns, defining how those parts communicate (in-process call, in-process event, REST/gRPC, broker), assigning data ownership across them, or planning system-wide cross-cutting concerns (auth, observability, resilience, consistency). Trigger phrases: \"system architecture\", \"architect this system\", \"how should this be structured\", \"monolith or microservices\", \"modular monolith\", \"what modules should we have\", \"service landscape\", \"boundaries between X and Y\", \"who owns this data\", \"deployment topology\", \"platform architecture\", \"event-driven\". NOT for the internals of ONE part of a system — its internal style, its own pieces and layers — that is `service-architecture`, which writes that part's own architecture document one level down. NOT for one endpoint, module contract, or data model (use `unit-writing`, `api-design`, `database-design`)."
---

# System Architecture

This document answers one question at the highest altitude: **what is this system, how does it divide, and how do the pieces fit together** to satisfy the requirements and NFRs.

It is the root architecture document — `{DOCS_ROOT}/architecture.md` — and every project has one, at every size. A TOY project's system architecture is short and says the system does not divide; an enterprise system's is long and names twenty parts across six repositories. Both are the same document answering the same questions at different depths. There is no size at which this skill does not apply, and there is no `architecture/system.md` — the root file *is* the system architecture.

Keep this altitude separate from a part's internals. Deciding "there is an orders part and a catalog part, and orders emits an OrderPlaced event the catalog consumes" is a *system* decision. Deciding "the orders part uses hexagonal layering with these packages" is that *part's* decision (`service-architecture`). Mixing them in one document makes both worse — the map gets buried in internal detail, and each part's design gets entangled with its neighbours'.

## The parts term — the project's word, never the platform's

A system divides into parts, recursively. **What those parts are called is the project's decision.** Domains, modules, services, bounded contexts, components — this platform does not pick one, and neither should you on the project's behalf.

The document declares it in the **Parts term** row of §1 (`references/template.md`). That row is load-bearing, not a formality:

- Every later section of the document uses that word instead of "service". Rename the section headings and table columns to match — "Module Inventory", "Communication Between Modules".
- It names the directory each part's documents live in: `{DOCS_ROOT}/<parts term>/<name>/architecture.md`.
- The platform reads it back and records it in `project-state.yaml` as `parts_term`, so downstream skills resolve the same paths.

Two consequences to get right:

- **Leave the row out when the system has no parts.** Then this document is the whole architecture, there is no per-part layer, and the internal-design content that `service-architecture` would put in a part's own file goes into this file instead. Do not invent a one-part directory — a lone `modules/the-app/architecture.md` duplicates the root document and drifts from it.
- **Changing the word later renames directories and breaks every link into them.** Decide it once, alongside the topology, and record both in the same ADR.

A part is one addressable piece of the system that owns its own documents. It is *not* necessarily a service: a modular monolith divides into modules, and one domain may contain several services.

**Level and repository are independent axes.** A part's documents may live in a different repository — a service documented next to its own code — while still sitting at the same level in the system. The inventory row records where; being one repo over neither promotes nor demotes a part.

## Depth scales with size — the document does not

Reuse the PRD's project-size classification; do not invent a second scheme. The size shapes how much this document says, not whether it exists.

| Size | Does the system divide into parts? | Per-part architecture documents |
|------|-----------------------------------|---------------------------------|
| **TOY** | Usually not — leave the Parts term row out | None; this document is the whole architecture |
| **SMALL** | Often not. If it does: 2-3 parts, inside one deployable | Only for a part with substantial internals of its own |
| **MEDIUM** | Yes — typically 3-5 parts, usually still one deployable | One per part |
| **LARGE** | Yes — 5-10 parts, some deployed separately | One per part |
| **ENTERPRISE** | Yes — 10+, separately deployed and often separately owned | One per part, frequently in that part's own repository |

These are the shapes that usually fit, not a decision procedure. The drivers below are what actually decide.

## Topology — decide deliberately, and record it here

The split decision is the most expensive one to reverse, so make it on evidence, not fashion. Every boundary between separately deployed parts adds network calls, partial-failure modes, distributed-data problems, and operational overhead — adopt one only when a requirement pays for it.

| Topology | Use when | Cost |
|----------|----------|------|
| **Single part (monolith)** | One team, shared data, no independent-scaling need | Low — the default until a pressure below applies |
| **Modular monolith** | One deployable, but strong internal boundaries wanted | Low-Medium |
| **Microservices** | Independent scaling, multiple autonomous teams, fault isolation | High — distributed data, network failure, ops |
| **Event-driven / messaging** | Async workflows, decoupling producers from consumers, spiky load | Medium-High — eventual consistency, message infra |

Justify the chosen topology with a system-level ADR (`adr-writing`). "We used microservices" with no requirement behind it is the first thing validation flags — and so is a split into modules that no requirement asked for.

## Prerequisite: PRD and requirements first

Confirm a validated PRD (`{DOCS_ROOT}/prd.md`) and requirements (`{DOCS_ROOT}/requirements.md`) exist, and read them. `{DOCS_ROOT}` defaults to `docs/`; honor the project's configured docs location if one is set.

The shape of the system is driven by the NFRs above all — independent scaling, team autonomy, fault isolation, and data-sovereignty requirements are what justify separately deployed parts. If none of those pressures exist, the right answer is often one part, and you should say so rather than inventing distribution.

Write the result to `{DOCS_ROOT}/architecture.md`. Each part that has its own internals then gets `{DOCS_ROOT}/<parts term>/<name>/architecture.md` via `service-architecture` — in this repository, or in that part's own repository when the inventory says so.

## What this document defines

- **The parts inventory** — the parts term, then each part, the one business capability it owns, whether it is deployed separately or with the rest, and where its own documents live. One part owns one capability; two capabilities in one part is a split waiting to happen, and one capability spread across two is a distributed monolith. That rule is about ownership, so it holds for modules inside one binary exactly as it does for services.
- **Data ownership across parts** — exactly one part owns each piece of data; others read it through that part's interface, never by querying its tables. For separately deployed parts this also means no shared database. For parts inside one deployable a shared database is normal and expected — what survives is the access path, plus a written record of which part owns which tables.
- **Communication between parts** — for each edge: sync or async, and the mechanism (in-process call, in-process event bus, REST/gRPC, broker topic). Name the contract either way — the exported interface for an in-process part, the wire protocol and schema for a deployed one. Timeouts, retries and circuit breakers answer a *network* failing mid-call; fill them only for edges that cross one, and state the error contract instead for in-process edges. Verify the graph of parts is a DAG.
- **Deployment topology** — what actually ships, and as how many units. "One unit" is a complete answer; write it in one line rather than inventing units that do not exist.
- **System-wide cross-cutting concerns** — authentication/authorization and where it is enforced, observability (tracing and log correlation across parts), and how consistency is handled. "One transactional store, no eventual consistency" is a valid and welcome answer.

Use C4 Context and Container diagrams (`diagram-creation`) for the map; the detailed internals belong to each part's own document.

## Document discipline

Read as authoritative by every team, so how it's written matters as much as what it decides:

- **No code in an architecture doc.** Prose, tables, and diagrams only — no field dumps, signatures, SQL, or transaction mechanics. Depth comes from decomposition, responsibilities, contracts, and flows, not pasted code.
- **Use the declared parts term, everywhere.** A document that declares "modules" and then says "service" in three tables has two vocabularies, and readers will assume they mean different things.
- **Name the pattern, link its ADR — don't re-decide it here.** Name the chosen topology and patterns and link the `adr-writing` records that justify them; the map is not the decision. Defining the rule inline lets the two drift.
- **Reference, don't restate.** Each part's internals (`service-architecture`) and the project standards (`standards`) are owned elsewhere — link them, don't copy them in.
- **Mark realized vs planned.** Label what's built vs what's targeted, per part and per edge. A planned thing shown as real is the worst error at this altitude.
- **Never invent — read the real source first.** A part, edge, contract, event, or stack entry goes in only if the requirements, the existing docs, or the code actually have it. Capture undecided points as open questions with an owner rather than asserting a resolution.

## How to write it

1. Read the PRD and requirements; confirm validated.
2. Load `references/template.md` when you start — it carries the section layout, the C4 Context/Container skeleton, and the Parts term row.
3. Decide and justify the topology with an ADR before drawing any boundary.
4. Decide whether the system divides at all. If it does, fill the **Parts term** row with the project's own word and use that word for the rest of the document; if it does not, leave the row out and say so explicitly.
5. Define the parts inventory, data ownership, and the contracts between parts; verify the graph has no cycle.
6. Map system-level NFRs (scaling, availability, fault isolation) to concrete topology support.
7. Write to `{DOCS_ROOT}/architecture.md`. Then, for each part with internals worth documenting, design them with `service-architecture` into `{DOCS_ROOT}/<parts term>/<name>/architecture.md`. If the system does not divide, `service-architecture` applies to this same file instead — there is no second document.

## Validating system architecture

Run before per-part design or epics, or when asked to review the architecture. Work through `references/checklist.md` and produce a **PASS / WARN / FAIL** verdict at `{DOCS_ROOT}/validation/system-architecture-validation-<date>.md`. Highest-value checks:

- **The parts term is declared** — or the document states the system does not divide. An inventory whose rows have no declared name is the gap that makes every downstream path ambiguous.
- **Every boundary is justified** — each part traces to a real driver: independent scaling, team autonomy, fault isolation, a domain boundary, or a differing rate of change. A boundary with no driver → WARN.
- **Single data owner** — no two parts own the same data. A violation is a hard FAIL. A shared database is a FAIL only between *separately deployed* parts; inside one deployable, the FAIL is failing to record which part owns which tables.
- **Contracts defined** — every edge names its mechanism, its contract, and sync/async. Transactions spanning parts have an explicit story: one DB transaction inside a deployable, a Saga across separately deployed parts.
- **No cycle** — the graph of parts is a DAG.
- **NFR support** — system NFRs map to topology decisions, not hand-waving. "Scales as one unit" is concrete; "we'll scale as needed" is not.
- **Altitude check** — the document stays at system level; a part's internals belong in its own document.

Name each failing check with a concrete fix. On PASS, proceed to per-part `service-architecture`; on WARN/FAIL, fix and re-check.

## Roles

Written for whoever holds the architecture role (on a team, the architect; solo, you). Reviewed and approved by the project owner. Upstream it consumes the PRD and requirements; downstream it constrains every `service-architecture` document — its parts term, contracts, and data-ownership rules are the boundaries each part designs within.
