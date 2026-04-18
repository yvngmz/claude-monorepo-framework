# Severity Definitions and Review Comments

> **Note**: These definitions make severity judgments objective. When in doubt, escalate — a false blocker is better than a missed one.

---

## Severity Definitions

### Blocker — Must fix before ship

The change is unsafe, incorrect, or violates a core principle. Shipping it risks bugs, security breaches, data loss, or process violations.

**Criteria** (any one qualifies):
- Code has a confirmed bug or logic error
- Security vulnerability present (injection, auth bypass, data exposure)
- Iron Law violation detected
- Data loss or corruption possible
- Test suite fails on the changed code
- Change breaks existing functionality (regression)

**Examples**:
- SQL query built with string concatenation on user input
- New API endpoint has no authentication check
- Modified function returns wrong value for a known input
- Test for the change fails
- Secret or credential hardcoded in the diff

---

### High — Should fix

The change works but has a quality issue that could cause problems soon. Not dangerous right now, but will accumulate debt.

**Criteria** (any one qualifies):
- Missing tests for changed logic
- Unclear naming that would confuse a new team member
- Missing error handling for a plausible failure scenario
- Potential performance issue with specific data volumes
- Inconsistency with established project patterns
- Comment that's misleading or missing where logic is complex

**Examples**:
- New function with business logic but no test
- Variable named `data` or `result` where `userProfile` would be clearer
- API call with no timeout or retry logic
- N+1 query pattern in a loop that will run for each item in a list
- Error caught and logged but not propagated to the caller

---

### Medium — Nice to have

A style or minor quality improvement. The code works and is reasonably clear, but could be slightly better.

**Criteria**:
- Minor naming improvement
- Comment that could be clearer
- Slight structural improvement (extract helper, reorder conditions)
- Consistency with a pattern used elsewhere but not strictly required

**Examples**:
- Variable name `err` where `ValidationError` would be more descriptive
- Function does two things that could be split, but each is simple
- Magic number that's obvious from context but could be a constant
- Comment explains what the code does instead of why

---

### Low — Optional

Personal preference or cosmetic cleanup. No impact on correctness, security, or maintainability.

**Criteria**:
- Formatting preference (that doesn't contradict project standards)
- Minor optimization with negligible impact
- Suggestion that's purely stylistic

**Examples**:
- Prefer `const` over `let` where variable isn't reassigned
- Slightly more concise way to write the same logic
- Adding a blank line between logical sections of a function

---

## Review Comment Templates

### Constructive Comments (what to write)

A constructive review comment has three parts: **location**, **observation**, **suggestion**.

**Template**: `file:line` — **[severity]**: [what you observed]. [why it's a concern]. Suggestion: [specific fix].

**Blocker example**:
```
src/auth/login.ts:34 — BLOCKER: SQL query is built with string concatenation using
user-supplied `email` parameter. This allows SQL injection — an attacker could bypass
authentication. Suggestion: Use parameterized query:
  `db.query('SELECT * FROM users WHERE email = ?', [email])`
```

**High example**:
```
src/users/create.ts:28 — HIGH: No test for the duplicate email check. If the logic
changes, there's no test to catch regressions. Suggestion: Add a test in
users.test.ts: `test('returns 409 when email already exists')`
```

**Medium example**:
```
src/utils/format.ts:15 — MEDIUM: Magic number `86400` — future readers may not
immediately recognize this as seconds in a day. Suggestion: Extract to
`const SECONDS_PER_DAY = 86400`
```

**Low example**:
```
src/config/env.ts:22 — LOW: Consider using `const` instead of `let` for
`dbPort` since it's never reassigned. Purely stylistic, feel free to ignore.
```

### Unconstructive Comments (what NOT to write)

| Unconstructive | Why it's bad | Constructive version |
|---------------|--------------|-------------------|
| "This is wrong" | No explanation, no fix | "This returns `null` when user is not found, but callers expect a User object — will cause TypeError. Return a 404 response instead." |
| "Bad naming" | No suggestion | "Consider `validatedEmail` instead of `e` — single-letter variables are hard to search for." |
| "Refactor this" | Vague, no direction | "This function validates input AND sends a notification. Split into `validateInput()` and `sendNotification()` so each can be tested independently." |
| "LGTM" on problematic code | Missed issues | Actually review the code — run through the dimensions |
| "I don't like this pattern" | Personal preference, no objective reason | Only flag if it contradicts the project's established patterns |

### Positive Comments

Always include at least one positive observation. Reviews that only point out problems are demoralizing.

**Examples**:
- "Clean separation of concerns here — controller stays thin, logic lives in the service."
- "Good test coverage on the edge cases."
- "Error messages are specific and helpful."
- "Follows the existing patterns in the codebase well."
- "The commit message clearly explains the why."

---

## Severity Escalation

When unsure about severity, use this rule: **escalate**.

| If you think... | Assign... | Because... |
|-----------------|-----------|------------|
| "It's probably fine" | Medium | "Probably" means you're not sure — flag it |
| "It might be a bug" | High | Investigate before downgrading |
| "Is this a security issue?" | Blocker | Security false positives are cheap; false negatives are expensive |
| "Tests might be missing" | High | Missing tests are not medium — they're proof of correctness |
