# Agent Delegation Guide

> **Note**: Agents get a fresh context window but no conversation history. They only see what you send them in the prompt. Design delegation prompts accordingly.

---

## When to Delegate vs When to Do It Yourself

### Delegate When

| Signal | Why delegate |
|--------|-------------|
| Task involves reading 10+ files | Agent gets fresh context — no accumulated bloat |
| Task is isolated (doesn't need user interaction) | Agent can execute autonomously |
| Main conversation is already at 40%+ context | Delegating preserves main context for orchestration |
| Task requires deep focus (research, review) | Agent has full context budget for the task |
| The task output is a report or artifact | Agent produces it, you summarize to user |

### Keep in Main Conversation When

| Signal | Why keep |
|--------|---------|
| Task requires user decisions mid-execution | Agents can't ask the user questions |
| Task is orchestration (deciding what to do next) | Requires full conversation context |
| Task spans multiple phases | Agents are isolated, can't see across phases |
| Task is a quick 1-2 step action | Agent overhead isn't worth it |
| User is actively participating | Breaking flow with delegation is jarring |

---

## Agent Capabilities and Limitations

### lk-researcher

**Model**: sonnet | **Max turns**: 15 | **Permission mode**: default

| Can do | Cannot do |
|--------|-----------|
| Read and explore files | Modify files (read-only) |
| Search with Grep and Glob | Commit or push |
| Run bash commands (non-destructive) | See conversation history |
| Search the web | Ask the user questions |
| Spawn sub-agents for parallel research | Access files outside its scope |

**Best for**: Codebase exploration before planning, feasibility assessment, dependency mapping.

**Prompt tips**: Give specific files or keywords to search. Tell it what output format you want (research brief). Set boundaries (max files to read).

### lk-architect

**Model**: sonnet | **Max turns**: 20 | **Permission mode**: default

| Can do | Cannot do |
|--------|-----------|
| Read files | Execute code or run tests |
| Write plan files | See conversation history |
| Search codebase | Implement changes |
| Spawn sub-agents | Access files outside its scope |

**Best for**: Creating implementation plans from research findings.

**Prompt tips**: Pass research findings in the prompt. Specify the plan format. Note constraints and scope boundaries.

### lk-implementer

**Model**: inherit | **Max turns**: 20 | **Permission mode**: acceptEdits

| Can do | Cannot do |
|--------|-----------|
| Read, write, and edit files | See conversation history |
| Run bash commands (tests, builds) | Ask the user questions |
| Spawn sub-agents for subtasks | Access files outside plan scope |
| Follow preloaded skills | Change the plan |

**Best for**: Executing a plan phase — writing code, tests, running verification.

**Prompt tips**: Include the full plan phase content. List affected files. Specify test requirements. Tell it to follow its preloaded skills.

### lk-reviewer

**Model**: opus | **Max turns**: 10 | **Permission mode**: default

| Can do | Cannot do |
|--------|-----------|
| Read files | Modify files |
| Run bash commands (tests, git diff) | See conversation history |
| Search codebase | Fix the code it's reviewing |

**Best for**: Independent code review with fresh eyes. Opus model provides deeper analysis.

**Prompt tips**: Include the git diff output or list of changed files. Reference the plan if one exists. Ask for structured verdict.

### lk-shipper

**Model**: haiku | **Max turns**: 10 | **Permission mode**: acceptEdits

| Can do | Cannot do |
|--------|-----------|
| Read, write, edit files | See conversation history |
| Run git commands | Handle complex merge conflicts |
| Create PRs with gh CLI | Push without user confirmation |

**Best for**: Mechanical git operations — staging, committing, branching, PR creation.

**Prompt tips**: List exact files to stage. Provide commit message. Specify branch name.

### lk-debugger

**Model**: sonnet | **Max turns**: 15 | **Permission mode**: default

| Can do | Cannot do |
|--------|-----------|
| Read and explore files | Modify files (unless --fix flag) |
| Run bash commands (tests, logs) | See conversation history |
| Search codebase | Ask the user questions |
| Follow debugging-method skill | Scope creep (fix unrelated issues) |

**Best for**: Reproducing failures, isolating root causes, applying minimal fixes.

**Prompt tips**: Provide the full error output, failing command, and reproduction steps. Tell it which phase to start from.

---

## Delegation Anti-Patterns

### Don't send too much context

Agents already have a full context window. Don't dump your entire conversation history into the prompt. Send only what's needed for the specific task.

**Bad**: "Here's everything we discussed so far: [500 lines of conversation]"

**Good**: "Implement Phase 2 of the plan. Plan phase: [phase content]. Discovery context: [key findings]. Follow your preloaded skills."

### Don't expect agents to coordinate

Agents can't talk to each other. If two agents need to coordinate, you (the main conversation) must mediate.

**Pattern**: Researcher produces findings → you review → you pass findings to Architect → Architect produces plan → you review → you pass plan to Implementer.

### Don't delegate and forget

Always check the agent's output before proceeding. Agents can produce incomplete or incorrect results. Read their report, verify key claims, then decide next steps.

### Don't delegate user-facing decisions

Agents can't ask the user questions. If a task requires user input ("Which approach do you prefer?"), handle it in the main conversation.

---

## Prompt Template for Delegation

```markdown
Agent: [lk-researcher / lk-architect / lk-implementer / lk-reviewer / lk-shipper / lk-debugger]

Task: [what the agent should do]

Context:
- [relevant findings, constraints, or requirements]

Output format:
[what you expect back — research brief, plan, implementation report, review, etc.]

Constraints:
- [what NOT to do]
- [scope boundaries]
- [any specific instructions]
```
