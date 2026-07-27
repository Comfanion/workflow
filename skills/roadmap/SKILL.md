---
name: roadmap
description: "Use when the user wants a plan of goals ACROSS releases, or wants to name and order the increments this project delivers in — write, update, or review the system roadmap or a per-part roadmap (one part = one domain / module / service / bounded context, whichever word the system architecture declared). This skill owns the **increment rule**: what a delivery increment is, that a project names its own (poc / mvp / pilot / whatever it calls them), and that each one's definition of done must be observable. Trigger phrases: \"write/update a roadmap\", \"product roadmap\", \"system roadmap\", \"service roadmap\", \"module roadmap\", \"what comes after MVP\", \"sequence our goals\", \"roadmap by quarter\", \"where is this headed after launch\", \"plan the PoC then the MVP\", \"what is in the current increment\", \"which stage does this belong to\", \"when is the PoC done\". A roadmap answers WHEN and IN WHAT ORDER goals are pursued across multiple releases, and WHICH INCREMENTS this project delivers in — it is not the PRD's scope section (this release only) and not decomposition's epics/stories (work units for approved scope). NOT for a single release's in/out scope (use `prd-writing`), and NOT for cutting approved scope into epics/stories and batching them into an increment (use `decomposition`)."
---

# Roadmap

A roadmap answers one question the PRD and decomposition both deliberately leave open: **what order do we pursue goals in, across releases, and why that order.** It exists at two altitudes — one system roadmap for goals that require more than one part of the system to move, and one roadmap per part for goals that outlive any single PRD for that part. Together they are **1 + N files**: one system file with the cross-cutting sequencing, and N smaller files with one part's own goals.

**"Part" means whatever the system architecture declared.** `{DOCS_ROOT}/architecture.md` carries a **Parts term** row — domains, modules, services, bounded contexts. Use that word here too, in the headings and in the `Owning part` column; the platform picks no vocabulary. If the architecture declares no parts term, the system does not divide, N is zero, and only the system roadmap can exist.

## Increments — the unit this system delivers in

**Work is always delivered as an increment**: a slice that reaches a state someone can use, check, and stop at. There is no mode in which a project is not delivering one. The only variable is whether this project has **named** its increments ahead of time, or is delivering the one in front of it.

**The project names its own increments.** `poc`, `mvp`, `beta`, `ga`, `pilot`, `internal`, `v0` — whatever this project calls them. Ask; record the project's own word; never substitute one, never offer a default list, never recommend an order ("MVP first" is a recommendation — do not make it). This is the same doctrine the system architecture applies to its **Parts term**, and it is not negotiable.

Two cases exist. Neither of them is "this project has no increment":

- **Named ahead.** The project knows its increments and their order. The ordered list, and each one's definition of done, live in the **Increments** section of `{DOCS_ROOT}/roadmap.md` — this document, at system altitude, and nowhere else. Write the roadmap for this reason **at any project size, including TOY**: the size table below gates the *Goals* section, not the *Increments* section.
- **Not named ahead.** The project is delivering the increment in front of it and has not decided what follows. There is no ordered list to write, and no roadmap is required for this reason alone. `stage` in `project-state.yaml` names the increment currently being delivered, and every backlog item belongs to it. The moment a second increment is named, write the Increments section — this case ends there.

**Which increment an item belongs to.** Every epic and every story carries a `stage:` frontmatter field whose value is one of the names from the Increments section. Scope fails open in both directions:

- **An item that declares no `stage:` is in the CURRENT increment** — delivered, not deferred. A missing frontmatter line must never silently drop work out of a run's scope.
- **An item stamped with an EARLIER increment is still in scope** — unfinished work on something already promised is part of what is being delivered now. Only a *strictly later* named increment is out of scope.

`decomposition` restates this at the item level and points here; the rule is defined once, in this section.

**Advancing to the next increment is a human decision.** Marking an increment `delivered` is a person checking its "Done when" and saying so — never inferred from a passing suite, a closed backlog, or an agent's judgement. An increment's row stays `current` until someone changes it here.

**A definition of done that is not observable is not written yet.** This is what makes an increment real rather than a label. Each increment's definition of done states conditions a machine can check or a reader can verify in one pass without asking the author:

- observable: "`pytest -q` exits 0 and `docs/` renders", "a user uploads a file and sees the graph, in one session, without a restart", "`GET /health` returns 200 from the deployed URL", "3 of 3 pilot users completed onboarding unassisted".
- not observable, rewrite it: "the PoC feels solid", "core flows mostly work", "quality is acceptable", "we are happy with it".

**An increment is never a second name for the whole backlog.** If every item sits in the current increment and its definition of done reads "everything is finished", the concept is decorative — cut until the increment states something narrower than "the project is done".

**Boundary against `project-state.yaml`.** This document **defines** the increments: their order and each one's definition of done. `project-state.yaml` **records** the choice — the names, and which one is current — so a run can resume without re-reading the documents. Same split as the parts term: the architecture declares it, the state file records it. Never write a definition of done into `project-state.yaml`, and never let the two disagree about the names; this document wins.

## Boundary — read this before writing a word

This phase produces documentation theatre unless the boundary against its neighbours is enforced. A roadmap that restates the PRD's scope, or previews decomposition's epics, is a wasted file — delete it and point at the source instead.

- **vs the PRD's scope section (MVP / Growth / Out-of-scope):** the PRD says what is in and out **for this release**, and what its success is measured by. It does not name the delivery increments, order them, or say when one is done — that is this document's Increments section, and the PRD points at it. "MVP" in the PRD is a scope bucket and a scale target; `mvp` as an increment name (if this project uses that word) is a delivery unit with an observable definition of done. If a goal is fully captured by "Growth Features (Post-MVP)" in the PRD, it does not need a roadmap line too; link to the PRD instead of duplicating it.
- **vs `decomposition` (epics / stories / increments):** decomposition cuts **already-approved scope** into work units and records which epics deliver the current increment. The roadmap **names and orders the increments and their definition of done** — it never lists a story, a task, or an epic. If you catch yourself writing "PoC: build X", stop — that is decomposition, not roadmap.
- **vs the per-part roadmap (from the system roadmap's side):** the system roadmap carries goals that require **more than one part** to move — cross-part sequencing, shared capabilities, migration order, platform-wide deprecations. A goal that only one part owns does not belong in the system roadmap; it belongs in that part's own roadmap.

The rule that keeps every entry honest: **every roadmap goal must be measurable and targeted — at a named increment if this project named them, otherwise at a release or milestone — or it does not belong on a roadmap.** An untargeted aspiration ("we'd like to support enterprise SSO eventually") is vision, and vision belongs in the PRD's Executive Summary or Growth Features — not here. A roadmap goal reads "SSO for enterprise tier, ≥3 IdPs supported, in `ga`" — measurable, targeted, and gone the moment it is neither.

## When this applies — and when to skip it

Reuse the PRD's project-size classification (`prd-writing` SKILL.md) exactly; do not invent a second sizing scheme.

**Size gates the Goals section only.** It does not gate the Increments section. If this project has named more than one increment, `{DOCS_ROOT}/roadmap.md` is written at every size — TOY included — even when it holds nothing but Classification and Increments. A one-week TOY delivered as `poc` → `mvp` is exactly the case this exists for, and there is nowhere else for that list to live.

| Size | System roadmap? | Per-part roadmaps? |
|------|------------------|--------------------|
| **TOY** | Goals: often skip — the PRD's scope section already says everything worth saying. Write the file anyway, Increments section only, if more than one increment is named. | No |
| **SMALL** | Goals: yes, if the project has more than one meaningful release horizon (as in the PRD's Growth Features); skip if it's a single flat release. Write the file anyway, Increments section only, if more than one increment is named. | No — a project that does not divide into parts does not get two files describing the same goals |
| **MEDIUM** | Yes | Yes — one per part, matching the PRD's "Units? Yes — per module" |
| **LARGE** | Yes | Yes — one per part, matching "Units? Yes — full" |
| **ENTERPRISE** | Yes | Yes — one per part, audit-ready, matching "Units? Yes — audit-ready" |

Two explicit decline cases, both about **goals**:
- **A TOY project's goals are its PRD scope section.** Do not write a Goals table that just repeats "MVP: X, Growth: Y" in different words. This does not license skipping the file when increments are named — write it with the Increments section and no Goals table.
- **A project whose architecture declares no parts term gets no per-part file.** The system roadmap already covers the one thing that exists; a second file would describe the same goals twice.

If neither altitude clears its bar **and** the project has not named a second increment, say so and stop — declining to produce a file is the correct outcome, not a shortfall. Say in the same breath which increment is being delivered, so `project-state.yaml`'s `stage` is not left guessed at.

## System roadmap — cross-part goals

Write when a goal requires more than one part to move: a shared capability several parts depend on, a migration that touches several parts' data, a platform-wide deprecation, or sequencing that only makes sense system-wide (part B can't start its next goal until part A ships a contract).

Prerequisite: a validated PRD (size and MVP/Growth goals must already exist) at `{DOCS_ROOT}/prd.md`. If `{DOCS_ROOT}/architecture.md` already exists, cross-check goals against the parts inventory it defines — a system roadmap goal should trace to parts that are actually real, not aspirational.

Write to `{DOCS_ROOT}/roadmap.md`.

## Per-part roadmaps — one part's own goals

Rename this altitude to the declared parts term when you write it — "module roadmap", "domain roadmap".

Write when a part carries goals that outlive any single PRD — an internal migration, a performance target, a deprecation of its own legacy interface, a capability it plans to add regardless of which feature PRD triggers it next.

Prerequisite: that part's internals must already be designed (`service-architecture`, at `{DOCS_ROOT}/<parts term>/<name>/architecture.md`) — a part cannot have goals before it exists as a designed unit. One file per part; do not fold two parts' goals into one file, and do not write a roadmap for a part that has no goals beyond its current PRD (skip it, per the size table above).

Write to `{DOCS_ROOT}/<parts term>/<name>/roadmap.md`, one file per part — beside that part's `architecture.md`, in whichever repository holds it.

## How to write either altitude

1. Confirm the size gate above says this altitude applies, or that increments are named. If neither, decline and say why.
2. Load `references/template.md` — same file for both altitudes; the frontmatter's `altitude` field and the `Owning part` column distinguish system from per-part use.
3. **Fill the Increments section first** (system altitude only), if the project named its increments: their names in delivery order, what each contains, and each one's observable definition of done. Ask the project for the names; do not supply them. A per-part roadmap does not repeat this section — it points at the system roadmap.
4. List goals in the goals table: goal, measure, target increment, owning part (blank at system level when a goal spans several parts; filled at part level). Rename that column to the declared parts term. Every value in `Target increment` must be a name from the Increments section, or — when no increments are named — a release or milestone.
5. Sequence the goals — state explicit dependencies between them ("Goal 2 cannot start until Goal 1 ships its contract").
6. Record what was deliberately deferred and why — a goal considered and pushed out is different from a goal never considered; write down which.
7. Check every goal against the rule: measurable, and targeted at an increment (or a release/milestone). Cut anything that fails.
8. Confirm `project-state.yaml` records the same increment names and the current one. If it disagrees with this document, this document is right — fix the state file.

## Quality bar

- **No restated PRD scope.** If a line could be copy-pasted from the PRD's MVP/Growth section unchanged, it doesn't belong here — link instead.
- **No work units.** No epics, stories, or task lists — those are decomposition's job. The Increments section names increments and their definition of done; it never lists the items inside them (the items declare their own `stage:`).
- **Every increment's definition of done is observable.** A machine can check it, or a reader can verify it in one pass. Rewrite anything that reads as a feeling.
- **No increment is the whole backlog.** If its definition of done is "everything is finished", it says nothing.
- **The increment names are the project's own.** No name this skill supplied, no default order, no recommendation.
- **Every goal is measurable and targeted.** No aspiration without a number and a target increment (or release/milestone).
- **Altitude is honest.** A system roadmap goal actually needs ≥2 parts to move; a per-part roadmap goal actually belongs to one part.
- **Dependencies are explicit**, not implied by list order.

## Roles

Written for whoever holds the product role (on a team, the PM; solo, you) at both altitudes — a roadmap sequences goals, which is a product decision, even when the goals originate from architecture or delivery constraints. Reviewed and approved by the project owner. Upstream, the system roadmap reads the PRD and (if present) `{DOCS_ROOT}/architecture.md`; per-part roadmaps read the PRD and that part's own `architecture.md`. Downstream, `decomposition` reads the system roadmap's Increments section to stamp each epic and story with a `stage:` it can act on, and may read either roadmap for sequencing context — but it never copies goals into epics verbatim; it cuts the currently-approved scope, informed by where that scope sits in the roadmap's order.
