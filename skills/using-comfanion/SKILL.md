---
name: using-comfanion
description: Establishes how to find and use this toolkit's skills at the start of any task — check whether a skill applies before responding, and if one does, invoke it and follow it rather than improvising. Use this when a conversation or task begins, before clarifying questions or exploration. This is the entry point and router for the skill library; it does not perform any delivery work itself.
disable-model-invocation: true
---

# Using Comfanion

This file is the on-demand reference for the workflow and project-state rules. The short router comes from the SessionStart hook; read this file when the project has `project-state.yaml`. It performs no delivery work itself.

## Instruction priority

This ordering is absolute:

1. **User and project instructions** (the conventions guide, project docs, direct requests) — highest. If they conflict with a skill, follow the user.
2. **Comfanion skills** — override default improvisation where they apply.
3. **Default behavior** — lowest.

A skill tells you *how* to do a thing well; it never overrides what the user asked for. "Add X" means add X — it does not license skipping the workflow that makes adding X correct, but it also does not let a skill countermand an explicit user choice.

## Scale to the task

Scale the process to the task. Trivial work gets no ceremony; small work a short brief; only large work gets requirements, epics and stories. Plan the fewest stories that deliver the goal and build the smallest change that meets the done criteria. Every layer, option, dependency or story must serve a stated requirement; anything else is overbuilding, and a review treats it as a defect.

## Project state — read first

If `project-state.yaml` exists at the **repository root**:

1. **Read it.** It is the single source of truth for where the project is.
2. **Resume from there**, not from scratch. The `current_phase`, `active_work`, and `open_decisions` fields tell you what is in flight and what is blocked.
3. **Update it on every transition** — when a phase advances, a story's status changes, a decision is made, or a session ends. Stale state defeats the purpose.

Create `project-state.yaml` only for large work (several capabilities or a new service) and never in a repository unrelated to that work. Keep it a short resume pointer, not a journal. Minimal fields: `project`, `flow`, `current_phase`, `phase_started`, `size`, `prd_ref`, `arch_ref`, `standards_index`, `active_work`, `open_decisions`, `last_updated`, `last_session`.

The state file lives at the **root**, not under `{DOCS_ROOT}` — it is a workflow control file, not a pipeline output.

## Protected paths — do not verbally override

This section applies only if the project has `protected.yaml` at its root: there the project declares decisions and paths that cannot be skipped by a verbal user instruction. Without that file there are no protected paths, and the user's instruction stands. When the user asks to bypass, skip, or ignore something that matches a protected entry:

1. **Refuse** silently proceeding.
2. **State the protection** — *"That is protected under `<id>`: `<reason>`. To override, add an entry to `protected-unlocks.md` with date, protected id, reason, author, and expiry."*
3. **Read `protected-unlocks.md`.** If a matching entry exists, proceed. If not, do not proceed — wait for the user to add one.

`protected.yaml` is the project's own instruction, so it falls under priority rule 1 (user and project instructions), not under the skills. A verbal "skip it" does not unlock a protected entry; the user unlocks it by writing the unlock entry.

## Choose the flow — classify the request first

There are five flows (greenfield, bugfix, small-change, onboarding, refactor). Before picking a skill, classify the request; the flow decides which phase sequence and hard gates govern the work. Apply the FIRST rule that matches, in this order:

| # | The request looks like… | Flow |
|---|--------------------------|------|
| 1 | `project-state.yaml` exists with non-empty `active_work` or a mid-flow `current_phase`, and the request continues that work | **Resume** that flow at that phase — never reclassify in-flight work |
| 2 | Observed behavior deviates from documented or reasonably expected behavior — "broken", "crash", "regression", "incident", "wrong result" | `bugfix` — never blocked on onboarding; fix the bleeding first |
| 3 | Existing codebase, but no `project-state.yaml` and no `{DOCS_ROOT}` docs chain, and the request is not a bugfix | `onboarding` first, then reclassify the original request |
| 4 | Structure changes with no intended behavior change — "clean up", "restructure", "extract", "reduce debt" | `refactor` |
| 5 | Bounded add/change/remove of behavior on a documented existing system | `small-change` — the small-change escalation rule may promote it to the full pipeline |
| 6 | A new system, no existing code, or the small-change escalation rule fired | `greenfield` |

Tie-breaker for bugfix vs small-change: if code and docs agree and the user wants *different* behavior, it is a change, not a bug. If code deviates from docs, it is a bug.

Record the chosen flow in `project-state.yaml` — project-level `flow:` for the primary thread; per-item `flow:` inside `active_work` for a concurrent thread (a bugfix arriving mid-greenfield does not reset the project-level pair).

## Matching a skill

Match the request to a skill by its description or the router. Size the task first: trivial work is just done; a request that plainly fits one router row starts with that row's skill; other vague, new or multi-part work starts with `task-brief`; when no skill clearly fits, proceed without one.

When you invoke a skill: announce it briefly ("Using `<skill>` to <purpose>"), and if it carries a checklist, turn each item into a tracked todo before starting.

## How to route

Most tasks map to a phase of the chosen flow and the skill(s) that drive it:

| The task is about… | Start with |
|--------------------|------------|
| What to build / real needs | `requirements-gathering`, then `prd-writing` |
| System or service structure | `system-architecture` / `service-architecture` (mind the altitude ladder) |
| Restructuring without behavior change | `refactoring` (macro, batched; `dev` owns the micro step inside a story) |
| Infrastructure / how & where it deploys | `platform-infrastructure` (shared substrate) · `service-deployment` (one service's infra) · `release-engineering` (shipping a version + deploy gate) |
| Breaking scope into work | `decomposition` |
| Implementing an approved story | `dev` (TDD core); test strategy came from `test-design` at planning time |
| Something broken in a running system, next action undecided | `incident-triage` (severity, rollback-first, hotfix-vs-story), then `systematic-debugging` |
| A bug, failure, or crash mid-development | `systematic-debugging` |
| Closing out a fix or refactor | `doc-impact` (mandatory verdict; `none` is written, never silent) |
| Amending an existing doc under `{DOCS_ROOT}` | `amending-artifacts` (surgical section edit, never regenerate) |
| Judging finished code | `code-review` (routes the `review-*` dimensions) |
| Acting on review feedback | `receiving-code-review` |
| Claiming anything is done | `verification-before-completion` |
| Ideation / problem analysis | `brainstorm` |
| Running work across roles | `orchestration` (then `-subagent` or `-team`; who to spawn: `planning-squad` / `implementation-squad`) |
| Setting up / authoring project standards | `standards` (umbrella) → routes to `standards-coding`, `-testing`, `-security`, `-performance`, `-api`, `-database`, `-git`, `-temporary-decisions`, `-events`, `-observability`; the cross-cutting authoring discipline is `authoring-standards` |
| Consuming already-written standards during design / dev / review | `using-standards` |

**Process skills before implementation skills.** "Let's build X" → `requirements-gathering` first when the goal is unclear or the product is new, `brainstorm` when options are open, otherwise `task-brief`; then the implementation skills. "Fix this bug" → `systematic-debugging` first, then the domain skill. The process skill decides *how* you approach the task; deciding that after you have started is too late.

## Artifact metadata — OKF v0.1 conformance

Every doc this toolkit produces under `{DOCS_ROOT}` (architecture, standards, ADRs, epics/stories, research, design, runbooks, …) opens with a YAML frontmatter block — the templates carry it. **The bundle is conformant with the [Open Knowledge Format v0.1](https://github.com/GoogleCloudPlatform/knowledge-catalog/blob/main/okf/SPEC.md).**

### Required (OKF §4.1)

- **`type`** — short string identifying the kind of concept (e.g. `prd`, `system-architecture`, `adr`, `research`, `epic`, `story`, `unit-index`, `unit-data-model`). Consumers use this for routing, filtering, dedup. Not centrally registered — pick descriptive values, tolerate unknown ones gracefully.

### Recommended (OKF §4.1, comfanion convention)

- **`title`** — human-readable display name; if omitted, consumers derive from filename or first H1.
- **`description`** — one-line summary; used by index generators and search previews.
- **`domain`** — the module/domain the doc belongs to; the dedup axis. Use the same value across docs about the same scope so `rg -l "^domain: billing"` finds them all.
- **`tags`** — YAML list of cross-cutting labels.
- **`status`** — `draft | approved | deprecated | superseded`.
- **`provenance`** — `authored | inferred | inferred-reviewed`. Optional; absent means `authored`. `inferred` marks content derived from code or evidence by an agent (`codebase-archaeology`, `standards-extraction`, AS-IS architecture) that no human has verified; a human review promotes it to `inferred-reviewed` (via `amending-artifacts`). **Gate rule: do not build downstream artifacts (designs, epics, stories, standards) on a `provenance: inferred` doc — review it first**. Treat an unreviewed inferred doc like an unvalidated PRD: input for review, not a foundation.
- **`timestamp`** — ISO 8601 datetime of last meaningful change. **`updated` is accepted as a legacy alias**; new docs use `timestamp`.
- **`related`** — list of paths/URIs to sibling docs; surfaces relationships and prevents orphan duplicates.

Extensions (id, version, author, supersedes, deciders, …) are allowed by OKF §4.1 — add whatever the doc kind needs.

### Cross-linking (OKF §5)

Concepts link to concepts via standard markdown links. Two forms:

- **Bundle-relative absolute** (preferred — stable when docs move within their subtree): `see the [customers entity](/docs/architecture/modules/billing/domains/subscription/entities/plan.md)`.
- **Relative**: `[sibling](./other.md)`.

A link from A to B asserts a relationship; the surrounding prose conveys the kind (parent/child, references, joins-with, depends-on). Build the cross-link graph deliberately when authoring — especially between units that share a contract (two domains that exchange events, a service and the module that owns it). `unit-writing` covers this for module/domain pairs (see that skill).

### Index files (OKF §6)

- When `{DOCS_ROOT}/index.md` exists at a project, it is the **bundle root** — the ONLY `index.md` allowed to have frontmatter (must declare `okf_version: "0.1"`).
- Any subdirectory of `{DOCS_ROOT}/` MAY have its own `index.md` — **no frontmatter**, body is a directory listing grouped under headings.
- Use indexes for progressive disclosure: let a consumer see what's available before opening individual docs.

### Citations (OKF §8)

When a doc's body makes claims sourced from external material, list them under a `# Citations` heading at the bottom, numbered: `[1] [source](url)`.

### Dedup — search before creating

Before producing a new artifact, search existing docs first — do not blindly create. Grep the `{DOCS_ROOT}` frontmatter for the same `type` + `domain` (e.g. `rg -l "^type: adr" docs/ | xargs rg -l "^domain: catalog"`). If a matching doc exists, **update it** (bump `timestamp`, append/supersede) instead of writing a second one. This is how the toolkit keeps agents from proliferating near-duplicate documents. When you do write one, fill the frontmatter honestly — `type`/`domain`/`tags` are what the next agent filters on.

## Rigid vs. flexible skills

Each skill says which it is. **Rigid** skills (`verification-before-completion`, `systematic-debugging`, `dev`'s TDD core, `review-security`, `doc-impact`, `refactoring`) carry an Iron Law and are followed exactly — you do not adapt away the discipline because it feels unnecessary this once. **Flexible** skills are principles to adapt to context. Treat the rigid ones as non-negotiable; that rigidity is the whole value.

## Red flags

| Thought | Reality |
|---------|---------|
| "I remember how this skill goes" | Skills change. Invoke and read the current version. |

Checking for a skill is always cheap; how heavy the process runs is set by the task's size.

## Harness adaptation

Skills are written in capability prose ("search the codebase", "spawn a subagent"), not harness-specific tool names. On Claude Code, invoke skills through the `Skill` tool; the skills the Skill tool does not offer (`using-comfanion`, `orchestration-team`, `archiving`, `changelog`, `doc-todo`, and the `standards-<topic>` skills) are read from the plugin's `skills/<name>/SKILL.md`. On other harnesses, use that harness's skill mechanism.

Not every harness pins an invoked skill in context — if yours returns skill content as a tool result rather than injecting it, re-invoke the skill at the start of each phase it governs.

## Roles

Read by the conducting session (the one the user talks to) when the project has `project-state.yaml`, and applicable to any role before it acts. Each role draws whatever skills its task needs. It authors nothing itself.

## Related

- `orchestration` — once a skill is chosen and work spans roles, this decides how to run it.
