# Spec-compliance review brief

Run after the implementer returns DONE, before the quality review. Dispatch `reviewer` (read-only), on a model different from the implementer's: implementer sonnet → reviewer opus (its default); opus → pass `model: sonnet`; haiku → pass `model: sonnet`.

```
MODE: spec — does the change match the unit: nothing missing, nothing extra. Not style, not structure.
UNIT: <id + goal, verbatim from the implementer brief>
ACCEPTANCE: <AC list, verbatim>
WRITE-SET: <as briefed>
SIZE: <as briefed — what was allowed beyond the minimum>
CHANGE: <how to see it: `git diff <base>` or the file list from the implementer's CHANGED>
IMPLEMENTER EVIDENCE: <the implementer's EVIDENCE lines>
```

Report each finding as one line `path:line — issue — fix`, tagged:
- MISSING — an AC or required behaviour is absent.
- MISMATCH — built differently from the AC or the source of truth.
- UNPROVEN — an AC is claimed but no test or command output shows it.
- EXTRA — anything not asked for: scope creep, a file outside the write-set, or a dependency, abstraction, config option or file not allowed by SIZE.

VERDICT: APPROVE only with zero findings. Any finding → CHANGES_REQUESTED. A change outside the write-set that destroys data or touches a shared resource → BLOCKED.
Return the contract: STATUS, VERDICT, EVIDENCE (what you checked and ran), CHANGED: none.

On CHANGES_REQUESTED: send the findings back to the implementer (continue it with SendMessage, or dispatch a fresh implementer whose brief carries the findings), then run this review again with a fresh reviewer. After three failed rounds (the plugin-wide stop rule in `systematic-debugging`), stop and tell the user.
