---
name: review-performance
description: "Review a code change for performance defects only — the performance dimension of a code review. Use when the user says \"performance review\", \"perf pass\", \"is this slow\", \"will this scale\", \"too many queries\", \"check for N+1\", \"any allocation/blocking issues\", or when code-review dispatches the performance pass. Finds: N+1 queries, hot-path allocations, inefficient queries/algorithms, blocking IO on latency paths, unbounded work, leaked resources — each cited at `file:line` with the cost and fix, severity pinned to whether the path is hot (per-request / core data path / user-visible latency). One focused lens: does NOT judge security, style, or correctness and does NOT author performance standards or budgets — for \"what's our latency budget\", \"what counts as a hot path\", or \"add an anti-pattern to the standard\", use `standards-performance` instead; this skill consumes that artifact. Returns performance findings with a PERFORMANCE: PASS | FINDINGS verdict."
---

# Review — Performance

The performance dimension of a code review. One job: find work this change does that it does not need to do, especially on hot paths and at scale. Most performance bugs are invisible at N=1 and fatal at N=10000.

## Scope
Applies to changes touching loops over collections, DB/network calls, request handlers, batch jobs, serialization, caching, or concurrency. Pure config/docs changes → PASS, say so.

## Read-only
Read the code under review; write only to the review artifact. Never edit, append to, or reformat a file you are judging — a reviewer that can change its subject can make the subject match its verdict, and the verdict then measures nothing. Findings go in the output below as `path/file:line` → issue → fix; applying the fix is the author's job.

## Source of truth: `{DOCS_ROOT}/standards/performance.md`
The project's `standards-performance` artifact decides what counts as a hot path, the latency/throughput budgets, and the anti-pattern list — load it via `using-standards` before reviewing. The checklist below is the **baseline** when no artifact exists; if `performance.md` exists, prefer its concrete budgets and its hot-path enumeration over these defaults. If a recurring class of finding is not in the artifact, file an update against `standards-performance`.

## Checklist — work each item
For each: checked → finding, or "checked, clean".

- **N+1:** no query inside a loop; batch/join/preload instead. Look at every loop that touches IO.
- **Query efficiency:** indexed columns in WHERE/JOIN; no `SELECT *` on wide tables; no full-table scans on hot paths; pagination on unbounded results.
- **Algorithmic:** no accidental O(n²) (nested scans, repeated `.contains` on a list); right data structure (set/map vs list).
- **Allocations:** no needless allocation in hot loops; reuse buffers; avoid repeated string concatenation in loops.
- **Blocking:** no synchronous/blocking IO on an async or request-latency path; no lock held across IO.
- **Unbounded work:** inputs that scale with user data have limits/streaming, not load-everything-into-memory.
- **Resources:** connections, files, streams closed; no leaks; pools sized.

## Evidence discipline (anti-slop)
- Each finding cites `path/file:line`, the cost (what scales and how), and the fix.
- State the assumed scale ("hot path, per-request" vs "one-off migration") — a finding's severity depends on it.
- Do not flag micro-optimizations on cold paths as if they mattered.

## Output
```
PERFORMANCE: {PASS | FINDINGS}
- [MED] `path/file:line` — {what scales badly, at what N} → {fix}
```
Performance findings are usually MEDIUM (shape, rarely block) — except an O(n²)/N+1 on a hot path at real scale, which is HIGH.

**What counts as a hot path** — pin the call, don't leave it to reviewer mood. A path is hot when any of these holds:

- it runs per-request or per-event (not one-off: a migration or admin script is cold);
- it sits on a core data path — ingestion, search, sync — where volume is the product;
- its cost is visible in a user-facing response time.

A finding **blocks** (HIGH) when the impact is user-visible or the cost grows unbounded with data or traffic — O(n²)/N+1 qualifies regardless of today's frequency, because n grows even when req/s doesn't. Everything else on a cold path is MEDIUM at most. The rule is auditable: name which clause fired in the finding.
