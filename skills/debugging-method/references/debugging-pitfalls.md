# Debugging Pitfalls

> **Note**: These are traps that make bugs harder to find than they should be. Each entry describes the pitfall, why it's misleading, and the actual debugging strategy.

---

## Pitfall 1: The Error Is Nowhere Near the Stack Trace

**Symptom**: Stack trace points to line 42 of `utils.ts`, but the bug is actually in `config.ts` which passed wrong data 3 function calls earlier.

**Why it's misleading**: Stack traces show where the code crashed, not where the wrong value originated. The crash location is the victim, not the culprit.

**Strategy**: Trace the bad value backward. When `utils.ts:42` crashes on `undefined`, don't fix `utils.ts` — find who passed `undefined` and why. Use the full stack trace: go up frame by frame and check what each function received.

**Example**: `TypeError: Cannot read property 'id' of undefined` at `user.name = response.user.id` → the real bug is that `response` doesn't have a `user` property, which means the API call or the data transformation upstream is wrong.

---

## Pitfall 2: Works Locally, Fails in CI

**Symptom**: All tests pass on your machine but the same commit fails in CI.

**Why it's misleading**: The instinct is to blame CI ("CI is flaky"). Usually it's an environment difference you're not accounting for.

**Common causes**:
- Different runtime version (Node 18 locally vs Node 16 in CI)
- Different file system behavior (case-sensitive in CI, case-insensitive on macOS)
- Missing environment variable that exists in your `.env` but not in CI
- Test execution order differs (parallel vs sequential)
- Dependency version drift (`package-lock.json` not committed, CI resolves different versions)

**Strategy**: Reproduce the CI environment as closely as possible. Check the CI config for the runtime version, env vars, and test commands. Run the exact same command CI runs.

---

## Pitfall 3: Test Passes in Isolation, Fails in the Suite

**Symptom**: Running `test auth.test.ts` passes. Running `npm test` (full suite) fails on `auth.test.ts`.

**Why it's misleading**: Looks like the test is flaky. Actually, another test is leaving behind state that affects this test.

**Common causes**:
- Shared database state not cleaned between tests
- Global variables or singletons modified by a previous test
- Mock not properly restored after a test
- File system artifacts left by a previous test
- Cache not invalidated between tests

**Strategy**: Find which test is poisoning the well. Run the failing test with each other test individually: `test auth.test.ts user.test.ts`, `test auth.test.ts products.test.ts`, etc. When it fails, the other test in the pair is the culprit. Then fix the state leak, not the failing test.

---

## Pitfall 4: The Bug Only Appears the Second Time

**Symptom**: Function works correctly the first call, returns wrong result on subsequent calls.

**Why it's misleading**: You test it once, it works. You assume it's fine. But something was mutated that affects the second call.

**Common causes**:
- Function modifies a global or module-level variable
- Object passed by reference is mutated inside the function
- Cache not cleared between calls
- Database transaction not committed/rolled back
- Iterator/generator exhausted after first use

**Strategy**: Call the function twice with the same input. If the second call returns different results, look for mutable state. Check: global variables, module-level caches, objects passed as parameters that get mutated.

---

## Pitfall 5: Circular Import Causing Undefined

**Symptom**: `TypeError: X is not a constructor` or imported value is `undefined` despite being clearly exported.

**Why it's misleading**: The import looks correct. The export exists. But at the time the import is evaluated, the module hasn't finished loading yet because of a circular dependency.

**How to detect**:
- Check if module A imports from B, and B imports from A (directly or transitively)
- Look for patterns like: `a.ts` → `b.ts` → `c.ts` → `a.ts`

**Strategy**: Break the cycle. Options:
- Move the shared dependency to a third module that both import
- Use dependency injection instead of direct import
- Move the import from the top of the file to inside the function that needs it (lazy import)

---

## Pitfall 6: Silent Failure Masked by Error Handling

**Symptom**: Something doesn't work but there's no error. Code silently proceeds with wrong or empty data.

**Why it's misleading**: There's no error to investigate. The bug hides behind a catch block, an optional chain, or a fallback value.

**Common causes**:
- `try/catch` that swallows the error without rethrowing or logging
- Optional chaining (`?.`) that returns `undefined` instead of throwing
- Default/fallback values that hide missing data (`const x = data.value || 'default'`)
- Promise `.catch(() => {})` that silently discards rejection
- Error logging at too low a level to notice

**Strategy**: Temporarily remove or expose the silent error handling:
- Remove the try/catch temporarily — let it throw
- Add explicit logging before optional chains
- Check if fallback values are being used unexpectedly
- Add `console.log` or breakpoints at the point where the code diverges from expected behavior

---

## Pitfall 7: Timing-Dependent Bug (Race Condition)

**Symptom**: Bug appears unpredictably. Sometimes works, sometimes doesn't. Often correlates with system load or network latency.

**Why it's misleading**: Reproducing it is hard because it depends on timing. You might not see it locally because your machine is fast enough.

**Common causes**:
- Async operation not awaited
- Shared mutable state accessed concurrently
- Database query returns before transaction is committed
- UI state updated before data is loaded
- Event listener fires before initialization is complete

**Strategy**:
- Add deliberate delays (`setTimeout`, `sleep`) to make the race condition more reproducible
- Check every async operation: is it awaited? Is the result used before it's ready?
- Look for shared state that could be modified by concurrent operations
- Check if initialization/ordering assumptions are guaranteed or just coincidental

---

## Pitfall 8: The Fix That "Should Work" But Doesn't

**Symptom**: You apply a fix that logically addresses the root cause, but the bug persists.

**Why it's misleading**: The hypothesis was correct but the fix didn't reach the actual code being executed. The code you edited is not the code that's running.

**Common causes**:
- Old compiled/cached version still running (restart the server, rebuild)
- The function you edited has a duplicate somewhere else that's actually being called
- The import path resolves to a different file than you think (aliasing, re-exports)
- Hot reload didn't pick up the change
- The test is importing from a different location than expected

**Strategy**: Verify your fix is actually being executed:
- Add a `console.log` or `print` at the exact line you changed — if you don't see it, you're editing the wrong file
- Check the import resolution: which file does `import X from './Y'` actually resolve to?
- Rebuild, restart, clear cache — force a fresh execution
