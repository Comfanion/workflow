# Part Architecture Validation Checklist

Use this checklist to validate ONE part's architecture document
(`{DOCS_ROOT}/<parts term>/<name>/architecture.md`) before proceeding to
epic/story creation. "Part" below means whatever the system architecture
declared its parts to be — domain, module, service, context. "Piece" means the
internal divisions inside this part.

For the system landscape itself (`{DOCS_ROOT}/architecture.md`), use
`skills/system-architecture/references/checklist.md` instead.

## Structure Completeness

### Required Sections
- [ ] Executive Summary / Overview
- [ ] Context (C4 Level 1) — sibling parts and external systems this part touches
- [ ] Container Diagram (C4 Level 2)
- [ ] Component Diagrams (C4 Level 3) for key pieces
- [ ] Data Model / Schema Design
- [ ] API Contracts — the exported interface, whichever form it takes
- [ ] Event Schemas (if event-driven)
- [ ] Integration Architecture
- [ ] Security Architecture
- [ ] Deployment Architecture — for a part deployed with the rest of the system, one line saying so is a complete answer
- [ ] ADRs for key decisions

### Metadata
- [ ] Version number present
- [ ] Status clearly indicated
- [ ] Link to `{DOCS_ROOT}/prd.md` present
- [ ] Link to `{DOCS_ROOT}/architecture.md` (the system architecture) present — and the part appears in its inventory

## PRD Alignment

### Functional Requirements Coverage
- [ ] All P0 FRs this part owns have architectural support
- [ ] All P1 FRs considered in design
- [ ] FR → internal piece mapping documented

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
- [ ] Scaling approach defined — horizontal for a separately deployed part; for a part inside a shared deployable, whether it scales with the whole and what would force it out into its own unit
- [ ] Stateless design where appropriate
- [ ] Database scaling strategy

#### Reliability
- [ ] Availability targets achievable
- [ ] Failover/redundancy planned
- [ ] Disaster recovery approach

## Design Quality

### Architecture Patterns
- [ ] Chosen internal pattern documented (Layered, Hexagonal, Clean, Vertical Slices, etc.) — the monolith-vs-services topology is not decided here, it is decided in `{DOCS_ROOT}/architecture.md`
- [ ] Pattern choice justified with ADR
- [ ] Consistent pattern application

### Internal Piece Design
- [ ] Clear boundaries between the pieces
- [ ] Single responsibility per piece
- [ ] Dependencies are explicit
- [ ] No circular dependencies (hard FAIL — the pieces cannot be built or tested independently)
- [ ] Each piece owns its tables; no piece writes another's, even in a shared database

### Interface Design
- [ ] The exported interface is named and stable — REST/gRPC where a network API is exposed; the public package/interface where this part is reached in-process
- [ ] Network-API checks (skip where nothing is exposed over a network): REST/gRPC conventions followed, pagination/filtering for list endpoints
- [ ] Versioning strategy defined — wire versioning for a network API, or the compatibility rule for changing an in-process interface
- [ ] Error handling standardized

### Data Design
- [ ] Data model normalized appropriately
- [ ] Relationships clearly defined
- [ ] Indexes planned for common queries
- [ ] Data migration strategy (if applicable)

## Integration Check

### Outside this part
- [ ] All integrations from PRD addressed
- [ ] Every edge to a sibling part matches the contract fixed in `{DOCS_ROOT}/architecture.md` — this document references it, does not redefine it
- [ ] Integration patterns defined (sync/async)
- [ ] Error handling for calls that leave this part
- [ ] Retry/circuit breaker strategies — required for every call that crosses a network; not applicable to in-process calls, where the error contract stands in their place

### Inside this part
- [ ] Communication between pieces defined, and its mechanism named (direct call, in-process event, network call)
- [ ] Event contracts documented (if event-driven)
- [ ] Consistency strategy (eventual vs strong) — "one database transaction" is a complete answer for pieces in one deployable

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
- [ ] Boundaries between pieces clear enough for parallel development
- [ ] Interfaces defined enough to code against
- [ ] Dependencies documented for implementation order

### Testing Strategy
- [ ] Unit test approach fits architecture
- [ ] Integration test points identified
- [ ] E2E test scenarios align with user journeys

## Validation Summary

| Category | Score | Status | Notes |
|----------|-------|--------|-------|
| Structure Completeness | /10 | | |
| PRD Alignment | /10 | | |
| Design Quality | /10 | | |
| Integration | /10 | | |
| ADR Quality | /10 | | |
| Implementation Readiness | /10 | | |

**Overall Score:** /60
**Status:** APPROVED / NEEDS REVISION / BLOCKED

### Severity Levels
- **60-54:** Excellent - Ready for implementation planning
- **53-42:** Good - Minor improvements recommended
- **41-30:** Acceptable - Some revisions needed
- **<30:** Needs Work - Significant revision required

**Action Items:**
1. [High priority item]
2. [Medium priority item]
3. [Low priority item]

**Validated By:** {{user_name}}
**Date:** {{date}}
