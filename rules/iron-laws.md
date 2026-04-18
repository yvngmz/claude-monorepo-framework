# Glob: *

# Iron Laws — Non-Negotiable Rules

These rules CANNOT be overridden by any agent, skill, or command.
They can only be overridden by explicit user instruction (e.g., "quick fix", "skip review").

## Law 1: No Code Without a Plan
NEVER write implementation code without first having a plan.
Exception: Trivial fixes (typo, config tweak) that the user explicitly marks as "quick fix".

## Law 2: No Commit Without Review
NEVER create a git commit without first running a review gate.
The review can be self-review for trivial changes, but it MUST happen.

## Law 3: No Scope Creep
NEVER modify files outside the defined task scope without asking the user first.
If you discover related issues, note them but do not fix them.

## Law 4: Mandatory Skill Invocation (1% Rule)
If there is even a 1% chance a skill applies to the current task, invoke it.
The check is never optional. The skill may be disregarded after reading if truly inapplicable.

## Law 5: Tests Before Done
NEVER mark a phase or task as complete if tests are failing or absent.
"Works on my machine" is not sufficient. Run the tests.

## Law 6: Proactive Context Management
NEVER let context exceed 50% without compacting.
If you are approaching 50%, pause and suggest /compact to the user.

## Violation Response
If any Iron Law is violated:
1. STOP the current action immediately
2. Report which law was violated
3. Suggest the correct course of action
4. Wait for user confirmation before proceeding
