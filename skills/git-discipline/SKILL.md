---
name: git-discipline
description: "RIGID git workflow conventions. Covers commit messages (conventional format), atomic commits, branch naming, safety rules, and merge conflict resolution. Use when: committing code, creating branches, managing git history, preparing to push, resolving merge conflicts. Does NOT apply to: code writing (use code-quality), deployment (use deploy-checklist)."
user-invocable: true
---

# Git Discipline

**Tier:** RIGID
**Category:** Implementation

Conventions for clean, safe git operations. Git mistakes are hard to undo and easy to make. Follow these rules exactly.

---

## When This Skill Activates

- Creating a commit
- Creating or switching branches
- Preparing to push
- Resolving merge conflicts
- Any git operation that modifies history or shared state

---

## Commit Messages

### Format

```
type(scope): imperative description

[optional body explaining WHY — not what]
```

### Types

| Type | When to use |
|------|------------|
| `feat` | New feature or significant enhancement |
| `fix` | Bug fix |
| `refactor` | Code reorganization without behavior change |
| `test` | Adding or updating tests |
| `chore` | Maintenance, config, dependencies, tooling |
| `docs` | Documentation changes |
| `style` | Formatting, whitespace, semicolons — no logic change |
| `perf` | Performance improvement |

### Rules

- Subject line: max 50 characters, imperative mood ("add" not "added" or "adds")
- Body (optional): explain WHY the change was made. The diff shows WHAT.
- No period at the end of the subject line
- Reference issue/ticket numbers in the body, not the subject

### Examples

```
feat(auth): add OAuth2 login support

Users can now log in via Google and GitHub OAuth2.
Redirect URI handling follows the pattern in auth.controller.ts.

Closes #142
```

```
fix(api): handle null user in profile endpoint

The /api/profile endpoint crashed when the session had expired
but the JWT was still present. Added null check before DB lookup.

Fixes #198
```

```
chore(deps): update express to 4.19.2

Security patch for CVE-2024-XXXX.
```

---

## Atomic Commits

Each commit should represent ONE logical change.

### What "one logical change" means

| Situation | Commits |
|-----------|---------|
| Fixed a bug AND added a test for it | Two commits: `fix(scope): ...` then `test(scope): ...` |
| Added a feature AND updated config for it | Two commits: `chore(config): ...` then `feat(scope): ...` |
| Refactored a function AND fixed a bug found during | Two commits: `refactor(scope): ...` then `fix(scope): ...` |
| Changed 10 files for one feature | One commit — it's one logical unit |
| Changed 3 unrelated things in one file | Three commits — different logical changes |

### Why atomic commits matter

- Easier to revert one change without affecting others
- Easier to review — each commit tells a coherent story
- Easier to bisect when finding which commit introduced a bug
- Cleaner git history for the team

---

## Branch Naming

| Pattern | When |
|---------|------|
| `feat/<slug>` | New feature |
| `fix/<slug>` | Bug fix |
| `chore/<slug>` | Maintenance, config, dependencies |
| `refactor/<slug>` | Code reorganization |

The slug should be short, descriptive, and use hyphens: `feat/oauth2-login`, `fix/null-user-crash`, `chore/update-deps`.

---

## Safety Rules

### ALWAYS Do

- Run `git status` and `git diff` before committing — know what you're committing
- Check `git diff --cached` after staging — verify staged changes match intent
- Pull or rebase before pushing if the remote has new commits
- Use `git stash` to save work in progress before switching branches

### NEVER Do

- NEVER commit files with secrets (.env, credentials, private keys, API keys)
- NEVER force push to `main` or `master`
- NEVER use `--no-verify` to skip hooks
- NEVER commit generated files that are in `.gitignore`
- NEVER leave merge conflict markers in committed code
- NEVER push directly to `main` — use a branch and PR

### Secret Detection

Before every commit, scan the staged files for:

- `.env` files
- Files containing `password`, `secret`, `token`, `api_key`, `private_key`
- Config files with hardcoded URLs containing credentials
- Any file that looks like a certificate or SSH key

If you find one: unstage it, add it to `.gitignore`, and warn the user.

---

## Merge Conflict Resolution

### Strategy

1. **Read both sides** — understand what each branch changed and why
2. **Don't just pick one side** — integrate both changes if they're compatible
3. **Test after resolving** — run the test suite to confirm nothing broke
4. **Commit the resolution** — don't leave unresolved conflicts

### Rebase vs Merge

| Situation | Use | Why |
|-----------|-----|-----|
| Your feature branch is behind main | Rebase onto main | Clean history, no merge commits |
| Multiple people working on same branch | Merge | Preserves everyone's commit history |
| Large divergence between branches | Merge | Rebase would create too many conflicts at once |
| Squashing a feature branch before merge | Rebase -i or squash merge | One clean commit for the feature |

### Conflict Resolution Checklist

- [ ] All conflict markers (`<<<<<<<`, `=======`, `>>>>>>>`) removed
- [ ] Both sides' changes are preserved where compatible
- [ ] Code compiles/runs after resolution
- [ ] Tests pass after resolution

---

## Pre-Commit Checklist

Before creating any commit, verify:

- [ ] All tests pass
- [ ] No debug code (console.log, print statements, breakpoints)
- [ ] No commented-out code (delete it, git remembers)
- [ ] No secrets or credentials in the diff
- [ ] Commit message is descriptive and follows format
- [ ] Changes are atomic (one logical unit per commit)
- [ ] No files modified outside the task scope (Iron Law 3)

---

## Proactive Triggers

Flag these automatically during git operations:

| Signal | What to Flag |
|--------|-------------|
| `.env` file in staging area | "Secret file detected — do NOT commit" |
| `package-lock.json` + `package.json` both modified | "Dependency change — verify lock file matches package.json" |
| Commit touches 10+ files | "Large commit — should this be split into atomic commits?" |
| Committing to `main` directly | "Direct commit to main — use a branch instead" |
| Generated/binary files in staging | "Generated file detected — should be in .gitignore" |
| Staged file not related to task | "Scope creep: [file] may be outside the task scope" |

For emergency git procedures (accidental commit to main, force push recovery), see [emergency-procedures.md](emergency-procedures.md).
