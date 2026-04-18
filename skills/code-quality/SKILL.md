---
name: code-quality
description: "Guidelines for writing clean, maintainable code during implementation. Covers DRY, YAGNI, error handling patterns, naming conventions, anti-patterns, and quality heuristics. Use when: implementing a plan phase, creating new functions or modules, refactoring existing code, writing business logic. Does NOT apply to: debugging (use debugging-method), testing (use test-strategy), git operations (use git-discipline)."
user-invocable: true
---

# Code Quality

**Tier:** FLEXIBLE
**Category:** Implementation

Standards for writing clean, maintainable code. These are guidelines, not dogma — adapt to the project's existing conventions. When in doubt, match what's already in the codebase.

---

## When This Skill Activates

- Writing new functions, classes, or modules
- Modifying existing code during a build phase
- Refactoring code
- Reviewing code for quality (alongside review-checklist)

---

## First Rule: Follow Existing Patterns

Before applying any principle below, read the surrounding code. Match the naming, structure, error handling, and organization already in place.

Consistency within a codebase matters more than following external "best practices." If the project uses try/catch, don't introduce Result types. If files are organized by feature, don't organize by layer. If naming is snake_case, don't use camelCase.

---

## Core Principles

### DRY (Don't Repeat Yourself)

If you copy-paste code with minor changes, extract the pattern into a shared function.

Rule of three: two similar code blocks are acceptable. Three similar blocks need abstraction. But don't abstract prematurely — a shared function called twice that adds indirection without clarity is worse than the duplication.

### YAGNI (You Aren't Gonna Need It)

Don't build for hypothetical future requirements:
- Don't add configuration options nobody asked for
- Don't create abstractions for a single implementation
- Don't add hooks, plugins, or extension points "just in case"

Build what's needed now. When the future requirement actually arrives, refactor then.

### Single Responsibility

Each function should do one thing. If you describe what a function does and use "and", it probably does too much. Each module should have one reason to change.

---

## Quality Heuristics

These are signals to check, not hard limits. Adjust based on project conventions and language idioms.

| Signal | What to check |
|--------|--------------|
| Function feels long | Does it do one thing? Can a helper be extracted? |
| File feels large | Does it have a single responsibility? |
| Function takes many parameters | Can related params be grouped into an object/type? |
| Deep nesting (3+ levels) | Can early returns or guard clauses flatten it? |
| Multiple callback/then levels | Can async/await simplify? |
| Long if/else or switch chain | Can a map, lookup table, or strategy pattern help? |

None of these mean "this is wrong." They mean "take a second look."

---

## Situation Patterns

### Error Handling

| Situation | Approach |
|-----------|----------|
| Expected failure (validation, not found) | Return error result or throw domain-specific error |
| Unexpected failure (network, disk) | Throw/propagate with context. Don't silently catch. |
| User-facing operation | Catch at boundary (controller/handler), return meaningful message |
| Internal operation | Let it propagate. Don't wrap every call in try/catch. |

Rules:
- Never catch an exception and do nothing
- Never catch an exception and just log it — fix the bug or propagate
- Always include context: what failed, what was expected, what was received
- Follow the project's existing error pattern

### Input Validation

- Validate at system boundaries (API endpoints, CLI inputs, external data)
- Don't validate inside internal functions that receive data from your own code
- Validate early — reject invalid input as close to the entry point as possible
- Return specific messages: "Email is required" not "Invalid input"

### State Management

- Prefer immutable data — create new objects instead of mutating
- Avoid global mutable state — pass state through function parameters
- If state must be shared, centralize it in one place
- Side effects should be visible — `getUser` should not silently update a cache

### Naming

- Functions: verb + noun (`getUser`, `calculateTotal`, `validateEmail`)
- Variables: noun (`user`, `total`, `isValid`)
- Booleans: is/has/can/should (`isActive`, `hasPermission`, `canEdit`)
- Constants: describe the value, not the type (`MAX_RETRIES` not `INTEGER_CONST`)
- Avoid abbreviations unless universal in the domain (`id`, `url`, `html`)

### Configuration

- Externalize values that differ between environments (hosts, keys, timeouts)
- Don't externalize values that never change — that's code, not config
- Use environment variables for secrets, never hardcode credentials
- Use constants for values that change rarely but aren't secret

---

## Anti-Patterns

### God Functions
A function that does everything: validates, queries DB, transforms data, sends notifications. Break it into smaller composed functions.

### Deep Nesting
Three or more levels of if/for/while. Flatten with early returns.

### Silent Failures
Catching errors and doing nothing, or returning a default without logging.

### String Concatenation for Queries
Building SQL, URLs, or shell commands by string concatenation. Use parameterized queries, URL builders, or proper escaping.

### Commented-Out Code
Delete it. Git remembers. Comments explain WHY, not store dead code.

### Magic Values
Unnamed numbers or strings scattered in code. Extract to named constants.

---

## Proactive Triggers

Flag these automatically when writing or reviewing code:

| Signal | What to Flag |
|--------|-------------|
| Hardcoded credentials, API keys, or secrets | "Secret detected — move to environment variable" |
| Empty catch block | "Silent failure — handle or propagate the error" |
| Copy-pasted code with minor changes | "Duplication — extract shared function" |
| TODO/FIXME/HACK comment | "Technical debt noted — should this be addressed?" |
| Import from a different architectural layer | "Layer violation — [module] imports from [layer]" |

For concrete code examples (good vs bad with snippets), see [code-patterns-catalog.md](code-patterns-catalog.md).
