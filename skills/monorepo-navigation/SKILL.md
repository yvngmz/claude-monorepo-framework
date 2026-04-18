---
name: monorepo-navigation
description: "Monorepo navigation and cross-package impact assessment. Covers detection heuristics, tool-specific commands, dependency tracing, and build/test ordering. Use when: working in a multi-package project, changing shared code, identifying which packages a change affects. Does NOT apply to: single-package projects, general research (use research-method)."
user-invocable: true
---

# Monorepo Navigation

**Tier:** FLEXIBLE
**Category:** Process

Strategies for working effectively in multi-package repositories. A monorepo is not just a big project — it's a graph of interdependent packages where a change in one can cascade to many others. This skill ensures Claude treats it as such.

---

## When This Skill Activates

- Working in a project with multiple packages, services, or workspaces
- Changing code that might be shared across packages
- Exploring an unfamiliar codebase that might be a monorepo
- Planning changes that could affect multiple packages

---

## Step 1: Detect Monorepo

Before doing anything, determine if you're in a monorepo and what tool manages it.

### Detection Heuristics

Check for these files at the project root (in order of commonness):

| File present | Tool | Ecosystem |
|-------------|------|-----------|
| `pnpm-workspace.yaml` | pnpm workspaces | JavaScript/TypeScript |
| `turbo.json` | Turborepo | JavaScript/TypeScript |
| `nx.json` | Nx | JavaScript/TypeScript |
| `lerna.json` | Lerna | JavaScript/TypeScript |
| `go.work` | Go Workspaces | Go |
| `Cargo.toml` (workspace root) | Cargo Workspace | Rust |
| `settings.gradle` or `settings.gradle.kts` with `includeBuild` | Gradle | Java/Kotlin |
| `pom.xml` with `<modules>` | Maven | Java |
| Directory with `apps/`, `packages/`, `libs/`, `services/` | Various | Any |

### Quick Detection Command

```
ls pnpm-workspace.yaml turbo.json nx.json lerna.json go.work Cargo.toml 2>/dev/null
ls -d apps/ packages/ libs/ services/ 2>/dev/null
```

If any of these exist, you're in a monorepo.

### What to Read First

Once you detect a monorepo, read these files to understand the structure:

1. **Workspace config** — lists which directories contain packages
2. **Root `package.json`** (if JS) — scripts, dev dependencies
3. **One package's config** — understand the individual package structure
4. **Project CLAUDE.md** — conventions specific to this monorepo

---

## Step 2: Identify the Target Package

Before making any change, identify which package(s) are affected.

### Package Identification

| Question | How to answer |
|----------|--------------|
| Which package contains the target file? | Check the file path — usually `packages/<name>/` or `apps/<name>/` |
| Is this a shared package? | Check if other packages import from it |
| Which packages depend on the target? | Use dependency commands (see tool guide) |
| Are there similar packages? | Look for packages with similar names or purposes |

### Never Assume All Packages Are The Same

Each package in a monorepo may have:
- Different frameworks (React app + Express API + shared library)
- Different test runners
- Different build processes
- Different conventions

Read the target package's config before assuming patterns from other packages apply.

---

## Step 3: Cross-Package Impact Assessment

When changing a shared package, determine the blast radius.

### When to Assess Impact

Always assess impact when:
- Modifying a file in `packages/shared/`, `libs/`, `common/`, or any package imported by others
- Changing an exported interface, type, or function signature
- Updating a dependency version in a shared package
- Modifying a configuration file that affects multiple packages

### How to Assess Impact

1. **Find consumers**: Search for imports from the target package across all packages
2. **Count affected packages**: How many packages import this module?
3. **Check import usage**: Are consumers using the specific function/type you're changing?
4. **Classify impact**:

| Change Type | Impact Level | Action |
|-------------|-------------|--------|
| Additive (new export, new function) | Low — no existing consumers affected | Proceed, consumers will adopt when ready |
| Signature change (different params, return type) | High — breaks consumers | Update all consumers in the same PR |
| Removal (delete export, remove function) | High — breaks consumers | Deprecate first, or update all consumers |
| Internal change (private function, internal refactor) | Low — consumers unaffected | Proceed |

### Consumer Discovery Pattern

```
# For JavaScript/TypeScript monorepos
grep -r "from '@scope/package-name'" packages/ apps/
grep -r "from 'package-name'" packages/ apps/

# For Go monorepos
grep -r "module/path/package" .

# For any monorepo
grep -r "import.*package" . --include="*.ts" --include="*.go" --include="*.py"
```

---

## Step 4: Build and Test Order

### Principles

- **Build dependencies before dependents** — shared libs before apps
- **Test affected packages first** — faster feedback
- **Test from the bottom up** — shared packages first, then their consumers

### Order for a Single Package Change

```
1. Test the changed package
2. Build the changed package (if it produces artifacts)
3. Test direct consumers of the changed package
4. Run root-level tests (catches integration issues)
```

### Order for a Shared Package Change

```
1. Test the shared package
2. Build the shared package
3. Test each consumer package (in dependency order)
4. Run root-level build and test
```

### Commands by Tool

For specific build/test commands per monorepo tool, see [monorepo-tool-commands.md](monorepo-tool-commands.md).

---

## Step 5: Workspace-Aware Planning

When creating a plan for a monorepo change:

### Single Package Change

Plan as normal — the change is contained within one package.

### Cross-Package Change

- **Phase 1**: Change the shared package + update its tests
- **Phase 2**: Update each consumer package (one phase per package, or grouped if similar)
- **Phase 3**: Run workspace-level verification

### Key Planning Rules

- Note cross-package impacts explicitly in the plan
- Group consumer updates logically (all API consumers together, all frontend consumers together)
- Test each package independently before testing at the workspace level
- Never skip the workspace-level test — it catches integration issues that per-package tests miss

---

## Proactive Triggers

| Signal | What to Flag |
|--------|-------------|
| Editing a file in `packages/shared/` or `libs/` | "Shared package change — check for consumers across the workspace" |
| Changing an exported interface or type | "Breaking change potential — search for consumers before proceeding" |
| Adding a dependency to one package | "Check if this dependency should be at the workspace root instead" |
| No CLAUDE.md found in a package | "No package conventions documented — read its package.json and tests for patterns" |
| Test command runs all packages instead of target | "Use tool-specific command to run only the affected package's tests" |

For tool-specific commands (build, test, dependency graph), see [monorepo-tool-commands.md](monorepo-tool-commands.md).
