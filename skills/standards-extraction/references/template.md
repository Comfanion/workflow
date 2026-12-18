# Standards Candidates — template

Path: `{DOCS_ROOT}/standards/candidates.md`. Not a standards document — a proposal ledger awaiting ratification.

```markdown
---
type: standards-candidates
title: {{repo}} — de-facto convention candidates
description: Inferred conventions awaiting human ratification; NOT consumable as standards
domain: {{project/domain}}
status: draft
provenance: inferred
timestamp: {{ISO 8601}}
related:
  - /docs/architecture/survey.md
---

# Convention Candidates — {{repo}}

> Ratification: human review → the rule is authored per the `standards-<topic>` guide via
> `authoring-standards` → entry removed with a pointer. `using-standards`
> must not consume this file as rules.

## Sampling note

{{What was sampled: which dirs/files, why (recent + high-traffic), date.}}

## Candidates

### C-01 — {{one-line rule, do/don't phrasing}}

- **Evidence:** {{n}} occurrences · {{file:line}}, {{file:line}}
- **Exceptions:** {{cited, or "none found"}}
- **Confidence:** {{candidate | contested — variant split}}
- **Target artifact:** standards/{{topic}}.md

### C-02 — …

## Contested — needs a human decision

{{Contested entries (two variants in real use): both variants, split, drift direction if the
newest files lean one way.}}

## Dropped as accidents

{{One line each — a minority variant or isolated occurrences. Kept for the reviewer's context.}}
```
