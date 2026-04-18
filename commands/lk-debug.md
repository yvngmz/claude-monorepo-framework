---
name: lk-debug
description: "Orchestrate structured debugging using RIGID 4-phase protocol. Delegates to lk-debugger for investigation. Use when: tests fail, bugs appear, unexpected behavior, CI vs local discrepancy. Outputs: diagnostic report with root cause, fix applied, and verification status."
argument-hint: "<description> [--fix]"
---

# /lk-debug — Structured Debugging

Orchestrates the RIGID 4-phase debugging protocol to systematically diagnose and resolve failures.

## Instructions

Parse the bug description from `$ARGUMENTS`. If no arguments provided, ask the user to describe the issue.

Optional: `--fix` flag allows lk-debugger to apply fixes. Without this flag, debugging is diagnostic only.

### Phase 0: Context Collection

1. **Collect error information**
   - Full error message (copy from CI, test output, or application)
   - Stack trace with full frames
   - Failing command or test
   - When it started failing (after what change?)

2. **Gather environment context**
   - Local vs CI (if applicable)
   - Language/framework versions
   - Recent changes (git log if relevant)

3. **Confirm investigation scope**
   - Show summary to user
   - Ask: "Proceed with debugging investigation?"

### Phase Loop (4 RIGID phases)

For each phase, invoke lk-debugger with the current context:

#### Phase 1: Reproduce
```
Agent(subagent_type="lk-debugger", description="Phase 1: Reproduce <issue>", prompt="Phase 1: Reproduce

Issue: <bug description>
Context:
- Error message: <full error output>
- Stack trace: <relevant frames>
- Failing command: <command>
- Environment: <local/CI, versions, etc.>

Follow debugging-method skill Phase 1 instructions.
Run the failing command, capture full output, confirm consistency.

Return: Reproduction status (consistent/intermittent/unable) with evidence.")
```

#### Phase 2: Isolate
```
Agent(subagent_type="lk-debugger", description="Phase 2: Isolate <issue>", prompt="Phase 2: Isolate

Issue: <bug description>
Reproduction status: <from Phase 1>

Follow debugging-method skill Phase 2 instructions.
Locate failure point, check code/config/env, use binary search if needed.

Return: Isolation findings (file/function, code/config/env, minimal reproduction).")
```

#### Phase 3: Hypothesize
```
Agent(subagent_type="lk-debugger", description="Phase 3: Hypothesize <issue>", prompt="Phase 3: Hypothesize

Issue: <bug description>
Isolation findings: <from Phase 2>

Follow debugging-method skill Phase 3 instructions.
Form ONE specific testable hypothesis with evidence.

Return: Hypothesis statement in format: 'I believe the issue is [X] because [evidence]'")
```

#### Phase 4: Verify
```
Agent(subagent_type="lk-debugger", description="Phase 4: Verify <issue>", prompt="Phase 4: Verify

Issue: <bug description>
Hypothesis: <from Phase 3>

Fix mode: <diagnostic-only if --fix flag NOT present, else fix-enabled>

Follow debugging-method skill Phase 4 instructions.
<if fix_enabled>Apply minimal fix and verify. If fix doesn't work, return to Phase 3.</if fix_enabled>
<if diagnostic_only>Identify what fix would be needed, do NOT apply it.</if diagnostic_only>

Return: Verification results with test status.")
```

### Gate: Fix Verification

Present the diagnostic report to the user in this format:

```
## Diagnostic Complete

### Issue Summary
<brief description>

### Root Cause
<specific root cause>

### Hypothesis
"I believe the issue is [X] because [evidence]"

### Fix Applied <if fix applied>
- `path/to/file` — [change made]
- [Explanation]

### Verification
- Failing test: <status>
- Related tests: <status>
- Regressions: <status>

### Status
✓ RESOLVED / ⚠️ NEEDS_MORE_WORK

### Next Steps
<what should happen next>
```

Ask the user: **APPROVED** (fix works) / **NEEDS MORE WORK** (continue debugging) / **ESCALATE** (manual intervention needed).

---

## Output

```
## Debug Complete

Issue: <description>
Root cause: <identified cause>
Status: RESOLVED / PARTIALLY RESOLVED / BLOCKED

### Fix Applied
- Files modified: <count>
- Tests fixed: <count>

### Next Steps
1. <action if applicable>
2. /lk-review (if changes were made)
3. Return to previous work
```

---

## Error Handling

**Cannot reproduce:**
- Report: "Unable to reproduce failure consistently"
- Suggest: Check environment differences, add more logging, provide more reproduction steps
- Ask: "Continue with investigation? / Gather more info?"

**Multiple hypotheses fail:**
- Stop trying new fixes
- Report: "Multiple hypotheses refuted — deeper investigation needed"
- Suggest: Re-isolate from scratch, check for race conditions
- Ask: "Escalate? / Try different approach?"

**Fix introduces regression:**
- Report: "Fix applied but caused new failure"
- Suggest: Revert fix, form new hypothesis
- Ask: "Revert and retry? / Continue investigating?"

**Fix flag NOT present but root cause found:**
- Present diagnostic with identified fix
- Ask: "Apply this fix? / Report diagnostic only?"
- If user approves: re-invoke lk-debugger with `--fix` flag to apply

---

## Integration with Workflow

The `/lk-debug` command integrates at any point:

```
/lk-plan > /lk-build > /lk-review > /lk-ship
               ↕
          /lk-debug (any phase)
```

Common entry points:
- **During /lk-build**: Test fails → "Run `/lk-debug` to investigate"
- **After /lk-review**: Issue found → "Run `/lk-debug` to diagnose"
- **Standalone**: Bug appears → "Run `/lk-debug 'my bug description'"
