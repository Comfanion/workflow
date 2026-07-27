---
name: platform-infrastructure
description: "Write or review the platform-level infrastructure document — the shared substrate every deployable runs on: compute and servers, networks and boundaries, the clusters (message broker / database / cache), environments and their promotion gates, shared infra services (secrets, observability, gateway), the build and CI/CD conventions every repo follows, the deploy strategy, and the common platform-wide rules. Written to `{DOCS_ROOT}/ops/platform-infrastructure.md`. Use whenever the user wants to document the shared/platform infrastructure, the cluster topology, environments, CI/CD conventions, the deploy strategy, or the platform-wide ops rules, or mentions \"platform infra\", \"shared infrastructure\", \"clusters\", \"environments\", \"CI/CD conventions\", or \"deploy strategy\". This is the SYSTEM-level infra (shared, standing reference) — for ONE deployable's own position in it use `service-deployment` (`{DOCS_ROOT}/ops/infrastructure.md` or the per-part file); for the act of shipping a specific version use `release-engineering`. Skip it entirely when there is one deployable and no substrate beyond its own hosting — those facts go in that deployable's own document instead."
---

# Platform Infrastructure

Document the infrastructure every deployable shares — the standing reference for the substrate decided once: compute, network, clusters, environments, the CI/CD conventions, the deploy strategy, and the common rules. A deployable's own deployment doc (`service-deployment`) references this instead of restating it.

This is **operations at the platform altitude**, and it is the physical counterpart to `system-architecture`: that skill designs the logical landscape and how it divides; this one documents the physical substrate it runs on. Being that counterpart does not put it in the architecture tree — the landscape is a design decision, the substrate is an observed operational fact, and they are verified against different sources. It is not the language/framework stack — that is a service's internal concern (its README / `service-architecture`). It is also not the per-release shipping runbook — versioning, the deploy gate, and rollback for a specific version belong to `release-engineering`, which *uses* the conventions this document standardizes.

`{DOCS_ROOT}` defaults to `docs/`; honor the project's configured docs location if one is set. Write the document to **`{DOCS_ROOT}/ops/platform-infrastructure.md`**, alongside the other operational documents (`ops/infrastructure.md`, `ops/environments/`, `ops/ci-cd/`, `ops/runbooks/`, `ops/release-*.md`). It does not live under `{DOCS_ROOT}/architecture/` — that tree holds design records, and this document records where things actually run, which is an observed operational fact verified against infra config, not a decision. Load `references/template.md` when you start.

**Do not confuse it with `{DOCS_ROOT}/ops/infrastructure.md`**, its nearest neighbour. That file is one *deployable's* position in the substrate (`service-deployment`); this one is the substrate itself. Both can exist for the same project: one describes the ground, the other describes a thing standing on it.

**When there is only one deployable and no substrate beyond its own hosting**, do not write this document — put those few facts in `{DOCS_ROOT}/ops/infrastructure.md` and say so. A separate substrate document earns its keep when several deployables share clusters, environments, or CI/CD conventions; for a single unit it is one file describing the same host twice.

## What it covers

- **Compute & servers** — where things run (cloud / on-prem nodes, counts, capacity). Mark current vs planned.
- **Network & boundaries** — segments/zones, ingress (gateway), egress, security boundaries (where secrets cross).
- **Clusters** — message broker, database, cache, etc.: topology and key config (replication factor, quorum/ack settings).
- **Environments** — dev / staging / prod and the promotion gate between them.
- **Shared infra services** — broker, secret store, observability stack: purpose, where they run, owner.
- **Build & CI/CD conventions** — the pipeline stages and gates every repo follows, and the image/artifact registry.
- **Deploy strategy** — rolling / canary / blue-green / per-module, and the standard rollback approach.
- **Common rules** — numbered, platform-wide infra/deploy rules (e.g. own-database-per-separately-deployed-part, secrets via the secret store, a tested rollback required). These are what the per-deployable docs point to.

Where the project also keeps `{DOCS_ROOT}/ops/ci-cd/` or `{DOCS_ROOT}/ops/environments/` as separate files, this document states the **convention** and links them; the detail lives there. Do not maintain both — pick one home per fact and reference it from the other.

## Document discipline

- **Never invent — operational facts are acted on during incidents, and a wrong one is dangerous.** Server counts, cluster sizes, network boundaries, pipeline gates, and deploy/rollback steps go in only if verified against config or owner-confirmed; otherwise mark `TBD`.
- **Mark current vs planned** per item. A planned cluster shown as real is a deploy-time trap.
- **Reference, don't restate.** The logical landscape is `system-architecture`'s; the per-version shipping process is `release-engineering`'s; the vendor-specific runnable config lives in the infra repo. Link them.
- **Name the decision, link its ADR.** Cluster topology, deploy strategy, and the common rules are load-bearing decisions — name them and link the governing `adr-writing` record, don't re-argue them here.

## Process

1. **Read the source first** — the infra repo, CI/CD templates, deploy manifests, cluster config. Don't invent topology.
2. **Load `references/template.md`** and fill it.
3. Document compute, network, clusters, environments — where things run and how they're isolated.
4. State the build/CI-CD conventions, deploy strategy, and rollback.
5. Number the **common rules** — these are the platform-wide invariants service docs reference.

## Related

- `service-deployment` — one deployable's position in this infra, at `{DOCS_ROOT}/ops/infrastructure.md` or `{DOCS_ROOT}/<parts term>/<name>/infrastructure.md`; references these common rules instead of restating them.
- `system-architecture` — the logical landscape this substrate supports (its design counterpart). Its parts inventory's **Deployed** column is what tells you how many deployables sit on this substrate.
- `release-engineering` — the per-release shipping runbook and deploy gate that *use* these CI/CD and deploy conventions.
- `adr-writing` — load-bearing infra decisions (cluster topology, deploy strategy) are recorded as ADRs this document links.
- `standards-observability` / `standards-performance` — the conventions docs that defer their runnable collector/dashboard/alert topology to this document. Build the dashboards and alerts from `standards-observability`'s question inventory: each panel answers a question on that list. A question whose answer no dashboard shows is a gap to record there, not a panel to improvise here.
