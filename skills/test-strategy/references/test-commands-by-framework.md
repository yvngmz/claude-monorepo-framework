# Test Commands by Framework

> **Note**: Always check the project's `package.json`, `Makefile`, `pyproject.toml`, or equivalent for the actual test command. These are defaults — projects may customize them.

---

## JavaScript / TypeScript

### Jest

| Action | Command |
|--------|---------|
| Run all tests | `npm test` or `npx jest` |
| Run single file | `npx jest path/to/test.test.ts` |
| Run matching tests | `npx jest -t "test name pattern"` |
| Run with coverage | `npx jest --coverage` |
| Watch mode | `npx jest --watch` |

**File location**: `__tests__/` directory or `*.test.ts` / `*.test.js` alongside source
**Naming**: `describe('module', () => { test('behavior', () => {}) })`

### Vitest

| Action | Command |
|--------|---------|
| Run all tests | `npx vitest run` |
| Run single file | `npx vitest run path/to/test.test.ts` |
| Watch mode | `npx vitest` |
| Coverage | `npx vitest run --coverage` |

**File location**: Same as Jest — `*.test.ts` alongside source
**Naming**: Same API as Jest — `describe`, `test`/`it`

### Mocha

| Action | Command |
|--------|---------|
| Run all tests | `npm test` or `npx mocha` |
| Run single file | `npx mocha path/to/test.js` |
| With reporter | `npx mocha --reporter spec` |

**File location**: `test/` directory, `*.test.js` or `*.spec.js`

---

## Python

### pytest

| Action | Command |
|--------|---------|
| Run all tests | `pytest` or `python -m pytest` |
| Run single file | `pytest path/to/test_file.py` |
| Run matching tests | `pytest -k "test_name_pattern"` |
| Run with verbose | `pytest -v` |
| Run with coverage | `pytest --cov=module_name` |

**File location**: `tests/` directory, files named `test_*.py` or `*_test.py`
**Naming**: Functions prefixed with `test_`, classes prefixed with `Test`

### unittest

| Action | Command |
|--------|---------|
| Run all tests | `python -m unittest discover` |
| Run single file | `python -m unittest test_module` |
| Run single test | `python -m unittest test_module.TestClass.test_method` |

**File location**: `tests/` directory, files named `test_*.py`
**Naming**: Classes extending `unittest.TestCase`, methods prefixed with `test_`

---

## Go

### go test

| Action | Command |
|--------|---------|
| Run all tests in package | `go test ./...` |
| Run single package | `go test ./pkg/service` |
| Run with verbose | `go test -v ./...` |
| Run matching tests | `go test -run TestNamePattern ./...` |
| Run with coverage | `go test -cover ./...` |
| Generate coverage profile | `go test -coverprofile=coverage.out ./...` |

**File location**: Same directory as source, files named `*_test.go`
**Naming**: Functions prefixed with `Test` (e.g., `TestCalculateDiscount`), testify suite pattern for grouping

---

## Java

### JUnit (Maven)

| Action | Command |
|--------|---------|
| Run all tests | `mvn test` |
| Run single class | `mvn test -Dtest=ClassNameTest` |
| Run single method | `mvn test -Dtest=ClassNameTest#methodName` |
| Skip tests | `mvn -DskipTests` (for build only) |

### JUnit (Gradle)

| Action | Command |
|--------|---------|
| Run all tests | `./gradlew test` |
| Run single class | `./gradlew test --tests ClassNameTest` |

**File location**: `src/test/java/`, mirrors source structure
**Naming**: Classes suffixed with `Test`, methods annotated with `@Test`

---

## Rust

### cargo test

| Action | Command |
|--------|---------|
| Run all tests | `cargo test` |
| Run single test | `cargo test test_name` |
| Run with output | `cargo test -- --nocapture` |
| Run ignored tests | `cargo test -- --ignored` |

**File location**: Same file as source (unit tests in `#[cfg(test)]` module) or `tests/` directory (integration tests)
**Naming**: Functions annotated with `#[test]`

---

## General Patterns

### Test File Location Conventions

| Pattern | Location |
|---------|----------|
| Colocated | `*.test.ts` next to source file (Jest, Vitest, Go) |
| Separate directory | `tests/` or `__tests__/` directory (Python, Java) |
| Mirror structure | `src/module/foo.ts` → `tests/module/foo.test.ts` |

### Always Check Before Running

1. Read `package.json` scripts, `Makefile`, or equivalent for the project's test command
2. Check if there's a test database or test environment setup needed
3. Look at existing tests for the project's testing patterns and conventions
4. Don't invent custom test runners — use what the project already has
