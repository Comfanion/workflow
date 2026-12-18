# Code Review Checklist

Use this checklist when reviewing implemented code before marking story as "done".

## Acceptance Criteria Verification

### Each AC from Story
- [ ] AC1: Implementation satisfies criterion
- [ ] AC2: Implementation satisfies criterion
- [ ] AC3: Implementation satisfies criterion
- [ ] [Add more as needed]

### Edge Cases
- [ ] Error scenarios handled
- [ ] Boundary conditions tested
- [ ] Invalid input rejected appropriately

## Code Quality

### Architecture Compliance
- [ ] Follows project's chosen architecture pattern (the project conventions guide)
- [ ] Business logic isolated from infrastructure
- [ ] Clear separation of concerns
- [ ] Explicit mapping (no reflection libraries)
- [ ] Dependencies flow correctly per chosen pattern

### Code Structure
- [ ] Single responsibility principle followed
- [ ] Each function does one thing
- [ ] No code duplication
- [ ] Clear naming conventions
- [ ] Appropriate abstractions used

### Error Handling
- [ ] Errors are wrapped with context
- [ ] Domain errors vs infrastructure errors distinguished
- [ ] Error messages are descriptive
- [ ] No swallowed/ignored errors
- [ ] Errors propagated appropriately

### Comments & Documentation
- [ ] Complex logic is documented
- [ ] Public APIs have doc comments
- [ ] No commented-out code
- [ ] Self-documenting code where possible

## Testing

### Test Coverage
- [ ] Unit tests for all new functions
- [ ] Integration tests for component interactions
- [ ] Edge cases tested
- [ ] Error scenarios tested
- [ ] Every acceptance criterion and every non-trivial branch of domain logic has a test; the project's coverage gate, if it sets one, is met

### Test Quality
- [ ] Tests are independent
- [ ] Clear test names (TestX_Y_Z pattern)
- [ ] Arrange-Act-Assert structure
- [ ] No test interdependencies
- [ ] Mocks used appropriately

### Test Execution
- [ ] All tests pass locally
- [ ] No flaky tests introduced
- [ ] Reasonable execution time

## Security

### Input Validation
- [ ] All user input validated
- [ ] SQL injection prevented
- [ ] XSS prevented (if applicable)

### Authentication/Authorization
- [ ] Auth checks present where needed
- [ ] No unauthorized access possible
- [ ] Sensitive operations protected

### Data Protection
- [ ] No hardcoded secrets
- [ ] Sensitive data not logged
- [ ] PII handled correctly

## Performance

### Efficiency
- [ ] No N+1 query issues
- [ ] Appropriate caching used
- [ ] No obvious bottlenecks
- [ ] Database queries optimized

### Resource Usage
- [ ] No memory leaks
- [ ] Connections properly closed
- [ ] Resources cleaned up

## Project guide compliance

- [ ] Import order correct (stdlib, external, internal)
- [ ] Naming conventions followed
- [ ] Context passed as first parameter
- [ ] Value objects used for domain concepts
- [ ] Error patterns followed

## Story File Updates

- [ ] All tasks marked complete [x]
- [ ] File List updated with all changes
- [ ] Change Log updated
- [ ] Dev Agent Record has notes
- [ ] Status set to "review"

## Review Decision

### Severity Classification

| Issue | Severity | Description |
|-------|----------|-------------|
| | Critical | Security hole, data loss, wrong result on a main path - must not proceed |
| | Important | Untested criterion, missing requirement, overbuilding - fix, then re-review |
| | Minor | Style, minor improvements - listed, not required |

### Issues Found

| # | Severity | File:Line | Issue | Suggestion |
|---|----------|-----------|-------|------------|
| 1 | | | | |
| 2 | | | | |
| 3 | | | | |

## Review Outcome

- [ ] **APPROVE** - No finding above Minor; may proceed
- [ ] **CHANGES_REQUESTED** - At least one Important finding, no Critical (see above)
- [ ] **BLOCKED** - At least one Critical finding; must not proceed

### Summary

**Strengths:**
- [What was done well]

**Areas for Improvement:**
- [What needs work]

**Action Items:**
1. [If changes requested]
2. [If changes requested]

**Reviewed By:** {{user_name}}
**Date:** {{date}}
