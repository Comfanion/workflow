# System Architecture Validation Checklist

Validate the system landscape (`{DOCS_ROOT}/architecture.md`) before per-part
design or epics. Produce PASS / WARN / FAIL.

"Part" below means whatever the document declared in its **Parts term** row —
domain, module, service, context. Checks marked **[deployed only]** apply to a
part that ships as its own unit; for a part compiled into a shared deployable
they are not applicable, and marking them N/A is the correct answer, not a gap.

## Topology justification
- [ ] The topology (monolith / modular monolith / microservices / event-driven) is recorded in an ADR.
- [ ] The **Parts term** row is filled — or the document states that this system does not divide.
- [ ] Every part traces to a real driver: independent scaling, team autonomy, fault isolation, a domain boundary, or a differing rate of change.
- [ ] No boundary exists "because microservices" — a split with no driver → WARN (paying distribution cost for nothing).
- [ ] A single-part answer was considered and rejected for a stated reason (or chosen).

## Parts inventory
- [ ] Each part owns exactly one business capability.
- [ ] No capability is spread across two parts.
- [ ] No part owns two unrelated capabilities (a split waiting to happen).
- [ ] Each row says whether the part is deployed separately or with the rest, and where its own architecture document lives (including the repository, if not this one).

## Data ownership (hard checks)
- [ ] Exactly one part owns each piece of data. (No owner, or two owners = hard FAIL.)
- [ ] Others read data only through the owner's API or events, never by querying its tables.
- [ ] **[deployed only]** No shared database between separately deployed parts. (Violation = hard FAIL.)
- [ ] Parts in one deployable may share a database — but the table-to-part ownership is written down. (Not written down = FAIL; sharing a database is not.)

## Communication between parts
- [ ] Every edge names sync vs async and its mechanism (in-process call, in-process event, REST/gRPC, broker topic).
- [ ] Every edge names a contract: the exported interface for an in-process part, the wire protocol and schema for a deployed one.
- [ ] Async interactions name the event and assume at-least-once + idempotent consumers.
- [ ] Transactions spanning parts have an explicit story: one database transaction for parts in one deployable, a Saga for separately deployed ones — never a distributed DB transaction.
- [ ] **[deployed only]** Calls that cross a network have a resilience pattern (timeout/retry/circuit breaker). In-process edges state the error contract instead.

## Dependency graph
- [ ] The graph of parts is a DAG — no cycles. (Cycle = hard FAIL: for services, a distributed deadlock and no independent deploy; for modules, no independent build or test.)

## Cross-cutting & NFRs
- [ ] AuthN/AuthZ is defined, including where it is enforced.
- [ ] Observability (tracing/log correlation across parts) is defined.
- [ ] Each system-level NFR (scaling, availability, fault isolation) maps to a concrete topology decision, not hand-waving. "The system scales as one unit" is a concrete answer; "we'll scale as needed" is not.

## Altitude
- [ ] The document stays at landscape level — no part's internal design leaked in (that belongs in the per-part architecture document, `{DOCS_ROOT}/<parts term>/<name>/architecture.md`).

## Verdict
PASS → proceed to per-part architecture (`service-architecture`).
WARN → minor gaps (e.g. unjustified split); note and proceed with caution.
FAIL → data-ownership violation, an undocumented shared store, or a cycle between parts; fix before any per-part design.
