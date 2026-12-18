# Architecture Validation Checklist

Use this checklist to validate architecture before proceeding to epic/story creation.

## Structure Completeness

### Required Sections
- [ ] Executive Summary / Overview
- [ ] System Context (C4 Level 1)
- [ ] Container Diagram (C4 Level 2)
- [ ] Component Diagrams (C4 Level 3) for key modules
- [ ] Data Model / Schema Design
- [ ] API Contracts
- [ ] Event Schemas (if event-driven)
- [ ] Integration Architecture
- [ ] Security Architecture
- [ ] Deployment Architecture
- [ ] ADRs for key decisions

### Metadata
- [ ] Version number present
- [ ] Status clearly indicated
- [ ] Links to PRD present

## PRD Alignment

### Functional Requirements Coverage
- [ ] All P0 FRs have architectural support
- [ ] All P1 FRs considered in design
- [ ] FR → Module mapping documented

### Non-Functional Requirements

#### Performance
- [ ] Response time targets achievable with design
- [ ] Throughput targets addressed
- [ ] Caching strategy defined
- [ ] Database indexing considered

#### Security
- [ ] Authentication mechanism defined
- [ ] Authorization model documented
- [ ] Data encryption approach specified
- [ ] Secrets management addressed

#### Scalability
- [ ] Horizontal scaling approach defined
- [ ] Stateless design where appropriate
- [ ] Database scaling strategy

#### Reliability
- [ ] Availability targets achievable
- [ ] Failover/redundancy planned
- [ ] Disaster recovery approach

## Design Quality

### Architecture Patterns
- [ ] Chosen pattern documented (Layered, Hexagonal, Clean, Microservices, etc.)
- [ ] Pattern choice justified with ADR
- [ ] Consistent pattern application

### Module Design
- [ ] Clear module boundaries
- [ ] Single responsibility per module
- [ ] Dependencies are explicit
- [ ] No circular dependencies

### Interface Design
- [ ] APIs follow REST/gRPC best practices
- [ ] Versioning strategy defined
- [ ] Error handling standardized
- [ ] Pagination/filtering for lists

### Data Design
- [ ] Data model normalized appropriately
- [ ] Relationships clearly defined
- [ ] Indexes planned for common queries
- [ ] Data migration strategy (if applicable)

## Integration Check

### External Systems
- [ ] All integrations from PRD addressed
- [ ] Integration patterns defined (sync/async)
- [ ] Error handling for external calls
- [ ] Retry/circuit breaker strategies

### Internal Communication
- [ ] Inter-module communication defined
- [ ] Event contracts documented (if event-driven)
- [ ] Consistency strategy (eventual vs strong)

## Standards Alignment

- [ ] Architecture aligns with `{DOCS_ROOT}/standards/coding.md` (layering, naming, error handling)
- [ ] Surface-specific standards align where applicable: `api.md` (if exposed), `database.md` (if owned), `performance.md` (NFRs), `security.md` (auth/secrets)
- [ ] Chosen architecture pattern consistently applied
- [ ] Testing strategy fits architecture

## ADR Quality

### For Each ADR
- [ ] Context clearly stated
- [ ] Decision clearly stated
- [ ] Alternatives considered
- [ ] Consequences documented
- [ ] Status indicated

### Key Decisions Documented
- [ ] Technology choices
- [ ] Pattern choices
- [ ] Integration approaches
- [ ] Security decisions

## Risk Assessment

### Technical Risks
- [ ] Complex integrations identified
- [ ] Performance bottlenecks anticipated
- [ ] Security vulnerabilities considered
- [ ] Scaling challenges noted

### Mitigation Strategies
- [ ] Each risk has mitigation plan
- [ ] Fallback options documented

## Implementation Readiness

### Developer Clarity
- [ ] Module boundaries clear enough for parallel development
- [ ] Interfaces defined enough to code against
- [ ] Dependencies documented for implementation order

### Testing Strategy
- [ ] Unit test approach fits architecture
- [ ] Integration test points identified
- [ ] E2E test scenarios align with user journeys

## Validation Summary

| Area | Status | Failed items |
|------|--------|--------------|
| Structure Completeness | pass / fail | |
| PRD Alignment | pass / fail | |
| Design Quality | pass / fail | |
| Integration | pass / fail | |
| ADR Quality | pass / fail | |
| Implementation Readiness | pass / fail | |

An area passes, or lists the items it failed. The status follows from the failed items:

**Verdict:** APPROVE / CHANGES_REQUESTED / BLOCKED
- **APPROVE:** no finding above Minor; Minor findings are listed, not required
- **CHANGES_REQUESTED:** at least one Important finding (an untestable or ambiguous requirement, a size or scope beyond what the goal needs) and no Critical one; each is listed with the fix
- **BLOCKED:** at least one Critical finding (contradicts a user decision or the source of truth, scope outside what was approved, or the design needs re-planning rather than fixing)

If a prerequisite, such as the PRD or requirements document, is missing, the validation cannot run — stop and report what is missing.

**Action Items:**
1. [High priority item]
2. [Medium priority item]
3. [Low priority item]

**Validated By:** {{user_name}}
**Date:** {{date}}
