---
type: story                                   # controlled vocab — primary filter for agents
title: "Story {{E}}.{{N}}: {{title}}"
description: {{one line — the user-facing slice this story delivers}}
domain: {{domain/module this story belongs to}}   # dedup axis: find existing stories in this domain
status: draft                                 # draft | ready | in_progress | review | done
tags: [{{tag}}, {{tag}}]                       # free-form filter labels
id: {{PREFIX}}-S{{E}}-{{N}}
epic: {{PREFIX}}-E{{E}}
size: M                                       # XS | S | M | L | XL (prefer M)
estimate: {{points}}                          # Optional: ENTERPRISE only (1,3,5,8,13)
stage: {{increment}}                          # WHICH INCREMENT this story is delivered in.
                                              # Value = a name from the Increments table in
                                              # {DOCS_ROOT}/roadmap.md (default: whatever the
                                              # parent epic declares). The project names its own
                                              # (poc / mvp / pilot / …) — never invent one here.
                                              # OMIT the line if the project has not named its
                                              # increments ahead. A story with NO stage is IN THE
                                              # CURRENT increment — delivered, never deferred.
updated: {{YYYY-MM-DDThh:mmZ}}                 # OKF timestamp — last meaningful change
related: []                                    # cross-links; e.g. the parent epic, acceptance-criteria
---

# Story {{E}}.{{N}}: {{title}}

<!-- Size guide:
  XS: 1-2 tasks (trivial)
  S: 2-4 tasks
  M: 4-8 tasks ← Prefer this!
  L: 8-12 tasks (consider splitting)
  XL: 12+ tasks (MUST split!)
-->

---

## Goal

{{one_sentence_describing_what_user_or_system_can_do_after_this}}

**Context:** This story is part of Epic {{E}} ({{epic_title}}). It focuses on {{specific_aspect}}.

**Out of Scope:**
- {{what_this_story_does_NOT_do}}

<!-- e.g.
Implement CRUD operations for Task entity following project architecture.

**Context:** This story is part of Epic 1 (Task Management Core). It focuses on the domain layer and repository.

**Out of Scope:**
- HTTP handlers (separate story)
- Notifications (separate epic)
-->

---

## Units Affected

| Unit | Action | Description |
|------|--------|-------------|
| → Unit: `{{unit}}` | Create | {{what_is_created}} |
| → Unit: `{{unit}}` | Modify | {{what_changes}} |

---

## Required Reading

**Before starting, read these documents:**

| Document | Section | Why |
|----------|---------|-----|
| → the project conventions guide | All | Project patterns, conventions |
| → `{DOCS_ROOT}/standards/coding.md` | All | **MANDATORY** — code style, patterns |
| → `{DOCS_ROOT}/standards/testing.md` | All | Test types, coverage targets, structure |
| → `{DOCS_ROOT}/standards/<sibling>.md` | Surface | Add `security.md`/`performance.md`/`api.md`/`database.md`/`git.md` as the story's surface dictates (loaded by `using-standards`) |
| → Unit: `{{unit}}` | Data Model | Field definitions, constraints |
| → `{DOCS_ROOT}/architecture.md` | {{module}} Module | Service structure, events |
| → Epic: `{{epic_path}}` | Technical Decisions | ADRs for this epic |

<!-- e.g.
| → the project conventions guide | All | Project patterns, naming |
| → `{DOCS_ROOT}/standards/coding.md` | All | **MANDATORY** — architecture, error handling |
| → Unit: `Task` | Data Model, Operations | Fields, validation rules |
| → `{DOCS_ROOT}/architecture.md` | Task Module | Internal services, events |
| → `{DOCS_ROOT}/architecture.md#error-handling` | Error Handling | Error codes format |
-->

---

## Acceptance Criteria

<!-- Id = `<story-id>-AC<n>`, e.g. `{{PREFIX}}-S{{E}}-{{N}}-AC1`. `<n>` is assigned once and
     NEVER reused or renumbered: a criterion inserted later takes the next unused number, a
     deleted one's number is retired. Downstream tests, reviews, and defects cite these ids.
     "Proven by" = the test case id / test node id / command that shows it holds, or the word
     `unproven`. Never leave it blank — an unproven criterion must look unproven. -->

Story is complete when every criterion below is met and none is `unproven`:

| AC ID | Criterion | Proven by |
|-------|-----------|-----------|
| {{PREFIX}}-S{{E}}-{{N}}-AC1 | {{user_can_or_system_does}} | unproven |
| {{PREFIX}}-S{{E}}-{{N}}-AC2 | {{edge_case_handled}} | unproven |
| {{PREFIX}}-S{{E}}-{{N}}-AC3 | {{error_case_handled}} | unproven |

Plus the standing bar, which is not criterion-scoped:
- [ ] Tests pass (unit + integration)
- [ ] Follows `docs/standards/coding.md` (and any sibling that applied)
- [ ] No lint errors

<!-- e.g.
| AC ID | Criterion | Proven by |
|-------|-----------|-----------|
| TASK-S1-01-AC1 | User can create task with title and description | `internal/task/domain/task_test.go::TestNewTask_Valid` |
| TASK-S1-01-AC2 | Empty title returns validation error (400, TASK_001) | `internal/task/domain/task_test.go::TestNewTask_EmptyTitle` |
| TASK-S1-01-AC3 | Task ID is UUID format | unproven |

Write the full Given/When/Then for each id where the one-liner is not enough — see the
`acceptance-criteria` skill; the id and the "Proven by" entry stay the same either way.
-->

---

## Tasks

| # | Task | Output | Status |
|---|------|--------|--------|
| T1 | {{task}} | `{{file_path}}` | ⬜ |
| T2 | {{task}} | `{{file_path}}` | ⬜ |
| T3 | {{task}} | `{{file_path}}` | ⬜ |

---

### T1: {{task_name}}

**Goal:** {{what_this_achieves}}

**Read First:**
| Document | Section | What to Look For |
|----------|---------|------------------|
| → `{DOCS_ROOT}/standards/coding.md` | Naming | Struct/method naming |
| → `{DOCS_ROOT}/standards/coding.md` | Validation | Validation patterns |
| → Unit: `{{unit}}` | Data Model | All fields and types |
| → `{{existing_code_path}}` | Example | Similar implementation |

**Output Files:**
- `{{path/to/file}}`
- `{{path/to/file}}_test.go`

**Approach:**
1. {{step}}
2. {{step}}
3. Write tests: {{test_cases}}

**Done when:**
- [ ] {{specific_criterion}}
- [ ] Follows patterns from `docs/standards/coding.md`
- [ ] Tests pass

<!-- e.g.
### T1: Domain Model

**Goal:** Define Task entity with validation logic

**Read First:**
| Document | Section | What to Look For |
|----------|---------|------------------|
| → `{DOCS_ROOT}/standards/coding.md` | Domain Layer | Entity patterns |
| → `{DOCS_ROOT}/standards/coding.md` | Validation | How to validate |
| → `{DOCS_ROOT}/standards/coding.md` | Errors | Error types, codes |
| → Unit: `Task` | Data Model | All fields |
| → `internal/user/domain/user.go` | Example | Similar entity |

**Output Files:**
- `internal/task/domain/task.go`
- `internal/task/domain/task_test.go`

**Approach:**
1. Create Task struct with fields from Unit doc
2. Add NewTask() constructor with validation
3. Add Validate() method
4. Write tests: valid task, empty title, invalid status

**Done when:**
- [ ] Task struct matches Unit data model
- [ ] Validation follows `docs/standards/coding.md` patterns
- [ ] Error codes match architecture.md#error-handling
- [ ] Tests cover happy path + all error cases
-->

---

### T2: {{task_name}}

**Goal:** {{what_this_achieves}}

**Depends on:** T1

**Read First:**
| Document | Section | What to Look For |
|----------|---------|------------------|
| → `{DOCS_ROOT}/standards/coding.md` | Repository | Interface patterns |
| → `{DOCS_ROOT}/standards/database.md` | Query patterns | SQLC usage, parameterized queries |
| → `{{similar_repo_path}}` | Example | Query patterns |

**Output Files:**
- `{{path}}`

**Approach:**
1. {{step}}
2. {{step}}

**Done when:**
- [ ] {{criterion}}
- [ ] Uses SQLC per `docs/standards/database.md`

---

### T3: {{task_name}}

**Goal:** {{what_this_achieves}}

**Depends on:** T1, T2

**Read First:**
| Document | Section | What to Look For |
|----------|---------|------------------|
| → `{DOCS_ROOT}/standards/coding.md` | Use Cases | Handler patterns |
| → `{DOCS_ROOT}/standards/testing.md` | All | Test structure, coverage targets |

**Output Files:**
- `{{path}}`

**Done when:**
- [ ] {{criterion}}
- [ ] Integration tests pass

---

## Notes

- {{important_implementation_detail}}
- {{gotcha_or_warning}}

---

## Security Checklist

Before marking story as done, verify:

- [ ] **Input Validation**: All user inputs validated/sanitized
- [ ] **Authentication**: Protected endpoints require auth
- [ ] **Authorization**: User can only access their own data
- [ ] **Secrets**: No hardcoded passwords, tokens, API keys
- [ ] **SQL Injection**: Using parameterized queries / ORM
- [ ] **XSS**: Output properly escaped (if frontend)
- [ ] **Sensitive Data**: PII/secrets not logged
- [ ] **Error Messages**: No sensitive info in error responses

---

## Definition of Done

- [ ] All acceptance criteria met — every AC id has a "Proven by" entry, none says `unproven`
- [ ] All tasks completed
- [ ] Security checklist passed
- [ ] Code follows the relevant `{DOCS_ROOT}/standards/*.md` artifacts (coding + any sibling that applied)
- [ ] Any conscious shortcut taken is logged in `{DOCS_ROOT}/standards/temporary-decisions.md`
- [ ] Tests pass
- [ ] Code reviewed
- [ ] No lint errors

---

## Review

<!-- Reviewer (the reviewer role) appends review rounds here. DO NOT edit manually.
     Each review is appended as ### Review #N with verdict and action items.
     History is preserved for analytics. -->
