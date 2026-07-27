---
name: unit-writing
description: "Use when the user wants to document ONE architectural unit — a module, domain, service, or entity — by writing its spec layer: an index, a data model, an API surface, and event schemas. Fires on phrases like \"write unit docs\", \"document the billing module\", \"spec out the auth domain\", \"capture the service contract for X\", \"write the data model for the Order domain\", \"define the API surface for payments\", \"create an event schema\", \"write a unit index / boundaries table\", \"what does this module own and expose\", or \"document the User entity\". Unit docs are the MEDIUM-and-larger artifact — one unit per folder, one concern per file; for TOY/SMALL projects, skip them and keep the design in the PRD and architecture document. This skill is the **spec layer** of the pipeline: it sits one level below `service-architecture` (which covers a whole service's internals across all its units) and one level above `decomposition` (which cuts documented scope into epics and stories). Do NOT use this skill for: whole-system or whole-service architecture → `service-architecture`; a single endpoint or route design → `api-design`, which writes its spec into the `api/` directory this skill locates (this skill owns *where* it lands; that one owns *the contract in it*); designing a schema itself — normalization, constraints, indexing, migrations → `database-design`, which writes its result into the `data-model.md` this skill locates and shapes (this skill owns *where* a data model lives; that one owns *the design in it*); backlog breakdown into epics/stories → `decomposition`; or writing the PRD. If a request says \"document a service\" without naming a specific module/domain/entity, default to `service-architecture`."
---

# Unit Writing

A unit document is the detailed contract for a single architectural unit — what it owns, the data it stores, the API it exposes, and the events it emits or consumes. Where the architecture document describes the system as a whole, unit docs zoom in on one module or domain so an implementer can build it without guessing.

**Unit docs are the spec layer of the pipeline.** They sit between `service-architecture` (one service's internals) and `decomposition` (cutting scope into epics and stories). When unit docs exist for the scope being decomposed, `decomposition` reads them as the technical basis — API contracts, data shapes, event schemas — so stories inherit concrete signatures instead of invented ones. Skipping unit docs for MEDIUM+ projects is what produces "stories that don't fit together" — each story was cut against a different mental model of the same module.

The core discipline is **one concern per file, one unit per folder**. The reason is mechanical, not aesthetic: these files are read back by agents and retrieval tools, so a focused file under ~400 lines retrieves cleanly while a sprawling everything-file buries the answer. When a file outgrows its concern, split it — never stretch it.

## When to write unit docs at all

Unit docs are a MEDIUM-and-larger artifact. The project classification in the PRD decides this:

| Size | Unit docs? |
|------|------------|
| TOY, SMALL | No — keep the design in the PRD and architecture document |
| MEDIUM | Yes — one unit per module |
| LARGE | Yes — full unit coverage per domain |
| ENTERPRISE | Yes — audit-ready, every unit documented |

If someone asks for unit docs on a TOY or SMALL project, say so and point them at the architecture document instead — separate unit files there add navigation cost without adding clarity.

## Pick the unit type first

Everything downstream depends on naming the unit type correctly, because the type sets which files are required and where the folder lives. Choose the smallest type that fits — don't promote an entity to a module because it feels important.

| Type | Use for | Examples |
|------|---------|----------|
| **Module** | A bounded context, the largest scope | catalog, auth, billing |
| **Domain** | A business-concept grouping | Order, Payment, Identity |
| **Service** | A stateless unit with a clear API | a notification service |
| **Entity** | A core data object | User, Product, Invoice |
| **Feature** | A cross-cutting capability | search, import |

Types nest: a module can contain services and domains; a service can contain domains and entities; a domain can contain entities; an entity is a leaf. Let the real structure decide the nesting — don't invent a module wrapper for a single domain.

Do **not** create a unit for value objects, DTOs, or internal implementation details. They are not contracts anyone integrates against, so a separate file for them is pure overhead — describe them inline in the parent unit instead.

## Folder layout

Units live under `{DOCS_ROOT}/units/`. `{DOCS_ROOT}` defaults to `docs/` at the project root; honor the project's configured docs location if one is set.

A unit sits one level below a part of the system. When the part it belongs to is documented in its own repository (the system architecture's inventory says where), its units live under that repository's `{DOCS_ROOT}/units/` — next to the part they describe, not in the system's repository.

```
{DOCS_ROOT}/units/
└── modules/
    └── billing/
        ├── index.md
        ├── data-model.md
        ├── api/
        │   └── subscriptions.yaml
        ├── services/
        │   └── payment-gateway/
        │       ├── index.md
        │       └── api/
        └── domains/
            └── subscription/
                ├── index.md
                └── entities/
                    └── plan.md
```

Placement by type:

- **Module** → `modules/{name}/` — requires `index.md` and `data-model.md`; add `api/`, `events/`, `services/`, `domains/` as the module needs them.
- **Service** → `services/{name}/` standalone, or `modules/{m}/services/{name}/` when module-specific — requires `index.md`; add `api/` and `data-model.md` if it has them.
- **Domain** → `domains/{name}/` (rare standalone) or `modules/{m}/domains/{name}/` — requires `index.md` and `data-model.md`; add `entities/` as needed.
- **Entity** → always inside its domain, as `entities/{entity}.md`.

Give a unit its own folder when it has its own API, events, or multiple children. Keep it a single file when it is a simple entity with no children and under ~200 lines — a folder for one short file is friction with no payoff.

Naming: folders are kebab-case and lowercase (`modules/billing/`); files are `index.md`, `data-model.md`, `{resource}.yaml` for API specs, and `{event-type}.avsc` for event schemas.

## The files and what goes in each

Each file owns one concern. Keep each within its size budget — the budget is the signal to split, not a hard cap to game.

- **`index.md`** (~150 lines) — the entry point. A single-responsibility overview paragraph, a boundaries table (Owns / Uses / Provides), an architecture diagram if the unit is non-trivial, navigation links to the other files and child units, and any key architectural decisions. Frontmatter carries `id`, `type`, `status`, `version`, `created`.
- **`data-model.md`** (~400 lines) — the persistent state: an entity-relationship diagram (ASCII or Mermaid), full table/field definitions with constraints, indexes, status lifecycles, and migration strategy.
- **API specs** (`api/{resource}.yaml`, ~300 lines each) — OpenAPI 3.1, one file per resource. Splitting by resource keeps each spec focused and lets them evolve independently.
- **`events/` index** (~200 lines) — the event flow, produced and consumed topics with partition keys, and references to the schema files.
- **Event schemas** (`events/{event-type}.avsc`, ~100 lines each) — one Avro schema per event type.

Reference other units by relative link with a short pointer, e.g. `[identity](../domains/identity/)` or `→ modules/billing`. Relative links keep the docs portable when the tree moves.

## Where a data model or an API spec lives — the one rule

**This section is the single source of truth for both locations. `database-design` and `api-design` point here rather than restating it.**

A data model lives with **whatever owns the tables**; an API spec lives with **whatever owns the endpoints**. The architecture documents already name that owner — the root `{DOCS_ROOT}/architecture.md` assigns each datum and each capability to exactly one part, and each part's `architecture.md` assigns them to exactly one internal piece. Follow that chain to the owner, then:

| The owner is… | Its data model goes in | Its API spec goes in |
|---------------|------------------------|----------------------|
| A unit that has unit docs (MEDIUM+) | that unit's `data-model.md` | that unit's `api/{resource}.yaml` |
| A part, with no unit docs below it (TOY/SMALL) | the **Data Architecture** section of `{DOCS_ROOT}/<parts term>/<name>/architecture.md` | `{DOCS_ROOT}/<parts term>/<name>/api/{resource}.yaml` |
| The whole system, which does not divide | the **Data Architecture** section of `{DOCS_ROOT}/architecture.md` | `{DOCS_ROOT}/api/{resource}.yaml` |

**Why the second column keeps its own file where the first folds into a section:** a data model is prose and tables, so it reads fine as a section of a larger markdown document. An OpenAPI or GraphQL spec is machine-readable — linters, mock servers, and client generators open it by path — so fencing it inside a `.md` breaks every tool that consumes it. It stays a file at every size; only its parent directory changes.

`.proto` files are the exception to all three rows: gRPC definitions are compiled, not read, so they live in the code tree at `proto/{service}/v1/{service}.proto` and not under `{DOCS_ROOT}` at all.

Three consequences, for both artifacts:

- **`database-design` and `api-design` fill these files; they do not create their own.** Those skills own the *design* activity — normalization, constraints, indexing and migration safety for one; protocol choice, resource naming, status codes, error envelope, pagination, versioning and auth for the other. This skill owns *where the result lands and what shape the file takes*. There is one `data-model.md` and one `api/` directory per owner, and both skills write into those.
- **A design that spans several owners edits several files, one per owner.** A feature touching three modules' tables produces three edits, not a fourth file describing all three; an endpoint set spanning two modules is two specs, split at the owner boundary. A combined file would give those tables or endpoints a second home and break the one-owner rule the architecture documents rest on.
- **Never key either by `<area>` or by a bare `{module}` under `{DOCS_ROOT}/architecture/`.** Both are parallel ownership schemes with no owner behind them — the architecture documents assign tables and capabilities to parts and pieces, not to areas, so an area-keyed file has nothing to trace back to.

## How to write a unit

1. Confirm the project is MEDIUM or larger (check the PRD's classification). If not, stop and point at the architecture document.
2. Determine the unit type (module / service / domain / entity) and its place in the hierarchy.
3. Create the folder under `{DOCS_ROOT}/units/{type}/{name}/` — in the repository that holds the part this unit belongs to.
4. Write `index.md` first — overview, boundaries, diagram, navigation. It frames everything else.
5. Add the supporting files the unit actually has — `data-model.md`, `api/`, `events/`. Don't create empty stubs for files the unit doesn't need.

**Brownfield:** when onboarding an existing repo, start from the proposed unit list in the codebase survey (`codebase-archaeology`) rather than deriving units from a PRD; keep `provenance: inferred` on every unit doc until the onboarding review flips it.

Load `references/templates/` when you start filling files — it carries the full section structure for each file type:

- `references/templates/index.md` — unit overview and boundaries
- `references/templates/data-model.md` — database schema, relations, lifecycle
- `references/templates/events-index.md` — event flow and topic mapping
- `references/templates/entity.md` — a single entity (data model, relations, state machine, operations, errors)

Fill every `{{placeholder}}` and delete the sections a given unit genuinely doesn't have, rather than leaving them empty.

## Roles

This skill is for whoever holds the architecture role — they author unit docs from the PRD and architecture document. The implementer builds against them, and the project owner reviews; the author does not approve their own units.

## Cross-linking units — describing relationships between domains

Units rarely stand alone. Two or three domains routinely exchange events, share entities, or call each other's APIs. Each unit's `index.md` carries a **Boundaries** table (Owns / Uses / Provides) that names those relationships; cross-linking is what makes the relationships navigable rather than just listed.

### How to link

Use **bundle-relative OKF links** (`/docs/units/...`) so links survive files moving within their subtree. Example from `modules/billing/domains/subscription/index.md`:

```markdown
## Boundaries

| Direction | Counterparty | Contract |
|-----------|--------------|---------|
| Uses | [identity](/docs/units/modules/identity/) | Resolves the owner of a subscription via `owner_id` |
| Provides to | [notifications](/docs/units/modules/notifications/) | Emits `subscription.created` — see [events](events/) |
```

A bundle-relative link only resolves inside its own repository. When the counterparty unit lives in another repository, name that repository in the link text and use its full URL — a `/docs/...` path pointing at a repo you are not in resolves to nothing.

The link target is the other unit's `index.md` (or its folder — same navigation). The surrounding prose conveys the kind of relationship: "uses", "provides to", "joins with", "depends on", "emits to". OKF §5 treats every link as a directed edge of an untyped relationship — the prose types it.

### When to introduce a cross-cutting doc

For two cooperating domains, linking their `index.md` files is enough — the relationship lives in each one's Boundaries table.

For **three or more domains** that form a coherent flow (e.g. "order placement" touches catalog, orders, payments, notifications), write a cross-cutting doc that walks the flow end-to-end and links each step to the relevant unit:

```
docs/units/flows/
└── order-placement.md
```

Frontmatter: `type: flow`, `domain: order-placement`, `tags: [orders, payments, notifications]`. Body: numbered steps, each linking to the unit that owns it. This is **not** a new architectural altitude — it is a curated tour across existing units. Do not duplicate the unit content; link to it.

### What cross-linking is NOT

- Not a replacement for the Boundaries table — the table is the structured view; links make it navigable.
- Not a license to invent a unit for every relationship — most relationships live in the two units that share them.
- Not external documentation — links stay inside the bundle (`/docs/...`); external sources go under `# Citations` per OKF §8.
