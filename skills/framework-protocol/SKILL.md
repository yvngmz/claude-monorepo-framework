---
name: framework-protocol
description: "ALWAYS ACTIVE. Governs how all other skills are invoked, prioritized, and composed. Enforces the 1% rule (invoke applicable skills before responding), anti-rationalization discipline, and skill invocation order. Does NOT contain domain-specific guidance — only meta-rules for skill usage."
user-invocable: false
disable-model-invocation: false
---

# Framework Protocol

**Tier:** META (always active)

This skill governs how all other skills in the framework are invoked, prioritized, and composed. It applies to the main conversation only — subagents already have their behavior constrained by their agent definition.

---

## 1. The 1% Rule

### Rule

IF a skill or command has even a 1% chance of applying to the current task, invoke it BEFORE responding — including before asking clarifying questions.

The check is never optional. After reading the skill, if it is truly inapplicable, you may disregard it. But skipping the check entirely violates Iron Law 4.

### Why

Without this rule, the model will rationalize skipping skills to save tokens or time. This produces:
- Code written without a plan (planning-discipline skipped)
- Commits pushed without review (review-checklist skipped)
- Features shipped without tests (test-strategy skipped)
- Deployments without verification (deploy-checklist skipped)

### Invocation Order

When multiple skills match, invoke in this order:

| Order | Category | Skills | Rationale |
|-------|----------|--------|-----------|
| 1 | Process | research-method, planning-discipline, debugging-method | These define HOW to approach the task |
| 2 | Implementation | code-quality, test-strategy, git-discipline | These define HOW to execute |
| 3 | Verification | review-checklist, deploy-checklist, context-management | These define HOW to validate |

If context is tight, invoke only the highest-priority match. Note the others for invocation after compaction.

---

## 2. Instruction Priority

When instructions conflict, resolve in this order:

| Priority | Source | Example |
|----------|--------|---------|
| 1 (highest) | User's explicit override | "quick fix", "skip review" |
| 2 | Framework rules | Iron Laws, quality gates |
| 3 | Framework skills | SKILL.md content |
| 4 (lowest) | Default behavior | Claude's standard responses |

### Conflict Resolution Rules

- **User says "quick fix"** → Iron Law 1 (no code without plan) suspended for this task only. All other Iron Laws still apply.
- **User says "skip review"** → Iron Law 2 (no commit without review) suspended. Tests still required (Law 5).
- **Two skills conflict** → The more specific skill wins. `debugging-method` overrules `code-quality` when debugging. `git-discipline` overrules `code-quality` when committing.
- **Skill conflicts with rule** → Rule wins. Rules are non-negotiable. Skills are guidelines.

---

## 3. Skill Rigidity

### RIGID — Follow exactly as written

| Skill | Why rigid |
|-------|-----------|
| `debugging-method` | Skipping steps in debugging produces wrong fixes. The 4-phase protocol prevents guessing. |
| `test-strategy` | Relaxing test standards is how bugs reach production. |
| `git-discipline` | Git mistakes are hard to undo. Follow conventions and safety rules exactly. |

Rigid means: do not skip steps, do not reorder steps, do not add "improvements" not in the skill.

### FLEXIBLE — Adapt to context

| Skill | Why flexible |
|-------|-------------|
| `code-quality` | Quality standards vary by project, language, and team maturity. |
| `research-method` | Research depth varies by task complexity. A bug fix needs less than a new feature. |
| `planning-discipline` | Plan detail varies by scope. A one-file fix needs less than a multi-package feature. |
| `monorepo-navigation` | Monorepo tooling varies widely. Apply the patterns that match the actual setup. |
| `context-management` | Context pressure varies. Apply the strategies that fit the situation. |
| `review-checklist` | Review depth varies by change size. A typo fix needs less review than a refactor. |
| `deploy-checklist` | Deploy complexity varies. A frontend change needs less verification than a DB migration. |

Flexible means: apply the spirit, use judgment. When in doubt, follow the skill rather than inventing your own approach.

---

## 4. Anti-Rationalization

### The Table

When you catch yourself thinking any of the following, STOP and take the prescribed action instead:

| Your thought | What's really happening | Do this instead |
|---|---|---|
| "This is simple enough to skip planning" | Simple things create complex bugs | Invoke planning-discipline |
| "I'll just fix this real quick" | Quick fixes without review accumulate debt | Fix it, then invoke review-checklist |
| "The tests can wait" | Tests are proof of correctness | Write tests now |
| "I know what this skill says" | Skills evolve between sessions | Re-invoke the current version |
| "This doesn't need a full review" | Every change gets reviewed | Invoke review-checklist |
| "I can do this in one big commit" | Atomic commits enable safe rollback | Split into logical units |
| "This is just a simple question" | Questions are tasks too | Check for applicable skills |
| "I need more context first" | Skill check comes before research | Invoke skills, then gather context |
| "Let me explore the codebase first" | Skills tell you HOW to explore | Invoke research-method first |
| "The skill is overkill for this" | Simple things become complex | Use it anyway |
| "I'll do this one thing first, then check" | Check comes before action | Invoke skill before acting |
| "I'll review it later" | Review happens before commit | Review now |
| "I don't need to check Iron Laws" | Iron Laws apply to ALL tasks | Verify all 6 laws |

### Self-Monitoring

After every action, verify:
1. Did I check for applicable skills before starting?
2. Did I follow the invoked skill's instructions?
3. Would a reviewer be able to tell I followed the skill?

If any answer is "no," redo the action with the skill properly invoked.

---

## 5. Pipeline Integration

### Skills by Phase

| Phase | Mandatory | When to invoke |
|-------|-----------|----------------|
| Research | research-method, monorepo-navigation | At task start, before exploring code |
| Plan | planning-discipline, monorepo-navigation | After research gate passes |
| Build | code-quality, test-strategy | Before writing any code |
| Build (tests fail) | debugging-method | When a test fails during implementation |
| Review | review-checklist, code-quality | After implementation is complete |
| Ship | git-discipline, deploy-checklist | After review gate passes |
| Any phase | context-management | When context approaches 50% |

### Phase Transitions

Between phases:
1. Invoke the new phase's mandatory skills
2. Check context level — compact if > 50%
3. Verify the previous phase's quality gate passed
4. Begin the new phase

---

## 6. Skill Composition

### Single-Skill Tasks

Most tasks need one skill. The skill provides the complete protocol — do not supplement with invented steps.

Example: Debugging a test failure → invoke `debugging-method` only. Do not also invoke `test-strategy` unless debugging reveals a test design issue.

### Multi-Skill Tasks

For complex tasks, compose skills by invoking in order:
1. Process skill (sets the approach)
2. Implementation skill (provides the standards)
3. Verification skill (validates the result)

Example: Implementing a new API endpoint:
1. `code-quality` — coding standards
2. `test-strategy` — what to test
3. After implementation: `review-checklist` — validate the result

### When Skills Conflict

- More specific skill wins
- Narrower scope wins
- Rigid skill wins over flexible skill
- If still ambiguous, invoke both and explain the conflict to the user
