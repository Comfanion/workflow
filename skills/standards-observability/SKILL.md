---
name: standards-observability
description: "Author or update the project's observability standard — starting from the **question inventory** (for every lane, tick, job, transition, retry, give-up and shutdown, the question an operator asks at 3am and where the answer comes from), then the three signals (metrics, tracing, structured logging), RED/USE, naming and label conventions, cardinality rules, span and context propagation, the correlation id, and what must never reach a log. Use whenever the user wants to write/define observability standards, set metric naming or label rules, define tracing/span conventions, write logging rules, audit whether the system can answer an operational question, or mentions \"observability standards\", \"metrics conventions\", \"logging standards\", \"tracing rules\", or \"we can't tell what happened\". A question the system cannot answer is a recorded DEFECT, not a nice-to-have. Writes one topic doc into the project's standards source. Rules only — the runnable collector/agent config, dashboards, and alert rules live in the project's infrastructure/deployment docs and the boilerplate; this doc states the convention and cites its governing ADR. Tool-neutral: the metrics/tracing/logging vendor is a placeholder. The source of truth `dev`, `code-review`, and `incident-triage` use to judge instrumentation."
---

# Standards — Observability

Instrumentation written signal-first produces a system that emits a lot and answers nothing. The standard therefore starts from the operator, not the exporter: **which questions must be answerable, where each answer comes from, and which questions currently have no answer.** Naming, cardinality and correlation are how the answers stay usable — they are not the point of the doc.

```
A QUESTION THE SYSTEM CANNOT ANSWER WITH DATA IS A DEFECT.
RECORD IT AND FIX IT — DO NOT ANSWER IT FROM INFERENCE.
```

This is not a quality bar to aspire to. Inferring an answer produces a stated mechanism that later has to be retracted, and the retraction costs more than the missing metric would have.

This doc is one topic in the project's standards source (the `standards` umbrella decides where that source lives and which topics a project needs). Read `authoring-standards` for the cross-cutting rules every standard obeys. This skill covers only what's specific to *observability*: the question inventory, metrics, tracing, and structured logging (logging is a subsection here, not a separate doc). Template (its final section is the validation checklist): `references/template.md`.

## The question inventory comes first

Before a single metric is named, enumerate the things the system *does* — each lane, tick, scheduled job, state transition, retry, give-up, restart, shutdown — and for each one write the question an operator asks at 3am and where the answer comes from:

| Thing | Operator question | Answer source | Status |
|-------|-------------------|---------------|--------|
| retry loop | how many attempts were made before we gave up, and on what? | `x_retry_attempts_total{outcome}` | answered |
| browser shutdown | did it close on idle TTL or crash? | — | **OBS-GAP-03** |

An `Answer source` of `—` is a **logged defect**, not a backlog wish. It gets an `OBS-GAP-NN` id in the inventory row on the spot, so the standard is auditable against the running system rather than being a list of conventions nobody can fail.

The inventory is the spine of the artifact (§0 of the template) and every metric, span and log field in the later sections exists because a row points at it. A signal no row points at is a candidate for deletion; a row with no signal is the work.

## Where a gap is recorded — and why there

1. **The inventory row itself is the record.** `OBS-GAP-NN` lives in `{DOCS_ROOT}/standards/observability.md` next to the question it fails to answer. Keeping it there is what makes the doc auditable: a reader sees coverage and holes in one table, and the gap cannot be closed by quietly deleting a ticket.
2. **A gap deliberately left open graduates to the ledger.** Once someone decides not to fix it this increment, it needs a deadline, an owner and a trigger — fields `standards-temporary-decisions` already defines. File a `TD-NN`, cross-reference it from the inventory row, and `decomposition` will pull it into an increment by deadline.

No new artifact type. The inventory answers "what is missing"; the ledger answers "who fixes it and by when". A gap that is being fixed now is just work — put it in the story, not the ledger.

## The six shapes a gap takes

Each has a name and a test an author applies to their own instrumentation. These are the shapes that recur; a row that survives all six is answerable.

| Shape | The failure | The test |
|-------|-------------|----------|
| **Hidden unit** | An aggregate that hides the unit the operator actually asks about. The total moved, so something worked — but not which group, tenant, lane or shard. | For every aggregate, name the unit an operator would ask about. If the number cannot be sliced to that unit, the aggregate is the defect. |
| **Uncounted event** | Something the system does thousands of times that nothing counts. It shows up in a log line, or nowhere. | Walk every branch that ends a unit of work — success, retry, give-up, timeout, crash, skip, drop. A branch with no counter is a gap. |
| **Could-vs-is** | A check that answers "could this work" instead of "is this working". Pre-flight, readiness, config validation — all green while the thing is dead. | For each health check ask: does a PASS mean it *did* work just now, or only that it could start? If nothing reports live state, that is the gap. |
| **Derived-only fact** | The fact is reconstructible — from a timestamp difference, a join, or a column written for another purpose — but never emitted. Derivable is not answerable; under pressure nobody derives it correctly. | If answering needs a join, a subtraction, or a side-effect column, emit the fact directly instead. |
| **No authority** | Several plausible ways to compute the answer and no stated winner, so two estimates disagree by an order of magnitude and the argument replaces the fix. | If two competent people could compute it two ways, name the one authoritative source in the doc and say the others are approximations. |
| **Ambiguous line** | One log line or event that reads identically for several distinct causes, so it is useless in the incident where it matters. | For each line, list the distinct causes that can produce it. More than one → add a discriminating field, don't rely on the message text. |

## Two hard rules

- **A count needs its denominator.** A bare numerator is not an answer: "5 succeeded" reads as fine and may be 5 of 900. Emit the total alongside the count, or emit the ratio. This applies to logged summaries as much as to metrics.
- **A zero must be distinguishable from a not-run.** Absence of data and a measured zero are different facts and must not render the same. A lane that ran and processed nothing, and a lane that never started, must be told apart — by an explicit run/attempt counter, an emitted zero, or a heartbeat.

## What this standard must cover

1. **The question inventory** — every lane/tick/job/transition/retry/give-up/shutdown, its operator question, its answer source, and an `OBS-GAP-NN` for each unanswered row. This section comes first and everything below serves it.
2. **Philosophy + the three signals** — one line on what the project optimizes for, then the role of each signal (metrics = aggregate health, traces = request lifecycle, logs = discrete events) and the **correlation id** that joins them.
3. **Metrics** — what to instrument (RED for request-driven, USE for resources), metric naming + unit convention, label/tag conventions, the cardinality budget, and SLI/SLO linkage.
4. **Tracing** — span naming + attributes, context/correlation-id propagation across boundaries, what earns a span, and the sampling rule.
5. **Logging** (folded subsection) — structured format, log levels and when each applies, the required fields, what must NEVER be logged (secrets/PII/tokens — cross-ref `standards-security`), and the volume/sampling rule.
6. **Correlation + retention** — the one id that stitches logs+traces+metrics, and a pointer to where retention/topology is owned (the system-level infrastructure docs), not the numbers themselves.

## How to write it

1. **Build the inventory before naming a signal** — walk the architecture for every lane, tick, job, transition, retry, give-up and shutdown; write the operator question for each; only then choose the metric, span or field that answers it. Then run the six shapes over each row and the two hard rules over every count.
2. **Read the architecture and `standards-coding`** — service/layer names used in metric labels and log fields must match the architecture, or queries written against one service don't transfer.
3. **Keep the vendor a placeholder** — the template is tool-neutral on purpose. Fill `{{metrics backend}}` / `{{tracing backend}}` / `{{log store}}` with whatever the project actually runs (e.g. Prometheus/OpenTelemetry/Grafana/Loki/Tempo/Datadog/ELK). Don't bake a stack this project doesn't use.
4. **Anchor budgets to `standards-performance`** — where a question is "are we inside budget", the answer source is the SLI that measures the target defined there; don't restate the number here.
5. **Set a real cardinality budget** — name the labels that are allowed and forbid unbounded ones (user id, request id, full URL path). High cardinality is the most common way a metrics bill and a query both blow up.
6. **Cite the governing ADR** — if a convention traces to a decision (e.g. "one correlation id format across all services", "sampling at N%"), link the ADR via `{{ADR-NNN link}}`; the ADR holds the *why*.
7. **The runnable config lives elsewhere** — the collector/agent config, dashboards, alert rules, and retention topology are owned by `platform-infrastructure` (the shared observability substrate) and the boilerplate. State the convention here and **reference** those artifacts; don't paste a copy that will drift.
8. **Draft from `references/template.md`; validate against the Checklist section of that template.**

## Metrics — sensible conventions

Adjust to the project; record the reason for any deviation in the doc.

| Concern | Convention | Why |
|---------|-----------|-----|
| Request-driven services | RED: Rate, Errors, Duration | The three numbers an incident starts from |
| Resources (pools, queues, CPU) | USE: Utilization, Saturation, Errors | Where capacity problems show first |
| Naming | `unit`-suffixed, `_total` for counters, base SI units (seconds, bytes) | Queries and dashboards stay portable |
| Labels | bounded set only; service, env, version, endpoint, status | Cardinality stays finite |
| Forbidden labels | user id, request/trace id, raw path, free text | Each is an unbounded dimension |

## Logging — required fields (the part that makes correlation real)

Every log line must carry: timestamp, level, message, the **correlation/trace id**, and the service identity (service, env, version). Without the correlation id a log cannot be joined to its trace, and the three signals stop being one story. The runnable shipping config lives in the boilerplate; this doc states which fields are mandatory and what must never appear (secrets, tokens, full PII — cross-ref `standards-security`).

## Update signals — when this standard is failing

- **An incident asks a question the inventory doesn't hold** → add the row, name the shape it fell into, log the `OBS-GAP-NN`. This is the primary signal; the ones below are secondary.
- Someone answers an operational question from inference and is later corrected → the same gap, found the expensive way. Record it.
- Cardinality blows up (slow queries, surprise bill) → tighten the label budget; name the offending label as forbidden.
- An incident can't be traced end to end → the correlation id isn't propagated somewhere; add the boundary to the propagation rule.
- A secret or PII field shows up in logs → add it to the never-log list and cross-ref the security standard.
- A new signal type appears (profiling, events) → add a subsection with its naming + correlation rule.
- A metric no inventory row points at → drop it; emitting is not free and an unread metric hides the missing one.

File the update through `authoring-standards` (review before it propagates); don't fix it in a reviewer's head.

## Related

`standards` (umbrella — which topics, where the source lives) · `authoring-standards` (cross-cutting authoring rules + ADR/boilerplate discipline) · `using-standards` (how `dev`/review load and apply this) · `standards-coding` (production-code sibling; service/layer names must agree) · `standards-performance` (the latency/throughput budgets this standard measures) · `standards-security` (no secrets/PII/tokens in logs — the never-log list defers there) · `standards-temporary-decisions` (where an `OBS-GAP-NN` graduates when its fix is deliberately deferred: deadline, owner, trigger) · `incident-triage` (the consumer — it asks the inventory's questions under pressure; a question it cannot answer comes back here as a gap). `platform-infrastructure` owns the runnable observability topology — collector/agent config, dashboards, alert rules, and retention; this standard states the conventions those artifacts implement and references them, never duplicates them.
