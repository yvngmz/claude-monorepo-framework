---
name: lk-plan
description: "Orchestrate the full Research > Architecture pipeline. Delegates to lk-researcher (discovery, feasibility) then lk-architect (phased implementation plan). Mandatory validation gates ensure quality before proceeding. Outputs: saved plan in docs/plans/ ready for /lk-build execution."
argument-hint: "<feature-description>"
---

# /lk-plan — Research > Architecture Pipeline

Orchestrates the full research and planning workflow for a new feature or change.

## Instructions

Parse the user's feature description from `$ARGUMENTS`. If no arguments provided, ask the user what they want to plan.

### Phase 0: Context Load

1. **Read project context**
   - `CLAUDE.md` (if exists) — project-specific conventions
   - `package.json` or equivalent — dependencies, scripts, stack
   - Workspace config — `pnpm-workspace.yaml`, `turbo.json`, `nx.json`, `go.work`, etc.

2. **Detect stack**
   - Language/Framework (e.g., React/Next, Express, Go, Python)
   - Test runner (e.g., jest, vitest, pytest, go test)
   - Build tool (e.g., vite, webpack, make, cargo)

3. **Detect monorepo structure**
   - If workspace config exists: list all packages/apps
   - Identify which packages might be affected by the feature
   - Note cross-package dependency patterns

4. **Identify patterns** (for later use)
   - Naming conventions (files, functions, tests)
   - Test patterns (location, naming, framework)
   - Import/dependency patterns

### Phase 1: Research

Invoke the research agent:
```
Agent(subagent_type="lk-researcher", description="Research <feature>", prompt="Research task: <feature-description>

Project context:
- Stack: <detected language/framework>
- Test runner: <detected test runner>
- Monorepo: <yes/no + workspace config if applicable>
- Key patterns: <naming, structure, conventions discovered>

Follow your preloaded research-method and monorepo-navigation skills.

Required output format:
## Current State
[2-3 sentences: how the relevant area works now]

## Affected Files
- `path/to/file` — [what it does, why relevant]
[list each affected file]

## Dependencies
- Internal: [list modules/packages]
- External: [list libraries]

## Cross-Package Impact (if monorepo)
- Affected packages: [list]
- Consumer analysis: [who imports what we're changing]

## Risks
- High: [items that could break things]
- Medium: [items to watch]

## Feasibility
Score: [High/Medium/Low]
Reasoning: [why]

Keep it concise but complete. Focus on actionable information for planning.")
```

### Gate 1: Research Review (Mandatory)

Present the research findings in this format:

```
## Research Complete

### Scope
- Target: [what we're building]
- Affected packages: [list, if monorepo]
- Estimated complexity: [High/Medium/Low]

### Key Findings
- Current state: [summary]
- Affected files: [N files]
- Dependencies: [N internal, N external]

### Cross-Package Impact (if applicable)
- Affected packages: [list]
- Consumer analysis: [who imports what we're changing]

### Risks
- High: [items that could break things]
- Medium: [items to watch]

### Feasibility: [score]
[explanation]

### Gate Criteria
✓ Target scope identified
✓ Dependencies mapped
✓ Patterns documented
✓ Risks assessed
✓ Feasibility scored
```

Check against quality-gates.md "Research Complete" criteria.

Ask the user: **GO / NO-GO / CONDITIONAL**
- If NO-GO: stop and explain why
- If CONDITIONAL: note the conditions and proceed with awareness
- If GO: proceed to Phase 2

### Phase 2: Architecture

Invoke the planning agent:
```
Agent(subagent_type="lk-architect", description="Plan <feature>", prompt="Planning task: <feature-description>

Research findings:
<research_brief>

Project context:
- Stack: <language/framework>
- Monorepo: <yes/no + package list>
- Patterns: <key conventions discovered>

Follow your preloaded planning-discipline and monorepo-navigation skills.

CRITICAL REQUIREMENTS:
- Iron Law 1 compliance: No TBDs, no placeholders
- Each phase must have: clear goal, success criteria, exact files to modify
- If monorepo: Note cross-package impacts explicitly
- If breaking change: Include migration/deprecation strategy
- Test strategy: Specify what tests to write for each phase

Plan structure:
## Overview
[1-2 sentences summary]

## Phases
### Phase 1: [Name]
**Goal**: [what this phase achieves]
**Success criteria**: [how we know it's done]

#### Tasks
1. [Specific task] — file: `path/to/file`, action: [what to do]
2. [Specific task] — file: `path/to/file`, action: [what to do]

#### Tests
- [test to write] — verify [what]

#### Cross-package impact (if applicable)
- [package]: [what changes]

[Repeat for each phase]

## Verification
- [ ] All phases pass their success criteria
- [ ] All tests pass
- [ ] No files modified outside plan scope
- [ ] Code review passed

Return the complete plan in markdown format. NO TBDs ALLOWED.")
```

### Gate 2: Plan Review (Mandatory)

Present the plan to the user in this format:

```
## Plan Proposal

### Overview
[1-2 sentences summary]

### Phases: N
1. [Phase name] — [goal]
2. [Phase name] — [goal]
[... list all phases]

### Cross-Package Impact (if applicable)
- Affected packages: [list]
- Build/test order: [dependencies first, then consumers]

### Gate Criteria
✓ No TBDs or placeholders
✓ Each phase has clear goal and success criteria
✓ Each task specifies exact files and steps
✓ Cross-package impacts noted (if monorepo)
```

Check against quality-gates.md "Plan Approved" criteria:
- No TBDs or placeholders?
- Each phase has clear goal and success criteria?
- Each task specifies exact files and steps?
- User has explicitly approved?

If the user requests changes, iterate with the architect agent (max 3 iterations).

### Save Plan

Write the approved plan to: `docs/plans/YYYY-MM-DD-<slug>.md`

### Output

```
## Plan Approved

Location: docs/plans/YYYY-MM-DD-<slug>.md

Phases: N
Estimated complexity: High/Medium/Low
Cross-package impact: Yes/No

## Plan Summary
[1-2 sentences of what the plan does]

## Next Steps
1. /lk-build docs/plans/YYYY-MM-DD-<slug>.md — Execute implementation
2. /compact — Recommended before building (context at ~{current_pct}%)
3. /lk-review — Run after build for final quality gate

## Notes
- [Any warnings or items to watch]
- [Any dependencies on external work]
- [Any areas requiring user attention during build]
```

---

## Error Handling

**Research fails to find relevant files**
- Report: "Could not locate relevant files. Searched: [paths]"
- Ask user to provide file paths or clarify scope

**Research returns low feasibility**
- Present findings with feasibility score
- Ask: "Proceed with awareness? / Adjust scope? / Cancel?"

**Architect creates plan with TBDs**
- Reject plan automatically
- Re-invoke architect with feedback: "Plan contains TBDs. Replace all TBDs with specific tasks or remove."
- Max 3 iterations, then escalate to user

**User says NO-GO at Gate 1**
- Save research findings to `docs/research/YYYY-MM-DD-<slug>.md` for reference
- Ask: "Adjust scope? / Try different approach? / Cancel?"

**User says NO-GO at Gate 2**
- Keep research findings
- Ask architect to iterate with user feedback
- Max 3 iterations, then ask for manual intervention

**Monorepo detected but no cross-package impact noted**
- Flag: "⚠️ Monorepo detected. Verify cross-package impact assessment."
- Ask researcher to re-check consumer analysis

### Post-Completion

Always suggest the user runs `/compact` before starting `/lk-build`.
