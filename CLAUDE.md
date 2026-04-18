# LakumIA — Personal Claude Code Framework

Stack-agnostic framework for monorepo projects (Frontend + Backend + Database).
Workflow: Research > Plan > Build > Review > Ship.

## Available Commands

| Command | Purpose |
|---------|---------|
| `/lk-plan <desc>` | Research + plan a feature |
| `/lk-build <plan>` | Execute an existing plan |
| `/lk-review` | Review current changes |
| `/lk-ship` | Commit, PR, deploy |
| `/lk-debug <desc>` | Debug failures and bugs using RIGID protocol |

## Available Agents

| Agent | Model | Purpose |
|-------|-------|---------|
| lk-researcher | sonnet | Deep codebase research, feasibility analysis |
| lk-architect | sonnet | Design, architecture, plan creation |
| lk-implementer | inherit | Execute implementation tasks from plans |
| lk-reviewer | opus | Meticulous code review against Iron Laws |
| lk-shipper | haiku | Git operations, PR creation, deploy checks |
| lk-debugger | sonnet | Structured debugging, root cause analysis |

## Iron Laws (Non-Negotiable)

1. **No code without a plan** — unless user says "quick fix"
2. **No commit without review** — even self-review must happen
3. **No scope creep** — don't modify files outside task scope
4. **Mandatory skill invocation** — 1% rule: if a skill might apply, invoke it
5. **Tests before done** — failing or absent tests = not done
6. **Proactive context management** — compact at 50%, always

## Workflow Pipeline

Every feature follows: `/lk-plan` > `/lk-build` > `/lk-review` > `/lk-ship`

Each command uses the Agent tool to delegate to specialized agents.
Skills are auto-triggered based on task context via the 1% rule.

## Debug Any Phase

If a test fails or a bug appears at any point: `/lk-debug <description>`

The debugging command integrates into any workflow phase to diagnose and resolve issues systematically.

## Key Conventions

- Plans saved to project's `docs/plans/YYYY-MM-DD-<slug>.md`
- Each plan phase has a validation gate (user must approve)
- Commits are atomic (one logical change per commit)
- Branch naming: `feat/<slug>`, `fix/<slug>`, `chore/<slug>`
- Use `/compact` proactively at 50% context

## Context Management

- Compact at 50% context usage (auto-configured in settings)
- Break work into sub-50% context chunks
- Use agents for isolated work (they get fresh context)
- After each command completes, suggest compacting

## Monorepo Navigation

- Always identify the target package/service before acting
- Use project CLAUDE.md for package-specific conventions
- Changes spanning packages: note cross-package impacts in plan
