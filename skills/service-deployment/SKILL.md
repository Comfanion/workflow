---
name: service-deployment
description: "Write or review the deployment document for ONE DEPLOYABLE UNIT — its position in the platform infrastructure: where it deploys (cluster / namespace / environment), its build artifact and image, its CI/CD pipeline, its infra dependencies (which database instance, which broker cluster and topics, which secret paths), its networking (ingress/egress), its scaling unit, its rollback, and any platform rule it overrides. A deployable unit is whatever actually ships: the whole system when it ships as one, or one separately deployed part of it. Use whenever the user wants to document how or where something deploys, its pipeline, its infra dependencies, scaling, or rollback, or mentions \"service deployment\", \"deployment doc\", \"infrastructure.md\", \"where does it run\", \"its pipeline\", \"scaling\", or \"rollback for this service\". This is the standing infra reference for one deployable — for the shared substrate every deployable sits on use `platform-infrastructure`; for the act of shipping a specific version use `release-engineering`. NOT for a part that ships inside a larger deployable: a module compiled into one binary has no deployment of its own, and its infra facts belong to the deployable that contains it."
---

# Service Deployment

Document one deployable unit's place in the platform infrastructure — its standing deployment reference. The shared substrate (clusters, environments, CI/CD conventions, common rules) is defined once in `platform-infrastructure`; **reference it** and document only what is specific to this deployable.

This is the physical counterpart to `service-architecture`: that skill designs a part's internals; this one records where and how the thing that contains it runs. It is not the language/framework stack (that's the README), and it is not the per-version shipping runbook (that's `release-engineering`) — this is the static deployment shape a release acts on.

## One document per deployable, not per part

**A part is not automatically a deployable.** The root architecture document (`{DOCS_ROOT}/architecture.md`) tells you which is which: its parts inventory carries a **Deployed** column reading "separately" or "with the rest of the system". Write one document per thing that actually ships — never one per part regardless.

`{DOCS_ROOT}` defaults to `docs/`; honor the project's configured docs location if one is set. Three cases, and the inventory decides which you are in:

- **The system ships as one unit** (a monolith or modular monolith, whether or not it divides into parts internally) → **one** document for the whole system, at `{DOCS_ROOT}/ops/infrastructure.md`. Do not write one per module. A module compiled into the binary has no cluster, no image, no ingress and no rollback of its own; a file claiming otherwise invents infrastructure that does not exist.
- **Parts are deployed separately** → one document per separately deployed part, at `{DOCS_ROOT}/<parts term>/<name>/infrastructure.md`, beside that part's `architecture.md` and in whichever repository holds it. `<parts term>` is the word the architecture declared — modules, domains, services, contexts. The platform picks no vocabulary; use the project's.
- **Mixed** (some parts ship separately, the rest ship together) → one document per separately deployed part as above, plus `{DOCS_ROOT}/ops/infrastructure.md` for the unit the remaining parts ship inside. Name in each which parts it carries.

Load `references/template.md` when you start.

## What's specific to this deployable

- **Position in the infra** — where it deploys (cluster / namespace / environment), its build artifact (image + registry path), its scaling unit and what triggers scale.
- **Infra dependencies** — the concrete instances: which database (`db-<name>`), which broker cluster + topics, which cache, which secret paths.
- **Networking** — its ingress route (who can reach it), its egress (what it calls). Edges to parts *inside* this same deployable are not networking — they are in-process calls, and they belong to the architecture document, not here.
- **CI/CD** — anything in its pipeline beyond the platform convention.
- **Deploy & rollback** — the exact steps for THIS deployable, and its DB migration handling.
- **Rule deltas** — only the platform common-rules it overrides, and why (or "none").
- **What it carries** — when this deployable contains several parts, list them and link each part's `architecture.md`. That list is what tells a reader why a rollback here affects those parts too.

## Document discipline

- **Never invent.** Deploy/rollback commands, secret paths, cluster/namespace names, and scaling triggers go in only if verified against the config or owner-confirmed; otherwise mark `⚠️ TBD`.
- **Mark current vs planned** per item.
- **Reference, don't restate.** The shared baseline is `platform-infrastructure`'s; the design is `service-architecture`'s; the per-release process is `release-engineering`'s. List only this deployable's deltas and specifics.
- **Never invent a deployable.** If the architecture's Deployed column says a part ships with the rest, it does not get a file here — say so and document the containing unit instead.
- **A deploy doc without a rollback path is incomplete** — the rollback steps and migration handling are the part that matters most under load.

## Process

1. **Read `{DOCS_ROOT}/architecture.md` first** — its parts inventory and Deployed column tell you how many documents to write and where each goes. Writing before reading it is how one-file-per-module gets invented.
2. **Read the source** — the repo's CI config, build files (Dockerfile / Makefile), deploy manifests, and the `platform-infrastructure` doc for the shared baseline.
3. **Load `references/template.md`** and fill it.
4. Document the position, infra dependencies, networking, and scaling.
5. State the deploy and **rollback** steps and migration handling.
6. List only the **rule deltas** vs the platform; reference the common rules, don't restate them.

## Related

- `system-architecture` — the root document whose parts inventory and **Deployed** column decide how many of these documents exist and where they go.
- `platform-infrastructure` — the shared substrate and common rules this references, at `{DOCS_ROOT}/ops/platform-infrastructure.md`. A different file from this one: that is the ground, this is a thing standing on it.
- `service-architecture` — the design of the part(s) this deployable carries (its physical counterpart).
- `release-engineering` — the per-release shipping runbook and deploy gate that act on this deployment shape.
- `adr-writing` — a deploy decision that overrides a platform rule is recorded as an ADR this doc links.
