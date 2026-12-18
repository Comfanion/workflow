---
name: standards-extraction
description: "Infer candidate conventions from existing code for review; used by standards."
---

# Standards Extraction

Every `standards-*` skill authors rules *to be followed*. A brownfield repo poses the inverse problem: the code already follows rules nobody wrote down — mixed with accidents that only look like rules. Extracting the difference matters because an accident asserted as a standard is worse than no standard: it ratifies noise, and every future review enforces it.

## Convention vs accident — the frequency threshold

Checkable, not vibes:

| Observation | Class |
|-------------|-------|
| The clear majority, seen across unrelated parts of the codebase | **candidate** convention |
| Two variants both in real use, neither dominant | **contested** — record both variants, flag for a human decision |
| A minority variant or isolated occurrences | accident — drop it |

Recency tiebreak: when the newest files consistently use one variant, note the drift direction — the team may already be migrating, and the candidate should follow where they are going, not where they were.

## What to sample

Per axis, sample recent + high-traffic files — not the whole tree:

- **Naming** — files, types, functions, packages/modules.
- **Error handling** — wrap/annotate style, sentinel vs typed errors, panic policy.
- **Layering/imports** — who may import whom, as observed.
- **Logging** — library, structured or not, what gets logged at boundaries.
- **Test structure** — naming, table-driven or not, fixture style, assertion library.
- **API / DB idioms** — envelope shape, status usage, migration style, query patterns (only where the repo has those surfaces).

## Candidate rule format

Uniform entries, so ratification is a walk down a list:

```markdown
### C-{{NN}} — {{one-line rule, do/don't phrasing}}

- **Evidence:** {{n}} occurrences · {{file:line citations that let a reviewer check the claim}}
- **Exceptions:** {{where the code deviates, cited}}
- **Confidence:** candidate | contested ({{variant split if contested}})
- **Target artifact:** standards/{{coding|testing|api|database|…}}.md
```

## Never asserted

The output ships `status: draft`, `provenance: inferred`. It is **not** a standards document and `using-standards` must not consume it as one. Ratification path: human review → the rule is authored by following `../standards-<topic>/SKILL.md` and `authoring-standards` → the candidate entry is removed with a pointer. (Mirrors the temporary-decisions graduate-to-ADR pattern: proposal ledger in, ratified artifact out.)

## Feeding the authors

Map each candidate's target to the `standards` umbrella's artifact table. For a brownfield project the umbrella's decision step starts here: author each topic from ratified candidates, not from scratch — the repo already voted.

## Roles

The architect lens with the researcher's discipline: cite, count, classify — never decree. The human review is where taste enters; extraction only supplies the evidence.

## Related

- `codebase-archaeology` — the structure sibling; run together during onboarding.
- `standards` — umbrella that routes ratified candidates to topic authors.
- `authoring-standards` — the authoring gate every ratified rule passes through.
- `using-standards` — consumer of the *ratified* artifacts, never of candidates.md.
