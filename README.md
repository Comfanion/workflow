# Comfanion — Agentic Development Toolkit

![CI](https://github.com/Comfanion/workflow/actions/workflows/enforce.yml/badge.svg)
![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)
![Version](https://img.shields.io/badge/version-6.0.0-blue)

A multi-harness **skills library** for running software projects with AI — reusable procedures that take a project from a rough idea through requirements, architecture, standards, decomposition, implementation, and review. The skills are the substance; agent roles are an optional layer on top that dispatches them.

It is deliberately lean: no MCP servers, just skills (and roles) in clean Markdown. The same content runs anywhere an agent can read skills — Claude Code, opencode, Codex, Hermes. The one harness-specific piece is optional, the hooks (`hooks/`), wired for Claude Code and Codex: a SessionStart hook that injects a short skill router, and two hooks that target Claude Code — a SubagentStop hook that checks the role agents' return contract and a PreToolUse hook for a local skill-usage log; delete `hooks/` to stay fully neutral.

## The skills, by area

Skills are a single shared library under `skills/`. Each surfaces by task match — its own `description` decides when it applies — so nothing is bound to a role or a phase. They group into areas (the full catalog is `ARCHITECTURE.md`):

| Area | What it covers | Headline skills |
|------|----------------|-----------------|
| **Intake & product** | Turn an idea into validated requirements and a product contract | `task-brief`, `requirements-gathering`, `prd-writing`, `acceptance-criteria`, `security-requirements`, `brainstorm`, `research-methodology`, `research-planning` |
| **Architecture** | The altitude ladder **system → service → unit**, never mixed | `system-architecture`, `service-architecture`, `unit-writing`, `adr-writing`, `api-design`, `database-design`, `diagram-creation`, `threat-modeling` |
| **Maintenance & adoption** | The hot paths of a live system: bugs, small changes, refactors, brownfield onboarding | `incident-triage`, `doc-impact`, `amending-artifacts`, `refactoring`, `codebase-archaeology`, `standards-extraction` |
| **Standards** | The project's agreed rules — one canonical, **section-addressable** source per topic | `standards` (umbrella) → `authoring-standards` + `standards-coding/-testing/-security/-performance/-api/-database/-git/-temporary-decisions/-events/-observability`; `using-standards` (consumer) |
| **Design (UX)** | User flows, states, and the visual system | `ux-design`, `design-system` |
| **Implementation** | The study-first, test-driven build loop | `dev` (TDD; single-story + epic/sprint batch modes), `test-design`, `test-scenarios`, `test-execution`, `systematic-debugging` |
| **Review & verification** | The last gate before merge | `code-review` → `review-security/-correctness/-tests/-performance/-complexity`, `receiving-code-review`, `verification-before-completion` |
| **Delivery & ops** | Where it runs and how it ships | `platform-infrastructure` (shared substrate), `service-deployment` (one service), `release-engineering` (release runbook + deploy gate) |
| **Orchestration** | Run the work across roles | `orchestration` → `orchestration-subagent` / `orchestration-team`; `planning-squad`, `implementation-squad` |
| **Cross-cutting** | Entry point and utilities | `using-comfanion` (the router), `changelog`, `doc-todo`, `archiving` |

Three rules cut through everything: the **architecture altitude ladder** (`system → service → unit` — keep landscape decisions out of a service's internals and vice-versa), the **rigid craft skills** that each carry an Iron Law — `verification-before-completion` (no "done" without fresh evidence), `systematic-debugging` (root cause before any fix), `receiving-code-review` (act on feedback with rigor, not reflexive agreement), `doc-impact` (no fix is complete without a declared verdict), `refactoring` (green before and after every batch) — and the **doc-impact close-out**: every maintenance flow ends by declaring which docs the change invalidated.

### Section-addressable standards

Each standards document opens with a **Reading guide** that maps a consumer to the sections it needs — so an architect at design time, a developer at build time, and a reviewer load only the relevant part, not the whole file. `using-standards` reads the guide and loads selectively. Authoring discipline (single source, rules-only, cite the governing ADR, review before propagation) lives in `authoring-standards`.

## The flows

The skills compose into five flows (full map in `FLOW.yaml`; selection rules in `using-comfanion` §Choose the flow):

```
greenfield:    research → requirements → prd → architecture → delivery-design → design → decomposition → implementation → testing → review → deploy
bugfix:        intake → triage → diagnose → fix → verify → review → doc-impact → ship
small-change:  intake → impact → amend → implement → verify → review → doc-impact → ship   (escalates to greenfield when the impact rule fires)
onboarding:    adopt → archaeology → document → extract-standards → review → seed          (brownfield; everything provenance: inferred until reviewed)
refactor:      scope → characterize → execute → verify → review → doc-impact → ship
```

Each phase names the role that owns it and the skills it draws on. Phases are guidance, not a rail — skills surface by task match, so any of them can be used on its own. Hard gates (`integration`, `deploy`, `provenance`) are defined once and shared by every flow.

## Agent roles (optional execution layer)

`agents/` holds 13 role viewpoints — secretary, orchestrator, analyst, architect, pm, designer, fullstack/backend/frontend-developer, tester, reviewer, researcher, devops. A role is a **perspective with a mission and scope**; it never references another role, and it draws from the skills the task needs (its frontmatter preloads the few it always uses). The conducting agent (`secretary` for planning, `orchestrator` for execution) dispatches work and enforces review gates via the `orchestration*` skills.

Roles are **optional** — the skills work without them. Where a harness supports subagents (Claude Code, opencode), each role except the `secretary` and `orchestrator` conductors loads as a dispatchable subagent; on Claude Code each role file sets its own `model` (`opus` for `architect` and `reviewer`, `sonnet` for the rest), tool restrictions and, for most roles, preloaded skills, and ends its reply with one return contract. Drop `agents/` entirely if you only want the skills.

## Layout

```
skills/<name>/
  SKILL.md          # frontmatter (name + description) + the procedure
  references/       # heavy templates / checklists, loaded only when needed
agents/<role>.md    # role viewpoints (optional)
ARCHITECTURE.md     # the two-layer model + full skill/role catalog
FLOW.yaml           # the recommended pipeline: phase → role(s) → skill(s) → artifact(s)
docs/capability-map.md  # capability → concrete tool per harness
hooks/              # OPTIONAL — SessionStart router, SubagentStop return-contract check, PreToolUse skill-usage log
scripts/            # skill-budget check, return-contract tests, plugin-structure check
plugins/comfanion/  # subdirectory plugin (manifest + symlinks to root skills/agents) for marketplace install
.claude-plugin/     # Claude Code marketplace + plugin manifests
.opencode/          # opencode symlinks → root skills/agents
templates/hermes/   # setup-team.sh — create Hermes profiles from agents/
```

Conventions every skill follows:

- Frontmatter is just `name` + a `description` that says what it does and when to trigger.
- The body is imperative and explains *why*, not just *what*; heavy material lives in `references/` and loads on demand.
- Document output goes under `{DOCS_ROOT}` (default `docs/`); no absolute or harness-specific paths.
- No persona names, no harness-specific tool mandates — capabilities are described, not hard-wired.

## Install

One `skills/` source serves every harness; each gets a thin manifest pointing at it.

- **Claude Code** —
  ```
  claude plugin marketplace add Comfanion/workflow
  claude plugin install comfanion@comfanion
  ```
  (`marketplace add` takes a GitHub `owner/repo`, a git URL, or a local path; the same two steps are available interactively via `/plugin` in-session.) Skills load from `skills/` and roles become subagents from `agents/` automatically.
- **Codex** —
  ```
  codex plugin marketplace add https://github.com/Comfanion/workflow
  codex plugin add comfanion@comfanion
  ```
  (A local path also works.) The plugin lives at `plugins/comfanion/` — a subdirectory plugin, which Codex requires — pointing back at the root single-source skills/agents via relative symlinks (which survive `git clone`).
- **opencode** — opencode discovers skills and agents from an `.opencode/` directory, not from a plugin command (`opencode plugin` is for npm modules only). The repo ships its own `.opencode/{skills,agents}` symlinks, so the simplest path is to run opencode inside the clone:
  ```
  opencode            # inside the cloned repo — discovers all 13 roles + skills
  ```
  To use it from your own project, mirror that layout under your project's `.opencode/`:
  ```
  ln -s /path/to/workflow/skills  your-project/.opencode/skills
  ln -s /path/to/workflow/agents  your-project/.opencode/agents
  ```
  Confirm with `opencode agent list` — the 13 roles appear.
- **Hermes** — add the repo as a skill tap, then install per role profile:
  ```
  hermes skills tap add <git-url-of-this-repo>
  hermes -p <role> skills install <tap>/<skill>
  ```
  Create the role profiles first with `templates/hermes/setup-team.sh`.
- **Gemini CLI** — install the repo as an extension (manifest is `gemini-extension.json` at the root; `GEMINI.md` provides the entry-point context, equivalent to the SessionStart hook on Claude Code / Codex):
  ```
  gemini extensions install /path/to/comfanion
  ```
  Or from GitHub:
  ```
  gemini extensions install https://github.com/Comfanion/workflow
  ```

Skills describe **capabilities** ("search the codebase", "spawn a subagent") rather than naming a harness's tools — `docs/capability-map.md` maps each capability to the concrete tool per harness.

## Status

63 skills, 13 agent roles. Multi-harness and consistent. Verified loading on Claude Code and opencode; Codex installs as a subdirectory plugin (`installed, enabled`). Hermes packaging present (tap + profile setup).

## License

Licensed under the **MIT License** — see [LICENSE](./LICENSE). Contributions are accepted under the same license; see [CONTRIBUTING.md](./CONTRIBUTING.md).
