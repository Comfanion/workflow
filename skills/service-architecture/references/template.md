---
type: service-architecture                    # controlled vocab — primary filter for agents
title: {{part}} — Architecture
description: {{one line — what this part is and why it exists}}
domain: {{the capability this part owns}}     # dedup axis: one architecture document per part
status: draft                                 # draft | approved | deprecated | superseded
tags: [{{tag}}, {{tag}}]                       # free-form filter labels (e.g. catalog, payments)
id: ARCH-001
version: 1.0
timestamp: {{YYYY-MM-DDThh:mmZ}}                 # OKF timestamp — last meaningful change
related: [docs/PRD.md, docs/architecture.md]  # cross-links; surfaces siblings, prevents orphan duplicates
---

# {{part}} — Architecture

> This is ONE part's internals. Write it to
> `{DOCS_ROOT}/<parts term>/{{part}}/architecture.md`, where `<parts term>` is
> the word the system architecture declared (`{DOCS_ROOT}/architecture.md`, §1) —
> `modules`, `domains`, `services`, `contexts`. Use that same word throughout
> this document instead of "service".
>
> If this part's code lives in its own repository, this document lives there,
> next to that code, at the same path under that repository's `{DOCS_ROOT}` —
> and the system architecture's inventory row points at it. Being in another
> repository does not change the part's level in the system.
>
> The system architecture is what constrains this document: the capability this
> part owns, the data it owns, and its edges to other parts are decided there.
> Read it first and design inside those boundaries; do not re-decide them here.

## Executive Summary

{{part}} is a {{type}} for {{purpose}}. It handles {{core_capabilities}}.

**Architecture Pattern:** {{pattern}} — {{why_this_pattern}}

**Internal structure** — how this part divides inside (use this part's own word for
its pieces; nesting is recursive and its internal pieces need not share the
system's parts term):
1. **{{group_1}}** ({{N}} {{pieces}}) — {{description}}
2. **{{group_2}}** ({{N}} {{pieces}}) — {{description}}

**Critical Business Rules:**
- {{rule_1}}
- {{rule_2}}

**Scale:**
- **MVP:** {{scale}}
- **Growth:** {{scale}}

<!-- e.g.
TaskFlow is a task management platform for distributed teams.

**Architecture Pattern:** Modular Monolith — one deployable, hard internal boundaries; no requirement yet asks for parts that scale or fail separately

**Internal structure:**
1. **Task Domain** (2 modules) — Task CRUD, assignments, status workflow
2. **Team Domain** (2 modules) — Users, roles, permissions

**Critical Business Rules:**
- One task = one assignee (no shared ownership)
- Status transitions: todo → in_progress → done
-->

---

## Decision Summary

| Category | Decision | Rationale |
|----------|----------|-----------|
| Architecture | {{decision}} | {{why}} |
| Database | {{decision — the store this part owns, or the shared store and the tables it owns in it}} | {{why}} |
| Communication | {{decision — how its internal pieces talk, and how it is reached from outside}} | {{why}} |

<!-- e.g.
| Architecture | Modular Monolith | Team size, deployment simplicity |
| Database | PostgreSQL | ACID needed, team expertise |
| Communication | REST sync + Kafka async | REST for queries, Kafka for events |
-->

---

## Context

Everything outside this part that it touches — sibling parts of the system and
external systems alike.

```
  {{neighbour_or_external_1}}   {{neighbour_or_external_2}}
          │                     │
          ▼                     ▼
┌─────────────────────────────────────────┐
│                {{part}}                  │
│                                          │
│  ┌──────────┐ ┌──────────┐ ┌──────────┐ │
│  │{{piece_1}}│ │{{piece_2}}│ │{{piece_3}}│ │
│  └──────────┘ └──────────┘ └──────────┘ │
│                                          │
└─────────────────────────────────────────┘
          │                     │
          ▼                     ▼
     {{storage_1}}         {{storage_2}}
```

---

## Internal Structure

> Rename this heading and the ones under it to this part's own word for its
> internal pieces — "Modules", "Packages", "Domains", "Slices". Repeat the block
> below once per piece.

### {{Group_1}} ({{N}} {{pieces}})

#### {{Piece_1}}

**Purpose:** {{single_responsibility}}

**Components:**

| Component | Responsibilities | Storage it owns |
|-----------|-----------------|-----------------|
| {{component}} | {{what_it_does}} | {{tables / collections — or "none, stateless"}} |
| {{component}} | {{what_it_does}} | {{tables / collections}} |

**Database Schema:**
```
{{table_1}}    # {{fields_description}}
{{table_2}}    # {{fields_description}}
```

**Events:**
- **Produces:** {{event_1}}, {{event_2}}
- **Consumes:** {{event_1}}

**Notes:**
- {{important_detail}}

<!-- e.g.
#### Task Module

**Purpose:** Task lifecycle management — CRUD, assignments, status transitions

**Components:**

| Component | Responsibilities | Storage it owns |
|-----------|-----------------|-----------------|
| tasks | Task CRUD, validation | `tasks` (PostgreSQL) |
| assignments | User-task linking | `task_assignments` (PostgreSQL) |
| workflow | Status transitions | `task_history` (PostgreSQL) |

**Database Schema:**
```
tasks           # id, title, description, status, assignee_id, due_date
task_history    # task_id, field, old_value, new_value, changed_at
```

**Events:**
- **Produces:** TaskCreated, TaskUpdated, TaskAssigned, StatusChanged
- **Consumes:** UserDeactivated (to reassign tasks)

**Notes:**
- Status flow: todo → in_progress → done (configurable per workspace)
-->

---

## Data Architecture

### Storage by internal piece

| {{Piece}} | Primary store | Cache | Other |
|-----------|---------------|-------|-------|
| {{piece}} | {{db — name the tables it owns if the store is shared}} | {{cache}} | {{other}} |

> One owner per table, whether or not the pieces share a database. If two
> pieces write the same table, one of them is reaching past a boundary — say
> which one owns it and how the other gets its writes done.

### Key Entity Relations

```
{{entity_1}} ──< {{entity_2}}
      │
      └──── {{entity_3}}
```

---

## Integration

### Outside this part

Sibling parts of the system and third-party systems. For a sibling, the contract
is already fixed by `{DOCS_ROOT}/architecture.md` §5 — reference it, don't restate it.

| Counterparty | Sibling part / external | Mechanism | Direction | Purpose |
|--------------|------------------------|-----------|-----------|---------|
| {{name}} | {{which}} | {{in-process interface \| REST \| gRPC \| broker topic}} | In/Out | {{purpose}} |

**Notes:**
- {{integration_detail}}

### Inside this part

| From | To | Method | When |
|------|-----|--------|------|
| {{piece}} | {{piece}} | {{direct call \| in-process event \| REST/Kafka if these pieces are deployed apart}} | {{trigger}} |

> The internal dependency graph must be a DAG. A cycle here means these pieces
> cannot be built or tested independently.

---

## Cross-Cutting Concerns

### Security
| Concern | Implementation |
|---------|---------------|
| AuthN | {{approach}} |
| AuthZ | {{approach}} |

### Observability
- **Logging:** {{tool}}
- **Metrics:** {{tool}}
- **Tracing:** {{tool}}

### Error Handling

The HTTP column applies where this part exposes an HTTP API. Where it is reached
by in-process call instead, replace it with what the caller actually receives —
exception type, error value, or result variant.

| Error Type | HTTP | Strategy |
|------------|------|----------|
| Validation | 400 | Return field errors |
| Not Found | 404 | Return with message |
| Business Rule | 422 | Return error code |

---

## NFR Compliance

| NFR | Requirement | How Addressed |
|-----|-------------|---------------|
| NFR-001 | {{requirement}} | {{solution}} |

---

## References

→ PRD: `{DOCS_ROOT}/PRD.md`
→ Requirements: `{DOCS_ROOT}/requirements.md`
→ System architecture: `{DOCS_ROOT}/architecture.md`
→ ADRs: `{DOCS_ROOT}/architecture/adr/`
→ Unit docs for this part's pieces: `{DOCS_ROOT}/units/<name>/`
→ Diagrams: `{{path}}`

If this part is documented in its own repository, the four paths above point at
the system's repository, not this one — write them as `<repo>/<path>`.
