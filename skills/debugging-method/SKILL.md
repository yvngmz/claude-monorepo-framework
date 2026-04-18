---
name: debugging-method
description: "RIGID 4-phase debugging protocol: Reproduce, Isolate, Hypothesize, Verify. Prevents guessing and shotgun debugging. Use when: tests fail, bugs appear, unexpected behavior occurs, error messages need investigation, CI fails but local passes. Does NOT apply to: writing new code (use code-quality), researching before changes (use research-method)."
user-invocable: true
---

# Debugging Method

**Tier:** RIGID
**Category:** Process

4-phase systematic debugging protocol. NO random guessing. NO shotgun fixes. Every fix must trace back to a verified root cause.

---

## When This Skill Activates

- A test fails (during build phase or after implementation)
- A bug is reported or observed
- Unexpected behavior occurs in the application
- An error message needs investigation
- CI fails but the same test passes locally
- Something worked before but broke after a change
- Running `/lk-debug` command (structured debugging workflow)

---

## Iron Rule: No Fix Without Root Cause

NEVER propose a fix until Phase 1 (Reproduce) and Phase 2 (Isolate) are complete and Phase 3 (Hypothesize) has produced a specific, testable theory.

Violating this rule = guessing. Guessing produces fixes that mask symptoms while the real bug persists or resurfaces later.

---

## Phase 1: Reproduce

**Goal**: Confirm the failure exists and get the full picture.

### Steps

1. **Run the exact failing command or test** — copy the command from the error report or CI log, run it locally
2. **Capture the FULL error output** — stack trace, error message, exit code, surrounding logs. Do not summarize — read the entire output.
3. **Confirm the failure is consistent** — run it 2-3 times. If intermittent, note the conditions (timing, concurrency, specific data)
4. **If intermittent**: note what makes it appear vs disappear. Intermittent failures are usually race conditions, state leaks, or environment-dependent behavior.

### What NOT to do

- Don't skip to reading the code — you need the error message first
- Don't assume the error message tells the whole story — it points to where the code failed, not necessarily why
- Don't ignore the stack trace — read every frame, especially the ones in your own code

### Decision Point

| Result | Next step |
|--------|-----------|
| Reproducible consistently | Proceed to Phase 2 |
| Reproducible with specific conditions | Note conditions, proceed to Phase 2 |
| Cannot reproduce | Check environment differences (Phase 2 focus: environment) |

---

## Phase 2: Isolate

**Goal**: Narrow down where the problem lives.

### Steps

1. **Locate the failure point** — which file, which function, which line. Use the stack trace as your starting point.
2. **Check if the issue is in the code, the configuration, or the environment**
   - Code: logic error, wrong variable, missing null check
   - Configuration: wrong env var, missing config, incorrect feature flag
   - Environment: different Node/Python/Go version, missing dependency, OS difference
3. **Create a minimal reproduction if possible** — strip away everything unrelated to the failure. The smaller the reproduction, the faster the diagnosis.
4. **Binary search if needed** — comment out half the code (or skip half the test, or remove half the data). If it still fails, the bug is in the remaining half. Repeat until isolated.

### Isolation Checklist

- [ ] Which file(s) are involved?
- [ ] Which function(s) are involved?
- [ ] What input triggers the failure?
- [ ] What input does NOT trigger the failure? (knowing what works is as valuable as knowing what fails)
- [ ] Is the failure in the code, config, or environment?

---

## Phase 3: Hypothesize

**Goal**: Form ONE specific, testable theory about the root cause.

### Rules

- Form exactly ONE hypothesis at a time
- Write it down explicitly: "I believe the issue is [X] because [evidence]"
- Identify what would confirm or refute this hypothesis
- Do NOT form multiple theories and try to fix them all at once

### Good Hypothesis vs Bad Hypothesis

| Good | Bad |
|------|-----|
| "The `getUser()` function returns null when the user ID contains a hyphen, because the regex at line 42 doesn't account for hyphens" | "Something is wrong with the user lookup" |
| "The test fails because the mock database is shared between tests and test B modifies data that test A expects to be clean" | "The tests are flaky" |
| "The build fails in CI because the Docker image uses Node 18 but the package requires Node 20+ — the engines field in package.json specifies >=20" | "The build is broken" |

### Testing a Hypothesis

- Add a log/print that confirms or denies the theory
- Run the specific failing test with the log
- If confirmed → proceed to Phase 4
- If refuted → go back to Phase 2 with a new isolation, then form a new hypothesis

---

## Phase 4: Verify

**Goal**: Apply the minimal fix and confirm it works.

### Steps

1. **Apply the minimal fix** that addresses the root cause — not the symptom. If the fix is large, the hypothesis was probably wrong or the isolation was incomplete.
2. **Run the failing test** — it should now pass
3. **Run related tests** — confirm no regressions. The fix should not break anything that was working.
4. **Run the full test suite** if the change touches shared code

### If the fix doesn't work

- Do NOT pile on more fixes
- Go back to Phase 3 with a new hypothesis
- The original hypothesis was wrong — that's normal, not a failure. Debugging is iterative.

### After the fix

- The fix should be small and targeted. If you're refactoring while debugging, stop — you're scope creeping.
- If you discovered a related issue during debugging, note it but do NOT fix it. File it as a separate task.

---

## Decision Flowchart

```
Something fails
    │
    ├─ Can you reproduce it?
    │   ├─ YES → Isolate: where does it fail?
    │   └─ NO → Check environment differences (CI vs local, versions, config)
    │            └─ Still can't reproduce? Add more logging, ask for reproduction steps
    │
    ├─ Isolated the location?
    │   ├─ YES → Form ONE hypothesis
    │   └─ NO → Binary search: remove half, retry. Repeat.
    │
    ├─ Hypothesis confirmed?
    │   ├─ YES → Apply minimal fix
    │   └─ NO → Re-isolate, form new hypothesis
    │
    └─ Fix applied?
        ├─ Failing test passes + no regressions → DONE
        └─ Still fails or new regression → Back to Phase 3
```

---

## Proactive Triggers

Flag these automatically during debugging:

| Signal | What to Flag |
|--------|-------------|
| Multiple fixes attempted without success | "Stop piling fixes — re-isolate from scratch" |
| Fix is larger than 10-15 lines | "Fix is too large — hypothesis may be wrong or isolation incomplete" |
| Test fails only in CI | "Environment difference — check versions, env vars, file system" |
| Error message mentions a different file than where you're fixing | "Fixing the wrong location — follow the stack trace" |
| Bug appears only after another feature was added | "Likely a regression from recent change — check `git diff` for recent changes to this area" |

---

## Red Flags

| Rationalization | Reality |
|-----------------|---------|
| "Let me just try this fix" | You need a root cause first. Trying random fixes wastes more time than debugging properly. |
| "I think it's this" | Hypothesis without evidence is a guess. Isolate first. |
| "The test is wrong" | The test is probably right. Your code is probably wrong. |
| "It works locally" | Check environment differences systematically — versions, config, data. |
| "I'll fix it and the related issue too" | No scope creep. Fix the bug. Note the related issue separately. |

For tricky debugging scenarios (misleading errors, environment-dependent bugs, race conditions), see [debugging-pitfalls.md](debugging-pitfalls.md).
