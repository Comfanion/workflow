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

VERDICT: APPROVE only with zero findings. Critical findings, including destructive or unauthorized shared changes, take precedence → BLOCKED. Other findings → CHANGES_REQUESTED.
Return the contract: STATUS, VERDICT, EVIDENCE (what you checked and ran), CHANGED: none.

Return findings to the dispatcher. Stay read-only and never launch agents. The dispatcher applies the correction budget and stop rules in `orchestration`.
