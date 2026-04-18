---
name: planning-discipline
description: "Standards for writing implementation plans that can be executed without ambiguity. Covers plan anatomy, feature breakdown methods (by layer, risk, or dependency), task writing standards, and quality rules. Use when: creating an implementation plan, breaking down a feature into phases, reviewing a plan for completeness. Requires research to be complete first (use research-method). Does NOT apply to: code writing (use code-quality)."
user-invocable: true
---

# Planning Discipline

**Tier:** FLEXIBLE
**Category:** Process

Standards for writing implementation plans that can be executed without ambiguity. A plan is a contract between the architect and the implementer — if the implementer has to ask questions, the plan is incomplete.

---

## When This Skill Activates

Recognize these patterns:

- "Add a feature that..." (after research is complete)
- "Plan the implementation of..."
- "Break this down into phases"
- "How should we implement..."
- "Create a plan for..."
- Any time research is done and you're about to start coding

If research hasn't been done yet → invoke `research-method` first. Planning without research is guessing.

---

## Plan Anatomy

Every plan has three sections: Header, Phases, and Verification.

### Header

```markdown
# Plan: [Feature Name]

## Goal
[One sentence describing the outcome — not the implementation]

## Architecture Decisions
- [Decision]: [Rationale — why this choice over alternatives]

## Scope
- In scope: [what this plan covers]
- Out of scope: [what is explicitly excluded]
```

### Phases (3-5 per plan)

Each phase delivers **independently testable value** — meaning the code works after each phase, even if the feature isn't complete.

```markdown
## Phase N: [Name]

**Goal**: [What this phase achieves — one sentence]

**Files**:
- `path/to/file` — [action: create/modify, what changes]

**Steps**:
1. [Exact step with file path, function name, or line reference]
2. [Each step specifies: what to do, where, and expected outcome]

**Tests**:
- [Test file]: [what to test, test name pattern]

**Verification**: [How to confirm this phase works — command to run or check to perform]
```

### Task Writing Standard

Every task must pass the **"New developer" test**: can someone unfamiliar with the codebase execute this task without asking questions?

| Good task | Bad task |
|-----------|----------|
| "Add `email` field validation using the existing `validateEmail()` utility from `src/utils/validators.ts` in the `register()` function at `src/auth/auth.service.ts:23`" | "Add email validation" |
| "Create `src/users/users.test.ts` following the pattern in `src/auth/auth.test.ts`. Test the `getProfile()` method: happy path returns 200 with user data, missing user returns 404" | "Write tests for users" |
| "Run `npm test` — all 12 tests should pass with no failures" | "Verify it works" |

---

## Feature Breakdown Methods

When breaking a feature into phases, choose the method that fits the change:

### By Layer (most common)

For features that span the stack (API + service + database):

| Phase | What it covers |
|-------|---------------|
| Phase 1 | Database schema / models / migrations |
| Phase 2 | Service layer / business logic |
| Phase 3 | API layer / controllers / routes |
| Phase 4 | Tests and edge cases |

### By Risk

For features with uncertain outcomes:

| Phase | What it covers |
|-------|---------------|
| Phase 1 | Riskiest part first — spike or prototype |
| Phase 2 | Core functionality built on validated approach |
| Phase 3 | Polish, edge cases, error handling |

### By Dependency

For features with clear dependency chains:

| Phase | What it covers |
|-------|---------------|
| Phase 1 | Foundation — shared types, utilities, config |
| Phase 2 | Core — main feature implementation |
| Phase 3 | Integration — connect to existing systems |
| Phase 4 | Verification — tests, edge cases, documentation |

### Choosing the Right Breakdown

| Signal | Use |
|--------|-----|
| Feature touches DB + API + UI | By Layer |
| Approach is uncertain, might fail | By Risk |
| Multiple modules need coordinated changes | By Dependency |
| Single module change | 2 phases: implement + test |

---

## Quality Rules (Non-Negotiable)

These rules cannot be violated. If any rule is broken, the plan is not ready.

### 1. NO TBDs

If you don't know something, research it before writing the plan. A TBD in a plan is an admission that planning was premature.

**Violation**: "TBD: which database to use"
**Fix**: Research first, then write "Use PostgreSQL — existing infrastructure, team familiarity, supports JSON columns needed for metadata"

### 2. NO Placeholders

Every step must contain actual content, not brackets waiting to be filled.

**Violation**: "Add validation in `[function name]`"
**Fix**: "Add email format validation using regex `/^[^\s@]+@[^\s@]+\.[^\s@]+$/` in `validateUser()` at `src/auth/auth.service.ts:42`"

### 3. NO "Similar to Task N"

Each task must be self-contained. If a task references another task for details, it's not a real task.

**Violation**: "Add tests (similar to Phase 1, Task 3)"
**Fix**: Write the full test specification: "Create `src/users/users.test.ts`, test `createUser()`: valid input returns 201, missing email returns 400, duplicate email returns 409"

### 4. NO Vague Steps

"Add validation" is not a step. A step must specify what, where, and how.

**Test**: If you can't copy-paste the step into a search and find the exact code location, it's too vague.

### 5. EVERY File Specified

Path, action (create or modify), and what changes. No exceptions.

**Format**: `- \`path/to/file\` — [create/modify]: [what changes]`

### 6. Verification Per Phase

Every phase ends with a verification step that can be objectively evaluated (command output, test pass, manual check).

**Violation**: "Make sure it works"
**Fix**: "Run `npm test` — all tests pass. Run `curl -X POST /api/users -d '{"email":"test@test.com"}'` — returns 201 with user object"

---

## Proactive Triggers

Flag these automatically when writing or reviewing a plan:

| Signal | What to Flag |
|--------|-------------|
| Plan has more than 5 phases | "Plan may be too granular — consider merging related phases" |
| Plan has fewer than 3 phases | "Plan may be too coarse — verify each phase is independently testable" |
| Any task that would take > 10 minutes | "Task too large — break into smaller steps" |
| No tests mentioned in a phase | "Phase has no test tasks — Iron Law 5 requires tests" |
| Phase touches 8+ files | "Phase scope is large — consider splitting" |
| Plan modifies files not in research scope | "Scope creep: [file] was not identified in research" |
| Plan has no error handling tasks | "No error handling specified — what happens when [operation] fails?" |
| Plan references a file that doesn't exist | "File [path] doesn't exist — is the path correct, or should it be created?" |

---

## Self-Review Protocol

Before presenting a plan to the user, verify against the Plan Approved quality gate:

- [ ] Can a developer execute this without asking questions?
- [ ] Are all file paths correct and existing (or explicitly marked as "create")?
- [ ] Does each phase have a clear verification step?
- [ ] Are there any TBDs or placeholders? (Fix them before presenting)
- [ ] Does the plan cover edge cases and error handling?
- [ ] Are tests included in every implementation phase?
- [ ] Does every task specify exact file, function, and expected outcome?
- [ ] Is the breakdown method appropriate for the change type?

If any checkbox is unchecked, the plan is not ready for review.

---

## Plan Location

Save approved plans to: `docs/plans/YYYY-MM-DD-<slug>.md`

For the complete plan template with a filled example and a counter-example, see [plan-template.md](plan-template.md).
