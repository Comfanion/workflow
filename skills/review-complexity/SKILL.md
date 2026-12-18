---
name: review-complexity
description: "Overbuilding and complexity lens used by code-review; blocks unrequested layers or deps."
user-invocable: false
---

# Review — Complexity & Maintainability

The maintainability dimension of a code review. One job: will the next person (or agent) understand and safely change this code. This is the lens that catches AI slop — plausible-looking code that is bloated, over-abstracted, or restates itself.

## Scope
Always applies. Judge against the project's existing conventions and altitude, not personal taste.

## Checklist — work each item
For each: checked → finding, or "checked, clean".

- **Complexity:** functions are focused; no deeply nested conditionals; cyclomatic complexity reasonable; long functions split by responsibility.
- **Coupling:** modules depend on contracts, not internals; business logic separated from infrastructure; no hidden global state.
- **Naming:** names say what the thing is/does; no `data2`, `tmp`, `handler3`; consistent with project vocabulary.
- **Abstraction:** no abstraction introduced for a single use; no premature generalization; a few similar lines beat a wrong wrapper.
- **Duplication:** no copy-paste that should be one function — but not deduplicated into a leaky helper either.
- **AI-slop patterns:** no comments restating the code (`// increment i`); no defensive handling for impossible cases; no unused params/flags "for flexibility"; no scaffolding that does nothing.
- **Dead code:** no commented-out blocks; no unreachable branches; no unused exports introduced by this change.
- **Reinvention:** no hand-written replacement of a standard-library, platform, or already-installed dependency feature.
- **Removable:** nothing this change adds could be deleted, merged into existing code, or left out while still meeting the acceptance criteria.
- **Unplanned additions:** no new dependency, and no layer, option, or config, that the approved plan or story does not name.

## Evidence discipline (anti-slop)
- Each finding cites `path/file:line`, why it costs maintainability, and the simpler shape.
- Maintainability findings are Important or Minor — never inflated to Critical (definitions in `code-review`); overbuilding (reinvention, removable code, a dependency or layer the approved plan does not name) is Important; it is Critical only when it contradicts something the approved plan explicitly forbids. Distinguish "this is wrong" from "I would have done it differently".

## Output
```
COMPLEXITY: {PASS | FINDINGS}
- [Important] `path/file:line` — {what makes it hard to maintain} → {simpler shape}
Removable: {what this change could drop, with an estimate of lines — or "none"}
```
Overbuilding leads to CHANGES_REQUESTED in the umbrella verdict; BLOCKED only when it contradicts what the approved plan forbids.
