# Glob: *

# Quality Gates — Phase Transition Criteria

## Gate: Research Complete
- [ ] Target scope identified (files, packages, modules)
- [ ] Dependencies mapped (internal and external)
- [ ] Existing patterns and conventions documented
- [ ] Risks identified with severity (High/Medium/Low)
- [ ] Feasibility assessed (High/Medium/Low)

## Gate: Plan Approved
- [ ] No TBDs or placeholders in plan
- [ ] Each phase has a clear goal and success criteria
- [ ] Each task specifies exact files and steps
- [ ] Plan reviewed against research findings
- [ ] User has explicitly approved the plan

## Gate: Phase Complete (per implementation phase)
- [ ] All planned tasks for this phase completed
- [ ] Tests written and passing
- [ ] Lint/build passes
- [ ] No files modified outside plan scope
- [ ] Code review completed (no blockers)

## Gate: Review Passed
- [ ] Iron Law compliance verified (all 6 laws)
- [ ] No blocker issues in code review
- [ ] Tests pass in clean environment
- [ ] No regressions in existing functionality

## Gate: Ship Ready
- [ ] All quality gates passed
- [ ] Branch properly named (feat/fix/chore)
- [ ] Commits are atomic with descriptive messages
- [ ] PR description complete
- [ ] Deploy checklist verified
