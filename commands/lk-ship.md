---
name: lk-ship
description: "Handle git workflow end-to-end: commit, branch, PR, deploy verification. Pre-flight checks: changes exist, review passed, tests OK, no scope creep. Delegates commit/branch to lk-shipper (haiku). Creates PR via gh CLI if available. Verifies deploy readiness using deploy-checklist skill. Supports --dry-run to preview actions."
argument-hint: "[--dry-run]"
---

# /lk-ship — Commit, PR, Deploy

Handles the full git workflow: commit, branch, PR, and deploy verification.

## Instructions

### Phase 0: Pre-flight Check

Verify readiness before proceeding:

1. **Check git state**
   - `git status` — are there changes to commit?
   - Count files and lines changed
   - Detect current branch

2. **Detect change context**
   - Change type: feature, bugfix, refactor, chore (from branch name)
   - Detect monorepo structure (if workspace config exists)
   - Estimate blast radius (number of affected packages)

3. **Verify quality gates**
   - Has `/lk-review` been run? (ask user if unsure)
   - Do tests pass? Run the project's test command
   - Any files outside the expected scope? (Iron Law 3)

4. **Confirm with user**
   - Show summary: changes, branch, type
   - Ask: "Proceed with shipping?" (unless --dry-run)

If any check fails, report the issue and stop.

If `--dry-run` flag is present, show what would happen without executing.

### Phase 1: Commit

Invoke the shipper agent:
```
Agent(subagent_type="lk-shipper", description="Commit and prepare PR", prompt="Ship the current changes.

Pre-flight status:
- Changes: <count> files
- Branch: <current_branch>
- Change type: <detected from branch>
- Monorepo: <yes/no>
- Review status: <passed/not confirmed>

Steps:
1. Review git diff and git status
2. Stage changes logically (atomic commits — related changes together)
3. Write descriptive conventional commit messages (format: <type>: <description>)
4. Create branch if needed:
   - Branch name: <change-type>/<slug>
   - Use feat/, fix/, chore/ prefix based on change type
5. Push branch to remote

Follow your preloaded git-discipline and deploy-checklist skills.

Return: commit hashes, branch name, push status.")
```

### Phase 2: PR Creation (if applicable)

If there's a remote repository:

1. **Generate PR description** using this template:
   ```
   ## Summary
   [1-2 sentences describing what changed and why]

   ## Changes
   [Bullet list of main changes]
   - [Change 1]
   - [Change 2]

   ## Testing
   [Describe what tests were run and results]

   ## Rollback Plan
   [If applicable: how to rollback if issues arise]

   ---
   Generated with [Claude Code](https://claude.ai/code)
   ```

2. **Create PR**
   - Use `gh pr create` if GitHub CLI is available
   - If gh CLI not available:
     - Note: "GitHub CLI (gh) not found — skipping automatic PR creation"
     - Suggest: "Install gh CLI or create PR manually using the description above"
     - Continue workflow (don't block)

### Phase 3: Deploy Readiness

Run through the deploy-checklist skill using this template:

```
### Deploy Readiness Checklist

**Change type**: <feature/bugfix/refactor/chore/etc>
**Blast radius**: <estimated impact (low/medium/high)>

#### Pre-deploy checks
- [ ] All tests pass
- [ ] No hardcoded environment values
- [ ] No debug code left in
- [ ] Backward-compatible (if breaking change, migration plan exists)
- [ ] Rollback plan documented
- [ ] Monorepo cross-package impacts verified (if applicable)

#### Deploy status
✓ Ready / ⚠️ Needs attention

#### Items to watch (if any)
- [list any concerns or areas needing monitoring]
```

Use the deploy-checklist skill to verify each item based on change type.

### Output

```
## Ship Complete

### Git Summary
- **Branch**: <feat/fix/chore>/<slug>
- **Commits**: <count> atomic commits
- **Commit hashes**: <list>
- **Push status**: ✓ Success

### PR Status
- **PR URL**: <url> (if created)
- **PR created**: ✓ Yes / ✗ No (reason: <why not>)

### Deploy Readiness
- **Status**: ✓ Ready / ⚠️ Needs attention
- **Change type**: <type>
- **Blast radius**: <estimated impact>

### Next Steps
1. Review PR: <url> (if created)
2. Deploy when ready
3. Monitor for: <items to watch>

### Notes
- [Any warnings or items requiring attention]

---

## Error Handling

**No changes to commit**
- Report: "No uncommitted changes found"
- Suggest: Make changes or check `git status`
- Do not proceed

**Pre-flight checks fail**
- Report which check failed and why
- Suggest: Fix the issue and re-run `/lk-ship`
- Do not proceed until checks pass

**Commit fails**
- Report error with context
- Common causes: merge conflicts, pre-commit hook failures, commit message format issues
- Suggest: Resolve conflicts, fix hook issues, or re-run with different message
- Do not proceed until commit succeeds

**Branch creation fails**
- Report error with context
- Common causes: branch already exists, invalid branch name
- Suggest: Use existing branch or choose different name
- Do not proceed until branch is created

**Push fails**
- Report error with context
- Common causes: no remote configured, permission denied, diverged branches
- Suggest: Set up remote (`git remote add`), check permissions, or pull changes
- Do not proceed until push succeeds

**gh CLI not available**
- Note: "⚠️ GitHub CLI (gh) not found — skipping automatic PR creation"
- Suggest: "Install gh CLI: `brew install gh` or create PR manually"
- Continue workflow (don't block) — provide PR description for manual creation

**Dry-run mode**
- Execute all pre-flight checks
- Show what would happen (commits, branch, PR description)
- Skip actual git operations (no commits, no push)
- Use for previewing actions before running for real

**Deploy readiness fails**
- Report which checks failed
- Suggest: Fix issues or proceed with awareness
- Ask user: "Proceed to deploy? / Fix issues first?"
```
```
