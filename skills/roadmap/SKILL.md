---
name: roadmap
description: Use when the user wants a plan of goals ACROSS releases — write, update, or review the system roadmap or a per-part roadmap (one part = one domain / module / service / bounded context, whichever word the system architecture declared). Trigger phrases: "write/update a roadmap", "product roadmap", "system roadmap", "service roadmap", "module roadmap", "what comes after MVP", "sequence our goals", "roadmap by quarter", "where is this headed after launch". A roadmap answers WHEN and IN WHAT ORDER goals are pursued across multiple releases — it is not the PRD's scope section (this release only) and not decomposition's epics/stories (work units for approved scope). NOT for a single release's in/out scope (use `prd-writing`), and NOT for cutting approved scope into epics/stories/sprints (use `decomposition`).
---

# Roadmap

A roadmap answers one question the PRD and decomposition both deliberately leave open: **what order do we pursue goals in, across releases, and why that order.** It exists at two altitudes — one system roadmap for goals that require more than one part of the system to move, and one roadmap per part for goals that outlive any single PRD for that part. Together they are **1 + N files**: one system file with the cross-cutting sequencing, and N smaller files with one part's own goals.

**"Part" means whatever the system architecture declared.** `{DOCS_ROOT}/architecture.md` carries a **Parts term** row — domains, modules, services, bounded contexts. Use that word here too, in the headings and in the `Owning part` column; the platform picks no vocabulary. If the architecture declares no parts term, the system does not divide, N is zero, and only the system roadmap can exist.

## Boundary — read this before writing a word

This phase produces documentation theatre unless the boundary against its neighbours is enforced. A roadmap that restates the PRD's scope, or previews decomposition's epics, is a wasted file — delete it and point at the source instead.

- **vs the PRD's scope section (MVP / Growth / Out-of-scope):** the PRD says what is in and out **for this release**. The roadmap says the **order and the goals across releases** — what comes after this release's MVP, and why that sequence rather than another. If a goal is fully captured by "Growth Features (Post-MVP)" in the PRD, it does not need a roadmap line too; link to the PRD instead of duplicating it.
- **vs `decomposition` (epics / stories / sprints):** decomposition cuts **already-approved scope** into work units. The roadmap sets the **goals those units serve** — it never lists a story, a task, or a sprint. If you catch yourself writing "Sprint 3: build X", stop — that is decomposition, not roadmap.
- **vs the per-part roadmap (from the system roadmap's side):** the system roadmap carries goals that require **more than one part** to move — cross-part sequencing, shared capabilities, migration order, platform-wide deprecations. A goal that only one part owns does not belong in the system roadmap; it belongs in that part's own roadmap.

The rule that keeps every entry honest: **every roadmap goal must be measurable and dated to a release or a milestone, or it does not belong on a roadmap.** An undated aspiration ("we'd like to support enterprise SSO eventually") is vision, and vision belongs in the PRD's Executive Summary or Growth Features — not here. A roadmap goal reads "SSO for enterprise tier, ≥3 IdPs supported, by Q3 release" — measurable, dated, and gone the moment it's undated.

## When this applies — and when to skip it

Reuse the PRD's project-size classification (`prd-writing` SKILL.md) exactly; do not invent a second sizing scheme.

| Size | System roadmap? | Per-part roadmaps? |
|------|------------------|--------------------|
| **TOY** | Often skip — the PRD's scope section already says everything worth saying. Write one only if genuine post-MVP phases exist with distinct dates. | No |
| **SMALL** | Yes, if the project has more than one meaningful release horizon (MVP → Phase 2 → Phase 3, as in the PRD's Growth Features). Skip if it's a single flat MVP. | No — a project that does not divide into parts does not get two files describing the same goals |
| **MEDIUM** | Yes | Yes — one per part, matching the PRD's "Units? Yes — per module" |
| **LARGE** | Yes | Yes — one per part, matching "Units? Yes — full" |
| **ENTERPRISE** | Yes | Yes — one per part, audit-ready, matching "Units? Yes — audit-ready" |

Two explicit decline cases:
- **A TOY project's roadmap is its PRD scope section.** Do not write a separate `roadmap.md` that just repeats "MVP: X, Growth: Y" in different words.
- **A project whose architecture declares no parts term gets no per-part file.** The system roadmap already covers the one thing that exists; a second file would describe the same goals twice.

If neither altitude clears its bar, say so and stop — declining to produce a file is the correct outcome, not a shortfall.

## System roadmap — cross-part goals

Write when a goal requires more than one part to move: a shared capability several parts depend on, a migration that touches several parts' data, a platform-wide deprecation, or sequencing that only makes sense system-wide (part B can't start its next goal until part A ships a contract).

Prerequisite: a validated PRD (size and MVP/Growth goals must already exist) at `{DOCS_ROOT}/PRD.md`. If `{DOCS_ROOT}/architecture.md` already exists, cross-check goals against the parts inventory it defines — a system roadmap goal should trace to parts that are actually real, not aspirational.

Write to `{DOCS_ROOT}/roadmap.md`.

## Per-part roadmaps — one part's own goals

Rename this altitude to the declared parts term when you write it — "module roadmap", "domain roadmap".

Write when a part carries goals that outlive any single PRD — an internal migration, a performance target, a deprecation of its own legacy interface, a capability it plans to add regardless of which feature PRD triggers it next.

Prerequisite: that part's internals must already be designed (`service-architecture`, at `{DOCS_ROOT}/<parts term>/<name>/architecture.md`) — a part cannot have goals before it exists as a designed unit. One file per part; do not fold two parts' goals into one file, and do not write a roadmap for a part that has no goals beyond its current PRD (skip it, per the size table above).

Write to `{DOCS_ROOT}/<parts term>/<name>/roadmap.md`, one file per part — beside that part's `architecture.md`, in whichever repository holds it.

## How to write either altitude

1. Confirm the size gate above says this altitude applies. If not, decline and say why.
2. Load `references/template.md` — same file for both altitudes; the frontmatter's `altitude` field and the `Owning part` column distinguish system from per-part use.
3. List goals in the goals table: goal, measure, target release/milestone, owning part (blank at system level when a goal spans several parts; filled at part level). Rename that column to the declared parts term.
4. Sequence the goals — state explicit dependencies between them ("Goal 2 cannot start until Goal 1 ships its contract").
5. Record what was deliberately deferred and why — a goal considered and pushed out is different from a goal never considered; write down which.
6. Check every goal against the rule: measurable, and dated to a release or milestone. Cut anything that fails.

## Quality bar

- **No restated PRD scope.** If a line could be copy-pasted from the PRD's MVP/Growth section unchanged, it doesn't belong here — link instead.
- **No work units.** No epics, stories, sprints, or task lists — those are decomposition's job.
- **Every goal is measurable and dated.** No aspiration without a number and a release/milestone.
- **Altitude is honest.** A system roadmap goal actually needs ≥2 parts to move; a per-part roadmap goal actually belongs to one part.
- **Dependencies are explicit**, not implied by list order.

## Roles

Written for whoever holds the product role (on a team, the PM; solo, you) at both altitudes — a roadmap sequences goals, which is a product decision, even when the goals originate from architecture or delivery constraints. Reviewed and approved by the project owner. Upstream, the system roadmap reads the PRD and (if present) `{DOCS_ROOT}/architecture.md`; per-part roadmaps read the PRD and that part's own `architecture.md`. Downstream, `decomposition` may read either roadmap for sequencing context but never copies goals into epics verbatim — it cuts the currently-approved scope, informed by where that scope sits in the roadmap's order.
