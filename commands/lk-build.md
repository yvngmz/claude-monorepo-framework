---
name: lk-build
description: "Execute plan phases with validation gates. For each phase: discovery (lk-researcher) → implementation (lk-implementer) → review (lk-reviewer) → user gate. Supports --phase N for single-phase execution. Commits phase changes after user approval. Context-heavy: suggest /compact after completion."
argument-hint: "<plan-path> [--phase N]"
---

# /lk-build — Execute Plan

Executes an existing plan phase by phase, with validation gates between each phase.

## Instructions

Parse the plan path from `$ARGUMENTS`. If no path provided, look for the most recent plan in `docs/plans/` or ask the user.

Optional: `--phase N` to execute only a specific phase.

### Phase 0: Load Plan

1. **Read and verify plan**
   - Read the plan file
   - Verify plan passes quality checks (no TBDs, has phases, has verification)
   - If plan has TBDs: reject and ask user to run `/lk-plan` first

2. **Extract plan metadata**
   - Estimated complexity
   - Cross-package impact (if monorepo)
   - Total phases and phase names
   - Files affected (count and list)

3. **Detect project patterns** (from plan or quick scan)
   - Naming conventions to follow
   - Test patterns (framework, location)
   - Any phase-specific constraints

4. **Display plan overview and confirm**
   - Show plan summary
   - Confirm which phases to execute (all or specific phase with --phase N)

### Phase Loop (for each phase, or specified phase)

For each phase in the plan:

#### Step A: Code Discovery

Invoke the research agent for quick context:
```
Agent(subagent_type="lk-researcher", description="Pre-impl discovery for phase <N>", prompt="Quick discovery for phase <phase_number>: <phase_name>

Files to examine:
<file_list_from_plan>

Goal: Understand current state before implementation.
Read each file and report:
- Current implementation (brief)
- Naming patterns in this area
- Test patterns used
- Any gotchas or warnings

Keep it brief — just what's needed for implementation.
Return: Discovery brief with file-level summaries.")
```

#### Step B: Implementation

Invoke the implementer agent:
```
Agent(subagent_type="lk-implementer", description="Implement phase <N>", prompt="Implementation task: <phase_goal>

Plan phase details:
<full_phase_content_from_plan>

Discovery context:
<discovery_brief_from_Step_A>

Project patterns:
<patterns_from_Phase_0>

Follow your preloaded code-quality, test-strategy, and debugging-method skills.

REQUIREMENTS:
- Implement all tasks in the phase
- Write tests for each change (use test-strategy skill)
- Follow project patterns discovered
- Run tests after implementation
- Fix any failures using debugging-method skill

Return: Implementation report with:
- Files modified (with descriptions)
- Tests written (with results)
- Any issues encountered
- Status: DONE / NEEDS ATTENTION")
```

#### Step C: Review Gate

If the implementation reports DONE:
```
Agent(subagent_type="lk-reviewer", description="Review phase <N> changes", prompt="Review the changes from phase <phase_number>: <phase_name>

Plan: <phase_summary>

Changes to review:
<git_diff_output>

Check against:
- Iron Laws (all 6)
- review-checklist skill dimensions
- Plan adherence (did we implement what was planned?)

Return: Verdict with:
- APPROVED / APPROVED WITH SUGGESTIONS / NEEDS REVISION
- Blockers (if any)
- High priority issues (if any)
- Iron Law violations (if any)")
```

#### Step D: User Gate (Mandatory)

Present phase results to the user in this format:

```
## Phase <N> Complete

**Goal**: <phase_goal>
**Status**: <implementation_status>

### Changes Made
Files modified: <count>
- `path/to/file` — <what changed>
[...]

### Tests
- <test_name>: PASS
- <test_name>: PASS
[...]

### Review Verdict
<verdict>: <summary>

### Issues (if any)
- Blockers: <list or none>
- High priority: <list or none>

**Decision**: PASS / CONDITIONAL PASS / FAIL
```

- **FAIL**: fix issues and retry the phase
- **CONDITIONAL PASS**: note issues, proceed with awareness
- **PASS**: commit phase changes and move to next phase

### Final Summary

After all phases:
```
## Build Complete

Phases completed: <N>/<total>
Files modified: <count>
Test status: <all passing / issues>

### Phase Summary
1. Phase <name>: DONE — <summary>
2. Phase <name>: DONE — <summary>
[...]

### Changes Summary
- Modified files: <count>
- New tests: <count>
- Tests passing: <count>/<count>

### Next Steps
1. /lk-review — Full review of all changes (recommended)
2. /lk-ship — Commit and create PR
3. /compact — Free context before next steps

### Notes
- [Any warnings or items to watch]
- [Any phases that had issues]
```

### Post-Completion

Always suggest `/compact` — the build phase consumes significant context.

---

## Error Handling

**Plan not found**
- Check for recent plans in `docs/plans/`
- List available plans (sorted by date)
- Ask user to specify path

**Plan has TBDs**
- Reject plan immediately
- Ask user to run `/lk-plan` first to complete the plan
- Do not proceed with incomplete plan

**Implementation fails**
- Report error with context (what failed, where)
- Suggest: retry phase / skip to next phase / abort build
- If retry: re-invoke lk-implementer with error context

**Tests fail after implementation**
- Run debugging-method to diagnose
- If fixable: fix and re-test
- If not: report issue and ask user for guidance
- Do not proceed with failing tests (Iron Law 5)

**Review returns NEEDS REVISION**
- Present issues to user
- Ask: "Fix issues now? / Continue to next phase?"
- If fix: re-run implementation for this phase
- If continue: note issues and proceed

**User says FAIL at User Gate**
- Ask: "Fix issues now? / Skip phase? / Abort entire build?"
- If fix: address issues and retry phase
- If skip: note phase as SKIPPED, continue
- If abort: stop build, report completed phases

**User says CONDITIONAL PASS**
- Note issues in phase summary
- Proceed with awareness
- Flag issues in final summary
