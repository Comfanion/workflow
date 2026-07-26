---
name: runbook-writing
description: Write or review a STANDING operational runbook — one recurring operation, written down so someone who did not write it can execute it correctly under pressure. Covers the deploy and rollback procedures the project performs repeatedly, and any other recurring operation it depends on (restore from backup, fail over a database, rotate a credential, drain a node, replay a dead-letter queue). Fire when the user wants to "write a runbook", "document the rollback procedure", "write down how we restore from backup", "what do we do when X happens", "we keep doing this manually and nobody else knows how", "document the on-call procedure", or mentions "runbook", "operational procedure", "recovery procedure", or "escalation steps". Writes `{DOCS_ROOT}/ops/runbooks/<operation>.md`, one file per trigger. NOT for shipping a specific version — the per-release runbook (`{DOCS_ROOT}/ops/release-<version>.md`) is version-scoped and belongs to `release-engineering`; this one is standing and outlives every release. NOT for deciding how bad a live incident is or which path to take (`incident-triage`). NOT for finding out why something broke (`systematic-debugging`). NOT for describing the substrate (`platform-infrastructure`) or one deployable's standing position in it (`service-deployment`) — a runbook references those, it does not restate them.
---

# Runbook Writing

A runbook is read at 3am by someone who did not write it, while something is broken. Every rule below follows from that one fact.

It is **not** a design document about deployment, and not an explanation of how the system works. It is a procedure: here is the condition that means run me, here are the steps in order with the actual commands, here is what you should see after each one, and here is the point at which you stop and wake someone up.

The test for every line: **could a competent person who has never seen this system execute it, right now, without asking a question?** If not, the line is not finished.

## The boundary against the per-release runbook — this is the one statement of it

Two documents are called "runbook" in this project and they are different artifacts. `release-engineering` owns the first, this skill owns the second.

| | `{DOCS_ROOT}/ops/release-<version>.md` | `{DOCS_ROOT}/ops/runbooks/<operation>.md` |
|---|---|---|
| **Scope** | one version | one recurring operation |
| **Lifecycle** | written before that deploy, closed when the release closes | standing — maintained, re-verified, outlives every release |
| **Reader** | the person shipping it, with full context | someone who did not write it, mid-incident |
| **Answers** | is *this* version ready, and how do we revert *it* | when X happens, what do we do |

The connection between them is a link, never a copy: a release runbook's Rollback section **references** the standing rollback runbook for the mechanism and states only what is specific to that version (the trigger thresholds for this change, whether its migration is reversible). Inlining the procedure into a release document buries it — the next incident is in a different release, and nobody finds it.

## When a runbook is worth writing

Write one when **all three** hold. Anything less is a note in the infrastructure document, not a runbook:

1. The operation recurs, or will be needed at an unpredictable time.
2. Getting it wrong has a real cost — data loss, extended downtime, a broken rollback.
3. Someone other than its author will have to run it.

Do not write one for an operation that happens once, for a fully automated pipeline stage with no human step (document the automation instead), or as a place to explain architecture.

## One trigger, one file

Each file covers exactly one trigger condition. Two triggers mean two files, even when the steps overlap — a reader arriving with a symptom must land on one procedure, not scan a combined document for the half that applies. Name the file for the operation (`rollback-deploy.md`, `restore-from-backup.md`, `failover-primary-db.md`), not for the system.

Where a runbook names a part of the system, use the word the architecture declared in its **Parts term** row (`{DOCS_ROOT}/architecture.md`) — modules, domains, services, contexts. The platform picks no vocabulary.

## What every runbook contains

- **Trigger** — the observable condition that means "run this", stated so it can be checked: an alert name, a metric crossing a threshold, a specific error string, a failed health check. "When things look wrong" is not a trigger.
- **Severity and blast radius expectations** — what the reader should already have concluded via `incident-triage`, so they can confirm they are in the right procedure.
- **Before you start** — the access required and where credentials live (the *path*, never the secret), the target environment, who to notify before touching anything, and how long the procedure normally takes.
- **Steps** — numbered, one action each, in order. Every step carries three things: the literal command or UI action, **what you should see** if it worked, and **what to do if you do not see it**. A step missing its check is a step the reader cannot confirm.
- **Stop conditions** — the points at which the reader must stop and escalate rather than continue improvising, and who to escalate to **by role** (on-call owner, database owner), never by personal name — names go stale and a stale name at 3am is a dead end.
- **Backing out** — if this procedure makes things worse partway through, how to return to the state before step 1. If it cannot be backed out after a given step, say which step is the point of no return and say it loudly.
- **After** — how to confirm the system is actually healthy, and what to record (the incident/bug id, what was run, what happened).
- **Last verified** — a date and the role that verified it. A runbook nobody has executed is a hypothesis; the date is what tells the reader how much to trust it.

## Discipline

- **Never write a command you have not run or had confirmed.** This is the strictest version of the project's never-invent rule, because a wrong command here is executed under pressure by someone with no context. Unverified steps are marked `⚠️ TBD` and the runbook says so at the top rather than reading as complete.
- **No step that cannot be executed.** "Ensure the service is healthy" is not a step. "Run `curl -fsS https://<host>/healthz`; expect `200` and `"status":"ok"`" is. Rewrite every instruction that starts with *ensure*, *verify that*, *make sure*, or *check that* into a command and an expected result.
- **Reference, don't restate.** Cluster names, namespaces, secret paths, and pipeline stages belong to `{DOCS_ROOT}/ops/platform-infrastructure.md` and the deployable's own `infrastructure.md` (`{DOCS_ROOT}/ops/infrastructure.md`, or `{DOCS_ROOT}/<parts term>/<name>/infrastructure.md`). Link them. A copied cluster name drifts and then misroutes someone mid-incident.
- **No secrets, ever.** Reference the secret path; never the value. A runbook is one of the most widely-read documents in a project.
- **Assume no context and no patience.** No background, no rationale, no "as you know". If a step needs a reason, one clause after the command — not a paragraph before it.
- **Prune what is stale.** A step for a system that no longer exists is worse than a missing step, because it will be followed.

## How to write it

1. **Watch or perform the operation once**, or have the person who does it walk through it. Do not write it from the architecture documents — those describe intent, and a runbook must describe what actually happens.
2. **Name the trigger first.** If you cannot state a checkable condition, this is not a runbook yet.
3. **Load `references/template.md`** and fill it.
4. **Write each step as command → expected result → what if not.** Where you do not know the expected result, mark it `⚠️ TBD` rather than guessing.
5. **Mark the point of no return**, if the procedure has one.
6. **Dry-run it** where the system allows (a staging environment, a `--dry-run` flag), and record the date under Last verified. If it could not be dry-run, record that instead — an unverified runbook that admits it is honest; one that does not is a trap.
7. Write to `{DOCS_ROOT}/ops/runbooks/<operation>.md`.

## Reviewing an existing runbook

Read it as though you had never seen the system, and mark every place you would have to ask a question. Each mark is a defect. The failures that matter most, in order: a step with no expected result; a personal name in the escalation path; a command that no longer matches the system; a missing point-of-no-return; a Last verified date old enough that nobody can vouch for it.

## Roles

Written for whoever holds the devops/operations role (on a team, the on-call owner; solo, you) — normally the person who performs the operation, because a runbook written by someone who has not run it is a guess. Reviewed by someone who has *not* run it, since they are the only one who can tell whether the steps stand on their own. Upstream it consumes `platform-infrastructure` and the deployable's `infrastructure.md`; downstream `incident-triage` routes a classified incident to the matching runbook, and `release-engineering` links the rollback one from each release.
