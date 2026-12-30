# Implementer brief

Use for every implementation dispatch. The agent sees nothing but this brief, so fill every field. Scale it to the unit: a trivial unit gets one line per field. Never drop a field; write `none`.

Dispatch: `subagent_type` = `fullstack-developer` by default (`backend-developer` / `frontend-developer` for a single-layer unit), `model` = the MODEL below. Exactly one unit per dispatch. Apply the dispatch limits in `orchestration`. Run units in parallel only when their write-sets are disjoint. Parallel units in the same repository each run in their own worktree (Claude Code: `isolation: "worktree"` on the dispatch).

```
UNIT: <one story/task id + one-sentence goal. If it needs two units, dispatch twice.>
WHY: <what the user asked for and where this unit fits — just enough to orient.>
ACCEPTANCE:
- AC1: <observable outcome>
WRITE-SET: <files/dirs it may change>. Everything else is read-only.
SOURCE OF TRUTH: <files, docs, user decisions that define the target>. Do not invent targets, specs, APIs or values. If the source is missing or contradicts itself, stop and return NEEDS_CONTEXT.
PRIOR ART: before writing any mechanism, search this codebase, the standard library, the platform and installed dependencies; reuse what exists and name it above the return block.
STANDARDS: <project standards that apply, or none>.
SIZE: the smallest change that meets ACCEPTANCE. Allowed beyond that: <new dependency / abstraction / config / file — or none>.
VERIFY: <exact command(s)>, must exit 0. Write a failing test first for non-trivial logic (a branch, loop, parser, money or security path); a change with no logic branch needs no new test.
DONE WHEN: every AC is shown by evidence (command + exit code, or file:line) and VERIFY passes.
OUT OF SCOPE: <what not to touch>. No nested agents. Commit, push, PR, merge, deploy or shared changes require prior user approval: <approved actions and targets, or none>. Report adjacent issues under CONCERNS; do not fix them.
MODEL: <haiku | sonnet | opus> — <reason in a few words>
RETURN: the return contract in your agent definition.
```

## Choosing MODEL
- haiku — fully specified, mechanical: listed edits, renames, run-and-report.
- sonnet — one story that needs judgement. The default.
- opus — cross-module design, hard debugging, security-sensitive change.
The reviewer of this unit must run on a different model (see the reviewer briefs).

## Before you relay anything — acceptance step
1. Footer present and well-formed? If not, continue the same agent (SendMessage to its id) and ask for it. Never accept prose as a result.
2. NEEDS_CONTEXT: answer what the code, docs or conversation already answer and continue the same agent. Take to the user only questions of intent, merged, each with your recommendation.
3. DONE: check every AC against EVIDENCE and CHANGED, and check the result against every requirement the user stated, not only this unit's. Inspect the actual diff and results. Repeat worker checks for gaps, contradictions or high-risk changes. Always run fresh integration and completion checks required by the project and `verification-before-completion`.
4. Run the spec review, then the quality review.
5. Only then report to the user: what is done and its evidence, what is not, what is unverified.
