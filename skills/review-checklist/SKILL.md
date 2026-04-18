---
name: review-checklist
description: "Code review standards with change-type-aware dimensions, severity framework, and self-review protocol. Use when: reviewing uncommitted changes, conducting a PR review, verifying Iron Law compliance before commit, running /lk-review. Does NOT apply to: writing code (use code-quality), debugging (use debugging-method), deploying (use deploy-checklist)."
user-invocable: true
---

# Review Checklist

**Tier:** FLEXIBLE
**Category:** Verification

Standards for reviewing code changes before they ship. Every change gets reviewed — no exceptions (Iron Law 2). The review catches what implementation misses.

---

## When This Skill Activates

- Reviewing uncommitted changes before a commit
- Conducting a PR review
- Verifying implementation matches a plan
- Running the `/lk-review` command
- Any time code is about to be committed or merged

---

## Step 1: Detect Change Type

Before reviewing, identify what kind of change this is. Each type has different review priorities.

| Change Type | Signals | Priority Dimensions |
|-------------|---------|-------------------|
| **Bug fix** | Small diff, targets specific error, has a reproducing test | Correctness, tests, no regressions |
| **New feature** | New files/functions, new API endpoints, new UI | Architecture, tests, security, plan adherence |
| **Refactor** | Same behavior, different structure, moved files | No behavior change, tests still pass, no scope creep |
| **Chore** | Config, dependencies, tooling, documentation | Correctness of config, no unintended side effects |
| **Hotfix** | Urgent, small, targeted | Correctness, no regressions, minimal scope |

If unsure, check `git diff --stat` — the file pattern reveals the type.

---

## Step 2: Review Dimensions

All 7 dimensions apply to every review, but focus depth based on the change type (from Step 1).

### Dimension 1: Iron Law Compliance

Verify all 6 Iron Laws are respected:

- [ ] Was a plan created before coding? (Law 1)
- [ ] Is review happening before commit? (Law 2)
- [ ] No files modified outside scope? (Law 3)
- [ ] Relevant skills invoked? (Law 4)
- [ ] Tests present and passing? (Law 5)
- [ ] Context managed properly? (Law 6)

**Any Iron Law violation is an automatic NEEDS REVISION.**

### Dimension 2: Correctness

- [ ] Code does what it claims — trace the logic mentally
- [ ] Edge cases handled (empty input, null, boundary values)
- [ ] Error messages are helpful and specific
- [ ] Return values match what callers expect
- [ ] No off-by-one errors, no missing conditions

### Dimension 3: Test Coverage

- [ ] Tests cover the changes (not just the happy path)
- [ ] Tests actually pass — verify, don't assume
- [ ] Bug fixes have a test that reproduces the original bug
- [ ] No test-only production code (mocking internals, test-only methods)
- [ ] New tests follow existing project patterns

### Dimension 4: Security

- [ ] No injection vulnerabilities (SQL, XSS, command, LDAP)
- [ ] Auth checks on new endpoints
- [ ] No sensitive data in logs, error messages, or responses
- [ ] Input validation on public-facing boundaries
- [ ] No hardcoded secrets or credentials

### Dimension 5: Architecture

- [ ] Proper layer boundaries — no business logic in controllers
- [ ] No circular dependencies introduced
- [ ] Changes fit the existing architecture style
- [ ] No unnecessary coupling introduced
- [ ] Shared code goes in shared modules, not duplicated

### Dimension 6: Maintainability

- [ ] Clear, descriptive naming — no abbreviations that need explaining
- [ ] No magic numbers or hardcoded values
- [ ] Proper error handling — no silent catches
- [ ] Comments explain WHY, not what
- [ ] No commented-out code or debug logging

### Dimension 7: Plan Adherence

Only applies if a plan exists:

- [ ] Implementation matches the plan
- [ ] All planned phases completed
- [ ] No unplanned changes introduced
- [ ] No scope creep — every changed file is accounted for

---

## Step 3: Self-Review Protocol

When reviewing your own code (the most common case in this framework), apply extra discipline. Self-review is inherently biased — counter it with structure.

### Self-Review Checklist

1. **Re-read every file you changed** — don't rely on memory. Read the final version.
2. **Check each file against the plan** — did you implement what was planned, or did you drift?
3. **Run the tests yourself** — don't assume they pass. Run them.
4. **Check for scope creep** — did you "improve" something outside the plan? Revert it.
5. **Check for debug artifacts** — console.log, print, TODO, commented-out code.
6. **Verify the happy path AND error paths** — trace through the code for both.
7. **Check imports** — did you add imports you no longer need?

### Self-Review Bias Check

| Bias | Counter |
|------|---------|
| "I know this works" | Run the tests. Don't assume. |
| "This change is obvious" | Would a new team member understand it? |
| "I'll clean this up later" | Clean it up now or note it explicitly as a follow-up. |
| "The edge case won't happen" | If it can happen, handle it. |
| "This is good enough" | Would you approve this in someone else's PR? |

---

## Step 4: Assign Severity

Every issue found during review gets a severity. Use the definitions in [severity-definitions.md](severity-definitions.md) for precise criteria.

Quick reference:

| Severity | Must fix? | When to use |
|----------|-----------|-------------|
| **Blocker** | Yes, before ship | Bug, security vulnerability, Iron Law violation, data loss risk |
| **High** | Should fix | Missing tests, unclear naming, missing error handling, potential performance issue |
| **Medium** | Nice to have | Style inconsistency, minor naming improvement, comment improvement |
| **Low** | Optional | Personal preference, minor optimization, cosmetic cleanup |

---

## Step 5: Render Verdict

### Verdict Criteria

| Verdict | Criteria |
|---------|----------|
| **APPROVED** | No blockers. Zero or few medium/low items. All tests pass. Iron Laws respected. |
| **APPROVED WITH SUGGESTIONS** | No blockers. Some high/medium items that are worth addressing but not dangerous to ship. |
| **NEEDS REVISION** | One or more blockers OR multiple high-severity items OR Iron Law violations. |

### Verdict Rules

- NEVER approve code with Iron Law violations
- NEVER approve code with known bugs
- A single security vulnerability = NEEDS REVISION
- Missing tests for changed code = at minimum APPROVED WITH SUGGESTIONS
- APPROVED does not mean perfect — it means safe to ship

---

## Output Format

```
## Code Review

### Verdict: [APPROVED / APPROVED WITH SUGGESTIONS / NEEDS REVISION]

### Summary
[1-2 sentence overview of what was reviewed and the overall assessment]

### Blockers
- `file:line` — [issue] — [suggested fix]

### High Priority
- `file:line` — [issue] — [suggestion]

### Medium Priority
- `file:line` — [issue] — [suggestion]

### Iron Law Violations (if any)
- [list, or "None"]

### Positive Notes
- [what was done well — always include at least one]
```

---

## Proactive Triggers

Flag these automatically during review:

| Signal | What to Flag |
|--------|-------------|
| New endpoint without auth check | "Security: no auth middleware on new endpoint" |
| Database query with string concatenation | "Security: SQL injection risk — use parameterized query" |
| File changed that's not in the plan | "Scope creep: [file] was not part of the plan" |
| No tests for modified code | "Tests: changed code has no test coverage" |
| Catch block that does nothing | "Error handling: silent failure at [file:line]" |
| Large function added (> 50 lines) | "Maintainability: new function is complex — consider splitting" |
| Debug code left in | "Cleanup: debug artifact at [file:line]" |

For detailed severity definitions and review comment examples, see [severity-definitions.md](severity-definitions.md).
