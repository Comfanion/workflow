# Requirements Validation Checklist

Use this checklist to validate requirements before proceeding to PRD creation.

## Completeness Check

### Functional Requirements
- [ ] All major user workflows covered
- [ ] Each FR has unique identifier (FR-XXX)
- [ ] Each FR has priority assigned (P0/P1/P2)
- [ ] Each FR has scope assigned (MVP/Growth/Vision)
- [ ] No duplicate requirements

### Non-Functional Requirements
- [ ] Performance requirements defined with measurable targets
- [ ] Security requirements identified
- [ ] Scalability targets specified
- [ ] Reliability/availability targets set
- [ ] Compliance requirements listed (if applicable)

### Coverage
- [ ] All stakeholder needs addressed
- [ ] All user personas have requirements
- [ ] Edge cases and error scenarios considered
- [ ] Integration points identified

## SMART Criteria (Each FR must pass)

### Specific
- [ ] Requirement is clear and unambiguous
- [ ] No vague terms like "fast", "user-friendly", "easy"
- [ ] Scope is well-defined

### Measurable
- [ ] Has quantifiable acceptance criteria
- [ ] Can be tested/verified
- [ ] Success conditions are clear

### Attainable
- [ ] Technically feasible
- [ ] Within project constraints (time, budget, resources)
- [ ] Dependencies are available or planned

### Relevant
- [ ] Aligns with business objectives
- [ ] Addresses user needs
- [ ] Supports project goals

### Traceable
- [ ] Source is identified (stakeholder, research, etc.)
- [ ] Can be traced to user journey or business objective
- [ ] Will map to implementation artifacts

## Quality Check

### Consistency
- [ ] No conflicting requirements
- [ ] Terminology is consistent
- [ ] Priority levels are logical

### Structure
- [ ] Requirements are properly categorized
- [ ] Naming convention followed
- [ ] Document structure is complete

### Dependencies
- [ ] Dependencies between requirements identified
- [ ] No circular dependencies
- [ ] External dependencies documented

## Validation Summary

| Category | Pass | Fail | Notes |
|----------|------|------|-------|
| Completeness | | | |
| SMART Criteria | | | |
| Quality | | | |

**Overall Verdict:** APPROVE / CHANGES_REQUESTED / BLOCKED
- APPROVE: no finding above Minor. CHANGES_REQUESTED: an Important finding (an untestable or ambiguous requirement), no Critical one. BLOCKED: a Critical finding (contradicts a user decision or the source of truth, scope outside what was approved).

**Action Items:**
1. [Item if any]
2. [Item if any]

**Validated By:** <reviewer>
**Date:** {{date}}
