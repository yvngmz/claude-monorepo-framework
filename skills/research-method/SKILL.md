---
name: research-method
description: "Systematic codebase exploration BEFORE making changes. Provides two modes: Quick (bugs, single-file fixes) and Deep (new features, refactors). Covers scope identification, dependency mapping, pattern discovery, and risk assessment. Use when: exploring unfamiliar code, assessing feasibility, preparing to plan a feature. Does NOT apply to: planning (use planning-discipline), debugging (use debugging-method)."
user-invocable: true
---

# Research Method

**Tier:** FLEXIBLE
**Category:** Process

Systematic codebase exploration protocol. Understand before changing. Every implementation mistake traces back to insufficient research — this skill exists to prevent that.

---

## When This Skill Activates

Recognize these patterns from the user:

- "Add a feature that..."
- "Fix the bug where..."
- "Refactor the..."
- "How does [module] work?"
- "What would need to change to..."
- "Is it possible to..."
- Any task that involves modifying code you haven't read yet

If you're about to write code and haven't systematically explored the affected area → this skill applies.

---

## Research Modes

### Mode Selection

| Signal | Mode | Depth |
|--------|------|-------|
| Bug fix, typo, config change, single file | Quick | 5-8 files, 2 dependency levels |
| New feature, refactor, multi-file change | Deep | 15-20 files, 3 dependency levels |
| Unfamiliar codebase, large scope | Deep | 20+ files, 3+ dependency levels |

If unsure, default to Deep. Quick mode is for when you're confident the change is isolated.

### Quick Research

For focused changes where the scope is clear:

1. Read the target file and its direct imports
2. Find and read the tests for the target file
3. Check for 1-2 similar patterns already in the code
4. Produce a brief summary (10-15 lines)

Stop after 8 files. If you can't understand the change in 8 files, escalate to Deep.

### Deep Research

For changes where scope, dependencies, or patterns are unclear:

1. Full 4-phase protocol below
2. Produce a structured research brief
3. Pass the Research Complete quality gate

Stop after 20 files. If research is still incomplete, compact and continue with a focused second pass.

---

## Phase 1: Scope Identification

**Goal**: Find where the change needs to happen.

### Entry Points by Project Type

| Project Type | Read First |
|-------------|------------|
| Node.js/TypeScript | `package.json` (scripts, deps), `tsconfig.json`, `src/index.ts` |
| React/Next.js | `package.json`, `app/` or `src/` entry, `next.config.*` |
| Go | `go.mod`, `main.go`, `cmd/` directory |
| Python | `setup.py` or `pyproject.toml`, `requirements.txt`, `__init__.py` |
| Java | `pom.xml` or `build.gradle`, main class, `application.properties` |
| Monorepo | Workspace config first (`pnpm-workspace.yaml`, `go.work`, `turbo.json`) |

### Heuristics

- Read max 3 entry point files to orient yourself
- Use Grep to locate candidate files by keyword before reading them
- List all candidate files before reading any — prioritize, don't wander
- If the project has a CLAUDE.md, read it first. It contains conventions.

### Scope Output

```
Target: [package/module/service]
Entry points read: [files]
Candidate files: [list of files relevant to the change]
```

---

## Phase 2: Dependency Mapping

**Goal**: Understand what the change touches and what touches it.

### What to Trace

| Layer | Trace |
|-------|-------|
| Internal imports | Files that import the target module |
| Function calls | Functions called by and calling the target code |
| API contracts | Endpoints, request/response types, status codes |
| Database queries | Tables, columns, ORM models, migrations |
| Shared types | Interfaces, types, enums used across modules |
| Configuration | Env vars, feature flags, config files affecting the change |

### What to Ignore

- `vendor/`, `node_modules/`, `dist/`, `build/` — third-party code
- Generated files (`.generated.`, `.pb.go`, `__generated__/`)
- Lock files, cache directories
- Test fixtures and mock data (unless debugging test issues)

### Depth Limit

- **Max 3 levels deep** from the target file
- At each level, note the dependency but don't trace further unless critical
- If a dependency is in a different package/service, note it but don't trace into it

### Mapping Format

For the dependency mapping format and an example, see [dependency-graph-template.md](dependency-graph-template.md).

---

## Phase 3: Pattern Discovery

**Goal**: Understand how things are done in this codebase so changes fit naturally.

### What to Look For

| Category | What to Find |
|----------|-------------|
| **Naming conventions** | camelCase? snake_case? File naming patterns? |
| **Error handling** | Try/catch? Result types? Error codes? Centralized handler? |
| **State management** | Where is state? How is it updated? Immutable or mutable? |
| **Testing patterns** | Framework, test location, naming, fixtures, mocks |
| **Logging** | What logger? What level? Structured or plain? |
| **API patterns** | REST? GraphQL? Versioning? Auth middleware? |
| **Database patterns** | ORM? Raw SQL? Migrations? Seeding? |
| **CI/CD patterns** | Pipeline config, test requirements, deployment flow |

### Reference Implementations

Look for a feature similar to the one being planned. If adding a new API endpoint, find an existing endpoint and study:
- How it's registered (router, middleware)
- How it validates input
- How it handles errors
- How it's tested
- What services/repositories it calls

The closest existing feature is your template. Don't invent patterns when the codebase already has them.

### Pattern Output

```
Conventions found:
- Naming: [pattern with example]
- Error handling: [pattern with example]
- Testing: [framework, location, naming pattern]
- Reference implementation: [file path — similar feature already in code]
```

---

## Phase 4: Risk Assessment

**Goal**: Identify what could go wrong before it does.

### Risk Scoring

| Risk Level | Criteria |
|------------|----------|
| **High** | No tests for affected code, shared module used by 3+ consumers, database schema change, external API dependency, authentication/authorization change |
| **Medium** | Limited tests, module used by 1-2 consumers, configuration change, internal API change |
| **Low** | Well-tested code, isolated module, pure function, no side effects, only consumer is the change itself |

### Assessment Output

```
Risk: [High/Medium/Low]
- High risks: [list]
- Medium risks: [list]
- Low risks: [list]
Feasibility: [High/Medium/Low] — [explanation]
```

---

## Proactive Triggers

Flag these automatically during research without being asked:

| Signal | What to Flag |
|--------|-------------|
| No tests found for target code | "Affected code has no tests — changes are high risk" |
| Circular imports detected | "Circular dependency between [A] and [B] — refactoring may cascade" |
| TODO/FIXME/HACK comments in target area | "Existing technical debt: [list comments found]" |
| Hardcoded values in target area | "Hardcoded [value] at [file:line] — should be configurable?" |
| Dead code (unreferenced exports, unreachable branches) | "Potential dead code: [list]" |
| Multiple patterns for the same thing | "Inconsistent patterns: [A] does X, [B] does Y for the same operation" |
| Large functions (> 50 lines) in target area | "Complex function [name] at [file:line] — consider splitting" |
| Missing error handling | "Unhandled error path: [specific case]" |

---

## Output Format

### Research Brief

For the complete template with a filled example, see [research-brief-template.md](research-brief-template.md).

Quick structure:

```
## Research Brief

### Current State
[2-3 sentences: how things work now]

### Affected Files
- `path/to/file` — [what it does, why it's relevant]

### Dependencies
- Internal: [list modules/packages]
- External: [list packages/APIs]

### Patterns Found
[Key conventions to follow]

### Risks
- High: [items]
- Medium: [items]

### Feasibility: [High/Medium/Low]
[1-2 sentence explanation]
```

### Quick Brief (Quick Research mode)

```
## Quick Brief: [topic]

Target: `path/to/file`
Similar pattern: `path/to/reference/file`
Tests exist: Yes/No
Risk: Low/Medium
Notes: [1-2 observations]
```

---

## Research Quality Gate

Before declaring research complete, verify against the Research Complete gate from quality-gates:

- [ ] Target scope identified (files, packages, modules)
- [ ] Dependencies mapped (internal and external)
- [ ] Existing patterns and conventions documented
- [ ] Risks identified with severity (High/Medium/Low)
- [ ] Feasibility assessed (High/Medium/Low)

If any checkbox is unchecked, research is incomplete. Do not proceed to planning.
