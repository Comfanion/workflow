---
name: service-architecture
description: "Use when designing, describing, reviewing, or validating the INTERNAL architecture of ONE PART of a system — the part altitude. A part is whatever the system architecture declared its parts to be: a domain, a module, a service, a bounded context. Fire when the user wants to define the boundaries inside one part, pick its internal style (Layered, Hexagonal, Clean, Vertical Slices), record its technology/stack decisions, decide whether DDD/CQRS/Event Sourcing applies to it, or check that design against the PRD and NFRs. Trigger phrases: \"service architecture\", \"internal design\", \"service internals\", \"module internals\", \"how is the billing module built\", \"boundaries within X\", \"high-level design / HLD\", \"architect the X service\", \"layered / hexagonal / clean architecture\", \"vertical slices\", \"technology stack\", \"validate service architecture\". Writes `{DOCS_ROOT}/<parts term>/<name>/architecture.md`, one file per part — or, when the system does not divide into parts at all, contributes the same internal-design content to the root `{DOCS_ROOT}/architecture.md` rather than creating a second file. NOT for what the parts ARE, how the system divides, what each part owns, or how the parts talk to each other — that is one altitude up, `system-architecture`, which owns the root document. NOT for one module's detailed data model, API, or event contract — that is one altitude down, use `unit-writing`."
---

# Service Architecture

This document answers one question at one altitude: **how is a single part of the system built inside** so it satisfies its requirements and NFRs. It sits below the system architecture and above the per-module contracts:

- **`system-architecture`** owns the root document, `{DOCS_ROOT}/architecture.md`. It decides whether the system divides, what its parts are called, what each owns, and how they talk — don't make those decisions here.
- **This skill** designs the internals of one part: its style, its internal pieces, its data ownership, and its stack.
- **`unit-writing`** zooms into one module's data model, API, and events.

"Part" throughout means whatever the system architecture's **Parts term** row declared — domain, module, service, bounded context. Use that word in this document too; the platform picks no vocabulary and neither should you. If the root document declares no parts term, the system does not divide — see below.

Keep the altitudes apart. The most common mess is a single "architecture" document that mixes "there is an orders part and a catalog part talking over events" (system) with "the orders part uses hexagonal layering" (part). Those are different decisions, made at different times, often re-litigated for different reasons — designing them in one pile makes both worse. If the work is about what the parts are and how they interact, stop and use `system-architecture`.

The other common failure is designing in a vacuum — picking a fashionable pattern that traces to no real requirement. Every decision here must point back to something in the requirements or PRD; if it doesn't, it's speculation, and speculation is what makes architecture documents rot.

## Prerequisite: PRD, requirements, and the system architecture

Architecture satisfies requirements, so confirm a validated PRD (`{DOCS_ROOT}/prd.md`) and requirements (`{DOCS_ROOT}/requirements.md`) exist, and read them. The PRD's project classification sets how deep to go; the NFRs are what every decision must trace to.

Then read the root system architecture, `{DOCS_ROOT}/architecture.md`. It is not optional context — it fixes four things you design *within* and must not re-decide: the word for the parts, the capability this part owns, the data it owns, and its edges to sibling parts. Search the codebase and existing docs before re-designing something already settled.

`{DOCS_ROOT}` defaults to `docs/`; honor the project's configured docs location if one is set.

**Where this document goes:** `{DOCS_ROOT}/<parts term>/<name>/architecture.md`, one per part — e.g. `docs/modules/billing/architecture.md` for a system that declared "modules". **`{DOCS_ROOT}/architecture.md` is the system document, not this skill's output**; do not write a part's internals there while a per-part layer exists.

**When the part lives in its own repository:** the system architecture's inventory row says so. This document then lives in *that* repository, at the same path under its `{DOCS_ROOT}`, next to the code it describes. Level and repository are independent axes — being one repo over does not change the part's altitude; it only makes the paths back to the PRD, the requirements, and the root architecture cross-repo references.

**When the system does not divide:** the root document declares no parts term, there is no per-part layer, and this skill's content goes into `{DOCS_ROOT}/architecture.md` itself, alongside the system sections. Do not create a one-part directory to hold it — a lone `modules/the-app/architecture.md` duplicates the root document and drifts from it.

**Brownfield (describe AS-IS):** when the part already exists and no validated PRD does, the prerequisite becomes a codebase survey (`codebase-archaeology`). Document what *is* — the observed style, internal pieces, and data ownership — mark the artifact `provenance: inferred`, and record divergences from good practice as findings, not fixes. The onboarding review is what promotes it to `inferred-reviewed`.

## Depth scales with project size

| Size | Document depth | Diagrams | ADRs | Internal pieces |
|------|----------------|----------|------|-----------------|
| **TOY** | Core components only | C4 Component | None | Flat — no internal division |
| **SMALL** | Clear internal boundaries | + sequences | 2-3 | Flat components |
| **MEDIUM** | Complete internal design | + ER | 5-10 | 3-5 pieces, one unit doc per piece |
| **LARGE** | Multiple files OK | + state | 10-20 | 5-10 pieces |
| **ENTERPRISE** | Per-domain files | All | 20+ | 10+ bounded contexts |

For MEDIUM and above, each internal piece gets a unit document under `{DOCS_ROOT}/units/<name>/` (see `unit-writing`), in the same repository as this document. Reference it rather than inlining: `→ Unit: <name>`.

A part's internal pieces need not share the system's parts term. A system of "domains" may have a domain whose insides are called packages. Nesting is recursive, and each level names its own children.

## Choosing the internal style

Pick the simplest internal style that meets the constraints — driven by team size and domain complexity, not novelty. Justify it with an ADR (`adr-writing`); an unjustified style is the first thing validation flags. These are all structures *inside one part* — whether the system splits into separately deployed parts at all belongs to `system-architecture`.

| Style | Best for | Team | Complexity |
|-------|----------|------|------------|
| **Layered** | Simple CRUD, MVPs | 1-3 | Low |
| **Hexagonal** | Testable logic, many integrations | 3-10 | Medium |
| **Clean** | Complex domain, long-term | 5+ | Medium-High |
| **Vertical Slices** | Feature teams, rapid iteration | Any | Medium |

Patterns layer on top only when a requirement demands them — each adds cost, so adopt none speculatively:

- **CQRS** — when the read/write ratio exceeds ~10:1 or queries are complex. Avoid for simple CRUD; it doubles the model for no gain.
- **Event Sourcing** — when you need an audit trail or temporal queries. Avoid when current state is all you need.
- **Resilience patterns** (Circuit Breaker, Retry, Bulkhead, Timeout, Fallback) — when a call crosses a network boundary that can fail. Between pieces that only call each other in-process, the equivalent is a stated error contract, not a circuit breaker.

(If a requirement is pushing you toward splitting this part into separately deployable ones, a Saga across them, or a service mesh — that's a system-altitude decision. Capture it and take it to `system-architecture`.)

## Defining internal boundaries

The boundaries between this part's internal pieces are the highest-leverage decision, because they decide what can be built and changed independently. Four rules, each preventing a concrete failure:

- **Single responsibility** — one piece owns one business capability. A piece owning two becomes a merge battleground.
- **Clear data ownership** — exactly one piece owns each entity and its tables. This holds inside a shared database: sharing a schema is fine, sharing ownership of a table is not, because then no one can change it safely.
- **Explicit interfaces** — pieces talk through named contracts, not each other's internals. Otherwise a refactor in one silently breaks another.
- **Deliberate communication** — direct call or internal events; never one piece reaching into another's tables, which couples their schemas and defeats the boundary.

Verify the internal dependency graph is a DAG. A cycle (`A → B → C → A`) means the pieces can't be built, tested, or deployed independently — break it before the document is done.

## Document discipline

How the document is written matters as much as what it decides:

- **No code in an architecture doc.** Prose, tables, and diagrams only — no struct/field dumps, function signatures, SQL, or locking mechanics. Depth comes from boundaries, responsibilities, and data ownership, not pasted code; the detail lives in `unit-writing` and the code itself.
- **Use the declared parts term.** This document describes a module if the system declared modules — call it one, and don't fall back to "service" out of habit.
- **Name the pattern, link its ADR — don't re-decide it here.** When the design adopts a style or pattern, name it and link the `adr-writing` record that justifies it; the ADR holds the *why*. Restating the rationale inline lets the two drift.
- **Reference, don't restate.** The system landscape, the contracts to sibling parts, and the project standards are owned elsewhere (`system-architecture`, `standards`) — link them, don't copy them in, or this document rots the moment they change.
- **Mark realized vs planned.** Where the design describes a target state not yet built, label it (MVP vs target). A planned thing shown as real is the costliest error at this altitude.

## How to write it

1. Read the PRD, the requirements, and the root system architecture; confirm they're validated. Note the declared parts term and this part's row in the inventory.
2. Load `references/template.md` when you start — it carries the section structure, the ASCII C4 Component skeleton, and a worked MEDIUM example.
3. Fill every `{{placeholder}}` and rename the headings to this part's own vocabulary; remove sections that don't apply rather than leaving them empty.
4. Write a Decision Summary table (Category | Decision | Rationale) and an ADR per major decision — the rationale stops the next person relitigating it.
5. Map every NFR this part must meet to concrete architectural support in the NFR Compliance section. An NFR with no support is a requirement you're silently dropping.
6. Write to `{DOCS_ROOT}/<parts term>/<name>/architecture.md` — in this part's own repository if the inventory says it lives there. If the system does not divide into parts, write this content into `{DOCS_ROOT}/architecture.md` instead.
7. After the design settles, fill the Module and Arch § columns back in `{DOCS_ROOT}/requirements.md` so each requirement traces to where it's satisfied.

## Validating

Validation is the same skill from the other side — run it before epics are created, or when asked to review a part's architecture. The PRD must be validated first. Work through `references/checklist.md` and produce a **PASS / WARN / FAIL** verdict saved to `{DOCS_ROOT}/validation/service-architecture-validation-<date>.md`. The checks that catch the most real problems:

- **PRD coverage** — every functional area this part owns has an internal home; every P0/P1 it's responsible for maps to a piece.
- **NFR compliance** — every NFR has concrete, documented support (caching for latency, HA for uptime). "We'll handle performance" is a FAIL; name the mechanism.
- **Internal quality** — each piece has a single responsibility, owns specific entities, documents its events, and defines its interface.
- **No circular dependencies** — the internal graph is a DAG. A cycle is a hard FAIL.
- **Style compliance** — the chosen style is justified by an ADR, dependency direction follows it, business logic is isolated from infrastructure; aligns with `{DOCS_ROOT}/standards/coding.md` (and `database.md` / `api.md` where this part exposes those surfaces).
- **ADR quality** — major decisions each have Context, Decision, Alternatives, Consequences, status.
- **Altitude check** — the document is about THIS part's internals. If it's deciding what the parts are or how they interconnect, that content belongs in `{DOCS_ROOT}/architecture.md`.

Name each failing check with a concrete fix ("NFR-005: no caching strategy for the < 200ms target — add one"; "Orders → Catalog → Orders cycle — invert the dependency"). On PASS, the part is ready for epic creation; on WARN/FAIL, fix and re-check.

## Roles

Written for whoever holds the architecture role (on a team, the architect; solo, you). Reviewed and approved by the project owner — the author does not approve their own design. Upstream it consumes the PRD, the requirements, and the system architecture; downstream the planning role turns it into epics and the developer codes against its internal contracts.
