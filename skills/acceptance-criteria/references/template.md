---
type: acceptance-criteria                     # controlled vocab — primary filter for agents
title: PRD Acceptance Criteria
description: {{one line — the PRD whose FRs this doc makes testable}}
domain: {{product/domain name}}               # dedup axis: one acceptance-criteria doc per PRD
status: draft                                 # draft | approved | deprecated | superseded
tags: [{{tag}}, {{tag}}]                       # free-form filter labels
timestamp: {{YYYY-MM-DDThh:mmZ}}                 # OKF timestamp — last meaningful change
author: {{author}}
related: [docs/prd.md]                         # cross-links; prevents orphan duplicates
---

# PRD Acceptance Criteria

**PRD Version:** [X.Y]

---

## Overview

This document defines acceptance criteria for all Functional Requirements from the PRD.
Each FR must have testable acceptance criteria before implementation begins.

Every criterion has an id `<parent-id>-AC<n>` and a **Proven by** entry — a test case id, a test
node id, or the command whose output shows it. A criterion nothing proves yet says `unproven`;
the cell is never left blank. Numbers are assigned once per parent and never renumbered: a new
criterion takes the next unused `<n>`, a deleted one's number is retired.

---

## Acceptance Criteria by Domain

### [Domain 1: e.g., Catalog Management]

#### FR-001: [Requirement Title]

**Priority:** P0 | P1 | P2
**PRD Reference:** Section X.Y

**Acceptance Criteria:**

| AC ID | Given | When | Then | Proven by | Status |
|-------|-------|------|------|-----------|--------|
| FR-001-AC1 | [precondition] | [action] | [expected result] | TS-001 | Draft |
| FR-001-AC2 | [precondition] | [action] | [expected result] | unproven | Draft |

**Edge Cases:**
- [ ] [Edge case 1 - what happens when...]
- [ ] [Edge case 2 - what happens when...]

**Negative Tests:**
- [ ] [Invalid input scenario 1]
- [ ] [Invalid input scenario 2]

---

#### FR-002: [Requirement Title]

**Priority:** P0 | P1 | P2
**PRD Reference:** Section X.Y

**Acceptance Criteria:**

| AC ID | Given | When | Then | Proven by | Status |
|-------|-------|------|------|-----------|--------|
| FR-002-AC1 | [precondition] | [action] | [expected result] | unproven | Draft |

---

### [Domain 2: e.g., Order Processing]

#### FR-010: [Requirement Title]

**Priority:** P0 | P1 | P2
**PRD Reference:** Section X.Y

**Acceptance Criteria:**

| AC ID | Given | When | Then | Proven by | Status |
|-------|-------|------|------|-----------|--------|
| FR-010-AC1 | [precondition] | [action] | [expected result] | unproven | Draft |

---

## NFR Acceptance Criteria

### Performance (NFR-001 - NFR-0XX)

| NFR ID | Metric | Target | Test Method | Proven by | Status |
|--------|--------|--------|-------------|-----------|--------|
| NFR-001 | Response time | < 200ms p95 | Load test with k6 | `k6 run perf/read-path.js` | Draft |
| NFR-002 | Throughput | > 1000 RPS | Load test with k6 | unproven | Draft |

### Security (NFR-0XX - NFR-0XX)

| NFR ID | Requirement | Test Method | Proven by | Status |
|--------|-------------|-------------|-----------|--------|
| NFR-010 | JWT authentication | Auth test suite | TS-101 | Draft |
| NFR-011 | Data encryption | Security audit | unproven | Draft |

### Scalability (NFR-0XX - NFR-0XX)

| NFR ID | Requirement | Test Method | Proven by | Status |
|--------|-------------|-------------|-----------|--------|
| NFR-020 | Horizontal scaling | K8s scaling test | unproven | Draft |

---

## Coverage Matrix

| FR ID | AC Count | AC Defined | AC Approved | Unproven | Epic | Story |
|-------|----------|------------|-------------|----------|------|-------|
| FR-001 | 3 | ✅ | ⏳ | 1 | E01 | S01-01 |
| FR-002 | 2 | ✅ | ⏳ | 2 | E01 | S01-02 |
| FR-010 | 4 | ⏳ | ❌ | 4 | E02 | - |

**Legend:**
- ✅ Complete
- ⏳ In Progress
- ❌ Not Started

---

## Sign-off

| Role | Name | Date | Signature |
|------|------|------|-----------|
| Product Manager | | | |
| Tech Lead | | | |
| QA Lead | | | |

---

## Revision History

| Version | Date | Author | Changes |
|---------|------|--------|---------|
| 0.1 | YYYY-MM-DD | [Name] | Initial draft |
