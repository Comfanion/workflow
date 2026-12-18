# Quality review brief

Run only after the spec review returned APPROVE. Dispatch `reviewer` (read-only) on a model different from the implementer's (same pairing as the spec review).

```
MODE: quality — how well it is built. The spec already passed.
UNIT: <id + one-line goal>
CHANGE: <`git diff <base>` or file list>
STANDARDS: <project standards that apply, or none>
SIZE: <what the brief allowed beyond the minimum>
```

Apply your preloaded lenses in order: security, correctness, tests, complexity, performance. Verify by running the project's tests and linters; read-only commands only.

Complexity lens — each item is a CHANGES_REQUESTED finding, never a note:
- hand-written code that the standard library, the platform (a database constraint, a framework feature, a native browser element) or an already-installed dependency already provides;
- code that can be deleted without failing an AC: dead code, unused parameters or options, speculative extension points, branches for cases that cannot happen;
- a new dependency, abstraction (an interface with one implementation, a factory for one product, a wrapper with one caller), config option or file that SIZE did not allow;
- more code than the ACs need — state `net: -N lines possible`.

Tests: an AC or a non-trivial path (branch, loop, parser, money or security path) without a test → CHANGES_REQUESTED. Never ask for tests of trivial code.

Report findings one per line: `path:line — issue — fix — Critical | Important | Minor`.
VERDICT:
- BLOCKED — any Critical finding: a security hole, data loss or corruption, a wrong result on a main path.
- CHANGES_REQUESTED — any Important finding, including every complexity-lens and missing-test finding.
- APPROVE — only Minor findings or none. Minor findings are listed, not required.
Return the contract: STATUS, VERDICT, EVIDENCE (commands you ran with exit codes), CHANGED: none.

On CHANGES_REQUESTED or BLOCKED: fixes go back to the implementer (SendMessage, or a fresh implementer briefed with the findings), then a fresh quality review. After three failed rounds (the plugin-wide stop rule in `systematic-debugging`), stop and tell the user. Mark the unit complete only on APPROVE.
