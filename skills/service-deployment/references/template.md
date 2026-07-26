---
type: infrastructure                          # controlled vocab — primary filter for agents
title: {{deployable}} — Infrastructure & Deployment
description: {{one line — this deployable's position in the platform infra}}
domain: {{name of the deployable}}            # dedup axis: one deployment doc per DEPLOYABLE, not per part
status: draft                                 # draft | approved | deprecated | superseded
tags: [{{tag}}, {{tag}}]                       # free-form filter labels
timestamp: {{YYYY-MM-DDThh:mmZ}}                 # OKF timestamp — last meaningful change
last_reviewed: {{YYYY-MM-DD}}
review_due: {{YYYY-MM-DD + 3 months}}
owner: {{team}}
related: []                                    # cross-links; prevents orphan duplicates
---

# {{deployable}} — Infrastructure & Deployment

<!-- The POSITION of one deployable unit in the platform infra. A deployable is
     whatever actually ships: the whole system when it ships as one, or one part
     whose Deployed column in {DOCS_ROOT}/architecture.md says "separately".
     Shared infra (clusters, envs, CI/CD conventions, common rules) is in the
     platform-infrastructure doc — reference it, document only what's specific
     here. Operations only, not the language/framework stack (that's the README).
     Never invent — TBD instead. -->

**Governing ADR(s):** {{ADR-NNN link, or "—"}}

## What ships here

| Field | Value |
| --- | --- |
| **Parts carried** | {{the parts this unit deploys, linked to each one's architecture.md — or "the whole system; it does not divide"}} |

Delete this section only when the system does not divide into parts at all. When
it does, this list is what tells a reader that a rollback here also rolls back
every part named in it.

## Position in the Infra

| Aspect | Value |
| --- | --- |
| Deploys to | {{cluster / namespace / env}} |
| Build artifact | {{container image — registry path}} |
| Scaling unit | {{replicas; what triggers scale}} |

## Infra dependencies

| Dependency | Instance / path | Purpose |
| --- | --- | --- |
| {{database — e.g. PostgreSQL}} | {{db-<name>}} | {{storage}} |
| {{message broker — e.g. Kafka}} | {{shared cluster, topics …}} | {{events}} |
| {{secret store}} | {{secret/<name>/*}} | {{secrets}} |

## Networking

- **Ingress:** {{route, who can reach it}}.
- **Egress:** {{external systems and other deployables it calls}}.

Calls between parts that ship *inside* this unit are not networking — they are
in-process, and they belong in the architecture document, not here.

## Build

- {{Build/image targets specific to this repo. Base image per platform convention.}}

## CI/CD

{{Only what's specific beyond the platform pipeline convention. Pipeline source: {{path to CI config}}. Trigger: {{merge to <branch> → <env>}}.}}

## Deploy & Rollback

- **Strategy:** {{per platform default, or specific to this deployable}}.
- **Rollback:** {{exact steps / command to roll back this deployable}}.
- **Migrations:** {{how DB migrations run relative to deploy}}.

## Rule deltas

{{Only the platform common-rules this deployable overrides, and why. If none: "none".}}

## References

- → Platform infrastructure (the shared substrate): `{DOCS_ROOT}/ops/platform-infrastructure.md`
- → System architecture: `{DOCS_ROOT}/architecture.md`
- → Architecture of each part carried: `{DOCS_ROOT}/<parts term>/<name>/architecture.md`
  (when this file sits beside one of them, the relative link `[architecture.md](architecture.md)` is enough)
- → Governing ADR(s): {{link, or —}}
