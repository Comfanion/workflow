---
name: task-brief
description: "Use FIRST for a new request that is vague, new or several things at once, before editing files — \"improve this\", \"finish it up\", \"make it right\", \"add X\", \"sort this out\". Restates goal and done criteria, lists assumptions, plans with a check per step, asks only blocking questions. Skip for a plain question or an obvious one-line edit."
---

# Task brief

Pin what is asked before touching files. Size the task first; the size decides how much of this you do.

## Size
Story and epic mean what `decomposition` defines; size sets how much process to run, never how many artifacts.
- **Trivial** — a question, or one obvious edit with no logic branch (typo, rename, config value, doc line). Just do it.
- **One story** — one behaviour change that one implementer finishes and one reviewer checks in one pass. A few-line brief, only blocking questions; wait for a yes unless the user ordered this exact change. No epic, no story file.
- **Several stories, one capability** — the brief plus a story list; each story names its requirement; fewest that deliver. Wait for a yes.
- **Several capabilities, a new service or contract, or an unclear goal** — the brief, then hand off: unclear goal → `requirements-gathering`, else `decomposition`.

Read the relevant code first; never brief on guesses.

## The brief
1. **Goal** — one sentence: what the user has afterwards.
2. **Deliverable and done** — the artifact and at most 5 checkable done criteria.
3. **Assumptions** — what you take as given; each one the user can strike out.
4. **Plan** — steps, each with its check (command, test or observable result).
5. **Questions** — classified below. "None" is a valid answer.

## Classify every open question
- **Owner intent** — goal, priority, scope, product choice; anything where a wrong guess forces a redo → ask. All in one message, each with your recommended answer.
- **Engineering default** — naming, a library already in use, test style → decide and state it in one line.
- **Fact** — what the code, config, docs or logs say → look it up. Never ask the user what the repo answers.

## Then
- No file edits until the blocking questions are answered, or there are none and the user ordered the change.
- Pin the deliverable: a later remark needed for the done criteria → do it; anything else → the plan list, after the deliverable.
- Build the smallest change that meets the done criteria. Layers, options, dependencies or stories nobody asked for are defects, not diligence.
- Next: implement → `dev`; a failure → `systematic-debugging`; open options → `brainstorm`; several stories → `orchestration`; before saying done → `verification-before-completion`.

## Shape (small task)
    Goal: …
    Done when: 1) … 2) …
    Assumptions: …
    Plan: 1) … → check: …
    Questions (blocking): 1) … — I suggest: …
    Next: <skill or "edit directly">

Write it in the user's language.
