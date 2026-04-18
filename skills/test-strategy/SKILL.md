---
name: test-strategy
description: "RIGID testing standards. Defines what to test, when to test, test structure (Arrange-Act-Assert), and relevance heuristics. Use when: writing tests during build phase, verifying implementation, deciding what to test, checking if testing is sufficient. Does NOT apply to: debugging failing tests (use debugging-method), code quality (use code-quality)."
user-invocable: true
---

# Test Strategy

**Tier:** RIGID
**Category:** Implementation

Standards for writing effective tests that prove correctness. Tests are not optional — they are proof that the code does what it claims. Iron Law 5: no task is done if tests are failing or absent.

---

## When This Skill Activates

- Writing tests during a build phase
- Deciding what to test for a new feature or change
- Verifying that implementation is complete (tests must exist and pass)
- Reviewing whether test coverage is adequate

---

## First Rule: Test Behavior, Not Implementation

Tests should verify WHAT the code does, not HOW it does it.

- If you're testing private methods, you're testing implementation — test the public interface instead
- If tests break when you refactor internals (without changing behavior), the tests are coupled to implementation
- If you need to mock internal functions to test something, you're probably testing at the wrong level

---

## What to Test — Relevance Heuristics

Not everything needs a test. Use this decision framework:

### Must Test (always)

| What | Why |
|------|-----|
| Public API endpoints | Contract with consumers — breakage is visible |
| Business logic / calculations | Where bugs cause real damage |
| Data transformations | Easy to get wrong, easy to verify |
| Error handling paths | Users see these when things go wrong |
| Authentication / authorization | Security-critical |
| Bug fixes | Regression protection — the bug must have a reproducing test |

### Should Test (usually)

| What | Why |
|------|-----|
| Edge cases on input | Boundary conditions are where bugs live |
| State transitions | State machines are easy to break |
| Integration between modules | Interfaces between components are failure-prone |
| Configuration-dependent behavior | Different configs may produce different results |

### Skip Testing (acceptable)

| What | Why it's OK to skip |
|------|-------------------|
| Simple getters/setters | Trivially correct — testing them adds no value |
| Framework boilerplate | Already tested by the framework |
| Third-party library behavior | Not your code, not your responsibility |
| UI layout/styling | Visual correctness needs manual or visual regression tools |
| One-line delegations | If `function X() { return Y.X() }`, test Y instead |

### Decision Flowchart

```
Is there business logic?
  ├─ YES → Must test
  └─ NO → Is it a public API or integration point?
              ├─ YES → Must test
              └─ NO → Is there any branching (if/else, switch)?
                          ├─ YES → Should test
                          └─ NO → Is it trivially correct (getter, one-liner)?
                                      ├─ YES → Skip
                                      └─ NO → Test it
```

---

## Test Types and When to Use Them

### Unit Tests

- **What**: Test a single function or class in isolation
- **When**: Business logic, calculations, data transformations, validation
- **Mocking**: Mock external dependencies (database, API, file system). Do NOT mock the module under test.
- **Speed**: Should be fast (< 100ms per test)

### Integration Tests

- **What**: Test multiple modules working together
- **When**: API endpoints, database operations, service-to-service communication
- **Mocking**: Mock only external services. Use real database if possible (test DB or in-memory).
- **Speed**: Can be slower (< 1s per test)

### End-to-End Tests

- **What**: Test the full user flow through the system
- **When**: Critical user journeys (signup, purchase, core workflow)
- **Mocking**: None — hit real systems (staging/test environment)
- **Speed**: Slow — use sparingly. Only for the most important paths.

### The Testing Pyramid

```
        /\
       /  \        E2E — few, slow, high confidence
      / E2E\
     /------\
    /  Integ \     Integration — moderate, testing interfaces
   /----------\
  /   Unit     \   Unit — many, fast, testing logic
 /--------------\
```

More unit tests, fewer integration tests, minimal E2E. The pyramid keeps your suite fast while still catching real bugs.

---

## Test Structure: Arrange-Act-Assert

Every test follows this 3-part structure:

### Arrange — Set up the preconditions

- Create the inputs
- Set up mocks or fixtures
- Initialize the state needed for the test

### Act — Execute the thing being tested

- Call the function or endpoint
- Trigger the action
- One action per test — if you need to test multiple actions, write multiple tests

### Assert — Verify the result

- Check the output or return value
- Check the side effects (database state, function calls)
- Check the error if testing error handling
- Be specific: assert the exact value, not just "truthy" or "defined"

### Example Pattern

```
describe('calculateDiscount')
  test('returns 20% discount for premium users with orders over $100')
    // Arrange
    user = { tier: 'premium' }
    order = { total: 150 }

    // Act
    result = calculateDiscount(user, order)

    // Assert
    expect(result).toBe(30)  // 20% of 150
```

---

## Test Naming

The test name should describe the expected behavior, not the implementation:

| Good Name | Bad Name |
|-----------|----------|
| `returns 404 when user not found` | `test1` |
| `calculates 20% discount for premium users` | `discountTest` |
| `rejects email without @ sign` | `validationTest` |
| `creates user and returns 201 with user object` | `postTest` |

Pattern: `[action] [expected result] when [condition]`

---

## What Each Test Must Cover

For every function or endpoint you test, verify these dimensions:

### Happy Path

The normal case with valid input. Does it return the correct result?

### Edge Cases

- Empty input (`[]`, `""`, `null`, `undefined`)
- Boundary values (`0`, `MAX_INT`, first/last item)
- Minimum and maximum allowed values
- Single item vs many items

### Error Cases

- Invalid input (wrong type, malformed data)
- Missing required fields
- Unauthorized access
- Resource not found
- Service unavailable

### Idempotency

If the operation should be idempotent (calling it twice gives the same result as calling it once), test that explicitly.

---

## When to Write Tests

| Situation | When to write |
|-----------|--------------|
| New feature | Write tests as you implement — each step gets tested before moving on |
| Bug fix | Write a FAILING test that reproduces the bug first, then fix the code |
| Refactoring | Tests must exist BEFORE refactoring. Run them after to confirm behavior unchanged |
| Modifying existing code | Add tests for the code you're touching, even if it wasn't tested before |

### Bug Fix Protocol

1. Write a test that reproduces the bug — it should FAIL
2. Fix the code
3. The test should now PASS
4. Run related tests to confirm no regression

This proves the fix addresses the actual bug, not a symptom.

---

## Proactive Triggers

Flag these automatically during implementation:

| Signal | What to Flag |
|--------|-------------|
| No tests written for new code | "Implementation needs tests — Iron Law 5" |
| Test only covers happy path | "Missing edge cases and error cases" |
| Test name describes implementation | "Test name should describe behavior, not implementation" |
| Mocking the module under test | "Don't mock what you're testing — test the real behavior" |
| Multiple assertions on unrelated behavior | "Split into separate tests — one assertion per behavior" |
| Test depends on execution order | "Test has hidden dependencies — each test must be independent" |
| Large test setup (> 15 lines) | "Consider extracting test fixtures or factory functions" |

---

## Red Flags

| Rationalization | Reality |
|-----------------|---------|
| "Too simple to test" | Simple code breaks too. Takes 30 seconds to write the test. |
| "I'll write tests after" | Tests-after means "what does this do?" Tests-first means "what should this do?" |
| "Testing would take too long" | Debugging untested code takes longer than writing the test. |
| "It's just a refactor, no tests needed" | Refactors MUST have pre-existing tests to confirm behavior is unchanged. |
| "100% coverage or nothing" | Meaningful coverage > percentage coverage. Test what matters. |

For test commands and conventions by framework, see [test-commands-by-framework.md](test-commands-by-framework.md).
