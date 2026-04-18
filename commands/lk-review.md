---
name: lk-review
description: "Review all uncommitted changes against Iron Laws and quality standards. Delegates to lk-reviewer (opus model) for deep analysis across 7 dimensions: Iron Law compliance, correctness, test coverage, security, architecture, maintainability, plan adherence. Produces structured verdict with blockers/high/medium issues. Suggests next actions based on verdict."
---

# /lk-review — Quality Gate Review

Reviews all uncommitted changes against Iron Laws and quality standards.

## Instructions

### Phase 1: Gather Changes

1. **Collect changes**
   - Run `git diff` to collect all unstaged changes
   - Run `git diff --cached` to collect all staged changes
   - If no changes found, report "No changes to review" and stop

2. **Extract metadata**
   - Detect change type: feature, bugfix, refactor, chore, docs, etc. (from branch name or diff analysis)
   - Count files and lines changed
   - Detect current branch
   - Check for existing plan in `docs/plans/` (for plan adherence check)

### Phase 2: Invoke Reviewer

```
Agent(subagent_type="lk-reviewer", description="Review all current changes", prompt="Review all current uncommitted changes.

Change metadata:
- Type: <detected_change_type>
- Files changed: <count>
- Lines changed: <count>
- Branch: <current_branch>
- Plan exists: <yes/no + path if yes>

Changes to review:
<git_diff_output>

Check against ALL review dimensions:
1. Iron Law compliance (all 6 laws)
2. Correctness
3. Test coverage
4. Security
5. Architecture
6. Maintainability
7. Plan adherence (if plan exists)

Use your preloaded review-checklist and code-quality skills.

Return a structured review with:
- Verdict: APPROVED / APPROVED WITH SUGGESTIONS / NEEDS REVISION
- Blockers (must fix before shipping)
- High priority issues (should fix)
- Medium priority issues (nice to have)
- Iron Law violations (if any)
- Summary (1-2 sentences)")
```

### Phase 3: Present Results

Display the review report to the user in this format:

```
## Code Review Complete

**Verdict**: <VERDICT>
**Change type**: <feature/bugfix/refactor/chore>
**Files changed**: <count>

### Summary
<1-2 sentence summary>

### Issues
#### Blockers (must fix)
- `file:line` — <issue> [severity: critical]
[... or "None"]

#### High Priority (should fix)
- `file:line` — <issue> [severity: high]
[... or "None"]

#### Medium Priority (nice to have)
- `file:line` — <issue> [severity: medium]
[... or "None"]

### Iron Law Compliance
✓/✗ Law 1: No code without a plan
✓/✗ Law 2: No commit without review
✓/✗ Law 3: No scope creep
✓/✗ Law 4: Mandatory skill invocation
✓/✗ Law 5: Tests before done
✓/✗ Law 6: Proactive context management
```

### Phase 4: Next Steps

Based on verdict, present next steps:

**If NEEDS REVISION**:
```
### Next Steps
1. Address blockers listed above
2. Run `/lk-review` again to verify fixes
3. Do not proceed to `/lk-ship` until verdict is APPROVED
```

**If APPROVED WITH SUGGESTIONS**:
```
### Next Steps
1. Review high/medium priority issues
2. Choose: Fix now / Proceed to `/lk-ship`
3. If proceeding: note that suggestions were acknowledged
```

**If APPROVED**:
```
### Next Steps
1. Ready to ship
2. Run `/lk-ship` to commit and create PR
3. Or: continue working if more changes needed

---

## Error Handling

**No changes found**
- Report: "No uncommitted changes to review"
- Suggest: Make changes or check `git status`

**Diff is too large (>5000 lines)**
- Flag: "⚠️ Large change detected — review may be incomplete"
- Suggest: Consider splitting into smaller commits
- Add note: "Proceeding with review, but some issues may be missed"

**Review agent fails or times out**
- Report error with context
- Suggest: Re-run `/lk-review` or review manually
- Do not block workflow on technical failure

**Plan exists but can't be read**
- Note: "Plan found but could not be read — skipping plan adherence check"
- Continue with other review dimensions
- Flag in output: plan adherence was not checked

**Iron Law violations detected**
- Always flag explicitly in output
- If critical violation: Do not allow APPROVED verdict
- Suggest specific fixes for each violation
- Block progression to `/lk-ship` until resolved

**Agent returns invalid verdict**
- Verdict must be one of: APPROVED, APPROVED WITH SUGGESTIONS, NEEDS REVISION
- If invalid: default to NEEDS REVISION and flag error
- Report: "Invalid verdict received, defaulting to NEEDS REVISION"
```
