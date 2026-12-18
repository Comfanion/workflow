# PRD Validation Checklist

Use this checklist to validate PRD before proceeding to architecture design.

## Structure Completeness

### Required Sections
- [ ] Executive Summary present
- [ ] Project Classification defined
- [ ] Success Criteria with measurable targets
- [ ] User Personas defined
- [ ] User Journeys documented
- [ ] Product Scope (MVP/Growth/Vision)
- [ ] Functional Requirements (all FRs)
- [ ] Non-Functional Requirements (all NFRs)
- [ ] Dependencies & Integrations
- [ ] Risks & Mitigations
- [ ] Constraints documented
- [ ] Glossary included
- [ ] Traceability Matrix present

### Metadata
- [ ] Version number present
- [ ] Status clearly indicated
- [ ] Author identified
- [ ] Date recorded

## Functional Requirements Quality

### SMART Validation (pass/fail each FR per criterion)

| FR # | Specific | Measurable | Attainable | Relevant | Traceable | Flag |
|------|----------|------------|------------|----------|-----------|------|
| FR-001 | | | | | | |
| FR-002 | | | | | | |
| ... | | | | | | |

**Legend:** each cell is pass or fail.
**Flag:** the reason, for any criterion that fails

### Acceptance Criteria
- [ ] Every FR has acceptance criteria
- [ ] AC uses Given/When/Then format
- [ ] AC is testable
- [ ] Edge cases covered

### Coverage
- [ ] All user journeys have supporting FRs
- [ ] All personas have relevant FRs
- [ ] MVP scope is clearly marked

## Non-Functional Requirements Quality

### Performance
- [ ] Response time targets specified
- [ ] Throughput targets specified
- [ ] Measurement method defined

### Security
- [ ] Authentication requirements defined
- [ ] Authorization requirements defined
- [ ] Data protection requirements defined
- [ ] Compliance requirements listed

### Scalability
- [ ] Scale targets specified
- [ ] Growth projections documented

### Reliability
- [ ] Availability target (SLA) defined
- [ ] Recovery objectives (RTO/RPO) specified

## Traceability Check

### Source Tracing
- [ ] Each FR traces to source document
- [ ] Each FR traces to user journey
- [ ] Each FR maps to persona

### Forward Tracing
- [ ] Epic assignments planned
- [ ] Story breakdown feasible

## Consistency Check

### Terminology
- [ ] Terms used consistently
- [ ] All terms in glossary defined
- [ ] No conflicting definitions

### Priority Alignment
- [ ] P0 requirements are truly critical
- [ ] MVP scope is minimal but viable
- [ ] Dependencies respect priority order

### No Implementation Leakage
- [ ] No specific technology mandates (unless constraint)
- [ ] Focus is on WHAT, not HOW
- [ ] No premature architecture decisions

## Risk Assessment

### Risks Identified
- [ ] Technical risks documented
- [ ] Business risks documented
- [ ] Timeline risks documented
- [ ] Each risk has mitigation strategy

### Dependencies
- [ ] External dependencies listed
- [ ] Internal dependencies identified
- [ ] Fallback plans for critical dependencies

## Validation Summary

| Category | Status | Failed items |
|----------|--------|--------------|
| Structure Completeness | pass / fail | |
| FR Quality (SMART) | pass / fail | |
| NFR Quality | pass / fail | |
| Traceability | pass / fail | |
| Consistency | pass / fail | |
| Risk Coverage | pass / fail | |

A category passes, or lists the items it failed. The status follows from the failed items:

**Verdict:** APPROVE / CHANGES_REQUESTED / BLOCKED
- **APPROVE:** no finding above Minor; Minor findings are listed, not required
- **CHANGES_REQUESTED:** at least one Important finding (an untestable or ambiguous requirement, a size or scope beyond what the goal needs) and no Critical one; each is listed with the fix
- **BLOCKED:** at least one Critical finding (contradicts a user decision or the source of truth, scope outside what was approved, or the PRD needs re-planning rather than fixing)

If a prerequisite, such as the requirements document, is missing, the validation cannot run — stop and report what is missing.

**Action Items:**
1. [Critical item]
2. [Important item]
3. [Minor item]

**Validated By:** <reviewer>
**Date:** {{date}}
