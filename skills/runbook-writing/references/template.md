---
type: runbook                                 # controlled vocab — primary filter for agents
title: {{Operation}} — Runbook
description: {{one line — the condition this runbook is run under}}
domain: {{the part or deployable this operates on}}   # dedup axis: one runbook per trigger
status: draft                                 # draft | approved | deprecated | superseded
tags: [{{tag}}, {{tag}}]
timestamp: {{YYYY-MM-DDThh:mmZ}}                 # OKF timestamp — last meaningful change
last_verified: {{YYYY-MM-DD}}                 # when someone last RAN this, not edited it
verified_by: {{role, not a personal name}}
owner: {{role}}
related: []                                    # cross-links; prevents orphan duplicates
---

# {{Operation}} — Runbook

<!-- Read at 3am by someone who did not write it. One trigger per file. Every
     step = command + what you should see + what to do if you don't see it.
     Never a command you have not run — mark ⚠️ TBD instead. Never a secret
     value, only its path. Never a personal name in escalation, only a role. -->

> ⚠️ **This runbook contains unverified steps** — {{delete this line once none remain, or name which steps}}.

## Trigger

**Run this when:** {{the observable, checkable condition — alert name, metric over threshold, specific error string, failed health check}}.

**Do NOT run this when:** {{the nearby condition that has a different procedure, and which runbook that is}}.

Expected severity: {{S1 | S2 | S3 | S4 — per `incident-triage`}}. If the situation does not match, stop and re-triage.

## Before you start

| | |
| --- | --- |
| **Affects** | {{which part(s) and which deployable — name them with the project's declared parts term, and link its `infrastructure.md`}} |
| **Access needed** | {{roles/permissions required}} |
| **Credentials** | {{the PATH in the secret store — never the value}} |
| **Environment** | {{which one, and how to confirm you are pointed at it}} |
| **Notify first** | {{role and channel}} |
| **Typical duration** | {{minutes}} |

Confirm you are on the right target before step 1:

```
{{command that prints the current context/environment}}
```
Expect: `{{the exact expected output}}`. If it shows anything else, stop — you are pointed at the wrong system.

## Steps

### 1. {{What this step accomplishes}}

```
{{the literal command}}
```

- **Expect:** {{the exact output, status, or state that means it worked}}
- **If not:** {{the specific next action — retry, skip to step N, or stop and escalate}}

### 2. {{What this step accomplishes}}

```
{{the literal command}}
```

- **Expect:** {{…}}
- **If not:** {{…}}

<!-- Repeat per step. One action per step. A step with no Expect line is unfinished. -->

> 🛑 **Point of no return — step {{N}}.** After this step, {{what can no longer be undone}}. Do not proceed unless {{the condition}}. Delete this block if the procedure is reversible throughout.

## Stop and escalate

Stop immediately and escalate if any of these is true:

- {{condition — e.g. step 3 reports a checksum mismatch}}
- {{condition}}

| Escalate to | Role | How to reach |
| --- | --- | --- |
| First | {{on-call owner}} | {{channel / rota link}} |
| If unavailable | {{role}} | {{channel}} |

Say what you have already run when you escalate — the steps completed, and the last output you saw.

## Backing out

To return to the state before step 1:

```
{{the literal command(s), in order}}
```
Expect: {{…}}

{{If backing out is impossible after a certain step, say which and what the alternative is.}}

## After

- **Confirm healthy:**
  ```
  {{the check command}}
  ```
  Expect: {{…}}
- **Watch for {{duration}}:** {{the metric or dashboard, and the value that means it is still good}}
- **Record:** the incident/bug id, which steps ran, what the output was, and anything this runbook got wrong.

If this runbook was wrong or incomplete, fix it now while the detail is fresh — that edit is worth more than the incident write-up.

## References

- → Substrate: `{DOCS_ROOT}/ops/platform-infrastructure.md`
- → This deployable: `{DOCS_ROOT}/ops/infrastructure.md` or `{DOCS_ROOT}/<parts term>/<name>/infrastructure.md`
- → Architecture of the affected part: `{DOCS_ROOT}/<parts term>/<name>/architecture.md`
- → Governing ADR(s): {{link, or —}}

## Verification log

| Date | Verified by (role) | How | Result |
| --- | --- | --- | --- |
| {{YYYY-MM-DD}} | {{role}} | {{dry-run / staging / real incident}} | {{worked as written / corrected steps N, M}} |
