---
name: code-review
description: "Use to judge finished code before merge — \"review this\", \"check the code / MR / PR\", \"is it safe to merge?\". Runs security, correctness, tests, performance and complexity lenses; returns APPROVE, CHANGES_REQUESTED or BLOCKED with file:line fixes. Overbuilding is a finding. Comments you received: receiving-code-review."
---

# Code Review (umbrella)

A code review answers one question: is this change safe and correct to merge? This skill is the **router and aggregator** — it does not hold one big checklist. It runs each review dimension as its own focused pass, then combines their verdicts. Splitting the review into dimensions is deliberate: a single monolithic checklist gets skimmed and rubber-stamped ("looks good") — the exact failure that lets AI slop and a hardcoded secret merge together. Each dimension forces a real, evidence-backed pass.

## Prepare before you read code

Reviewing code without knowing what it was supposed to do produces opinions, not findings. Before dispatching dimensions:

- Read the plan/story the change implements and list its acceptance criteria — these are what "correct" means.
- Load the project's standards via `using-standards` (default `{DOCS_ROOT}/standards/`) — each dimension reads its own source of truth: `coding.md` (correctness/style), `security.md` (security), `performance.md` (performance), `testing.md` (tests), `api.md` / `database.md` (surface-specific correctness).
- Identify the changed files (the diff / file list).
- Look up similar existing patterns so "this is wrong" is grounded in the project, not personal preference.

## Run the dimensions

Run each applicable dimension as its own focused pass. Each returns a dimension verdict and evidence-backed findings (`path/file:line` → issue → fix). A dimension that does not apply to this change returns PASS explicitly — it is never silently skipped.

| Dimension | Skill | Typical severity |
|---|---|---|
| Security | `review-security` | Critical — a real, exploitable finding |
| Correctness | `review-correctness` | Critical — wrong result on a main path; Important — unmet criterion |
| Tests | `review-tests` | Important — untested criterion or non-trivial path; Critical — failing suite that shows a wrong main-path result |
| Performance | `review-performance` | Important — impact is user-visible or cost grows unbounded (hot-path rule defined in `review-performance`); otherwise Minor |
| Complexity / maintainability | `review-complexity` | Important — overbuilding; Minor — other maintainability |

A dispatched reviewer runs these checks in sequence without spawning agents. Do not let one dimension's findings excuse skipping another — run all that apply.

## Aggregate the verdict

The overall verdict is decided by the highest-severity finding across all dimensions. Every finding is `Critical`, `Important` or `Minor`; these definitions are the single source for every review skill.

- **APPROVE** — no finding above Minor; the change may proceed. Minor findings are listed, not required.
- **CHANGES_REQUESTED** — at least one Important finding and no Critical one; fixable inside the current scope, then a fresh review. Examples: an untested acceptance criterion or non-trivial path, a requirement missing or built differently, overbuilding (a hand-written replacement of a standard-library / platform / installed-dependency feature, deletable code, a dependency / abstraction / config / file the brief does not allow).
- **BLOCKED** — at least one Critical finding; must not proceed. Examples: a security hole, data loss or corruption, a wrong result on a main path.

A finding is only useful if the author can act on it. Every action item names the exact location, the problem, and a concrete fix — `path/file.go:42 — DB timeout error swallowed → wrap and return a domain error`. "This could be cleaner" is not an action item. Prioritize ruthlessly: a hardcoded secret and a long function are not the same severity, and burying the first under ten of the second gets the dangerous one merged.

## How to report

Aggregate the dimension outputs into one short, actionable verdict — the caller acts on it directly:

```
**VERDICT: {APPROVE | CHANGES_REQUESTED | BLOCKED}**

Security:    {PASS | n findings}
Correctness: {PASS | n findings}
Tests:       {PASS (n/n) | FAIL — detail}
Performance: {PASS | n findings}
Complexity:  {PASS | n findings}

Action items (omit if APPROVE):
- [Critical]  `path/file.go:42` — {issue} → {fix}
- [Important] `path/file.go:100` — {issue} → {fix}
- [Minor]     `path/file.go:15` — {issue}
```

On APPROVE, state it plainly and note what was done well — confirming the strengths tells the author the review was real, not rubber-stamped. If the project keeps review history on the plan/story file, append each round as a dated block (Review #1, #2, …) rather than overwriting.

## Roles

Serves the reviewer role (on a team, the reviewer; solo, you). It reviews the developer's output against the approved plan and the security/quality gate by running the dimensions above — the reviewer does not approve their own code. APPROVE clears only the review gate. CHANGES_REQUESTED returns to the implementer under the correction limit in `orchestration`. BLOCKED stops the unit for escalation.

## Related

Code review is the code-level security/quality gate. Security also has earlier lenses: `security-requirements` (requirements-time abuse cases + security NFRs) and `threat-modeling` (design-time STRIDE). The `review-security` dimension verifies in code what those defined upstream.
