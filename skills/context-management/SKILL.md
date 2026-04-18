---
name: context-management
description: "Context window management for Claude Code sessions. Covers context hierarchy (what to keep vs drop), pre-compact save protocol, agent delegation strategy, and post-compact recovery. Use when: context approaches 50%, between pipeline phases, before large file reads, when switching tasks. Iron Law 6 requires proactive compact at 50%."
user-invocable: true
---

# Context Management

**Tier:** FLEXIBLE
**Category:** Process

Strategies for managing the context window effectively. The context window is Claude's working memory — when it fills up, information is lost. This skill teaches how to preserve what matters and discard what doesn't.

Iron Law 6: NEVER let context exceed 50% without compacting.

---

## When This Skill Activates

- Context approaches 50% (check with `/cost` or monitor conversation length)
- Between pipeline phases (research done, plan done, phase done)
- Before reading large files that may not be needed
- After debugging is resolved (debug context is dead weight)
- When switching to a different task or topic
- When you catch yourself re-reading files you already processed

---

## How Context Works in Claude Code

### The Lifecycle

1. **Conversation starts** — context is empty
2. **Messages accumulate** — user messages, tool results, file contents
3. **Auto-compaction triggers at 50%** — conversation is summarized
4. **After compaction** — summary replaces detailed history
5. **Skills are re-attached** — first 5,000 tokens of each active skill survive
6. **Total skill budget** — 25,000 tokens shared across all re-attached skills
7. **Most recent skills win** — older skills can be dropped entirely

### What Survives Compaction

| What | Survives? | Why |
|------|-----------|-----|
| CLAUDE.md files | Yes — always reloaded | External to conversation |
| Plan files in `docs/plans/` | Yes — they're files | External to conversation |
| Active skill content | Partially — first 5,000 tokens each | Re-attached after summary |
| Conversation summary | Yes — replaces full history | The whole point of compaction |
| Detailed file contents | No — summarized or dropped | Too large to preserve |
| Exact error messages | No — lost in summary | Must be re-captured if still needed |
| Intermediate exploration | No — lost in summary | Already served its purpose |

### Critical Implication

**Files are your external memory.** Anything important must be saved to a file before compaction. The conversation is temporary. Files are permanent.

---

## Context Hierarchy

Not all context has equal value. When context is tight, prioritize retention in this order:

### Tier 1: Essential (never drop)

- The current task description and goal
- The active plan (if in build phase)
- Files currently being modified
- Active skill instructions
- The user's explicit instructions and constraints

### Tier 2: Useful (keep if possible)

- Research brief (key findings, affected files, risks)
- Pattern discoveries (naming conventions, test patterns)
- Test results (which pass, which fail)
- Architecture decisions made so far

### Tier 3: Droppable (safe to lose)

- File contents that have already been processed and acted on
- Exploration logs (files read during research, already analyzed)
- Debug context after the bug is resolved
- Intermediate calculations or transformations
- Duplicate or redundant information
- Large file contents that can be re-read if needed

### Decision Rule

When deciding whether to keep something in context: **Can I re-derive this information?** If yes (re-read the file, re-run the test), it's droppable. If no (a decision was made, a risk was identified), save it to a file.

---

## When to Compact

### Mandatory Triggers

- Context reaches 50% — Iron Law 6, no exceptions
- Between major pipeline phases (research → plan, plan → build, build → review)

### Recommended Triggers

- After receiving large file contents that are no longer actively needed
- After debugging is resolved (the debug context is dead weight)
- Before starting a new type of task (switching from research to coding)
- When you notice yourself re-asking questions that were already answered
- When the conversation feels "heavy" — responses getting slower or less focused

### When NOT to Compact

- In the middle of an active debugging session (you'll lose the error context)
- Mid-implementation of a plan phase (you'll lose file state)
- When the user is about to make a decision (you'll lose the options presented)

---

## Pre-Compact Save Protocol

Before any compaction (whether automatic or manual), save essential context to files.

### What to Save

1. **Current task state** — what you're doing, where you are in the pipeline
2. **Key decisions made** — architecture choices, pattern selections
3. **Progress tracking** — what's done, what's remaining
4. **Important findings** — risks, patterns, test results

### Where to Save

| Content | Save to |
|---------|---------|
| Plan | Already in `docs/plans/` — nothing to do |
| Research brief | `docs/research/YYYY-MM-DD-<slug>.md` |
| Build progress | Summary comment in the plan file |
| Review results | In the conversation is fine — reviews are terminal |
| General state | A summary file or the plan file |

### Templates

For specific save templates by pipeline phase, see [pre-compact-templates.md](pre-compact-templates.md).

---

## Post-Compact Recovery

After compaction, you have a summary but lost detail. Recover what you need:

### Step 1: Re-read the plan

If in build phase, read the plan file. It has everything you need to continue.

### Step 2: Re-read active files

If you were modifying files, re-read the current state of those files. Don't rely on pre-compact memory of what they contained.

### Step 3: Re-invoke critical skills

If you were mid-task and a skill was active, re-invoke it. The skill content may have been truncated during compaction.

### Step 4: Verify task continuity

Confirm with yourself: "What was I doing? Where was I? What's next?" If you can't answer, ask the user.

---

## Agent Delegation Strategy

Agents get a fresh context window — they don't inherit conversation bloat. Use them strategically to keep the main conversation lean.

### When to Delegate

| Situation | Delegate to | Why |
|-----------|------------|-----|
| Heavy codebase exploration | lk-researcher | Fresh context for deep reading |
| Plan creation from research | lk-architect | Focused planning without noise |
| Phase implementation | lk-implementer | Isolated execution, plan as input |
| Code review | lk-reviewer | Fresh eyes, no bias from writing the code |
| Git/PR operations | lk-shipper | Lightweight, mechanical task |
| Debugging failures | lk-debugger | RIGID protocol, analytical depth |

### When NOT to Delegate

- **User interaction** — the main conversation handles this
- **Orchestration** — deciding what to do next is the main conversation's job
- **Context that spans multiple phases** — agents don't see each other's work

### Trade-offs

| Aspect | Main Conversation | Agent |
|--------|------------------|-------|
| Context | Shared, accumulates | Fresh, isolated |
| User visibility | User sees everything | User sees summary |
| Continuity | Maintains full history | No history |
| Tool access | All tools | Configured subset |
| Best for | Orchestration, decisions | Execution, research, review |

For the complete delegation guide with per-agent capabilities, see [agent-delegation-guide.md](agent-delegation-guide.md).

---

## Anti-Patterns

| Anti-Pattern | Problem | Fix |
|-------------|---------|-----|
| Storing large file contents in memory | Wastes context on static data | Re-read files when needed |
| Doing everything in one session | Context fills, quality drops | Break into phases, compact between |
| Not using agents for isolated subtasks | Main conversation bloats | Delegate to specialized agents |
| Keeping debugging context after fix | Dead weight in context | Compact after bug is resolved |
| Not saving before compact | Information lost permanently | Use pre-compact save protocol |
| Re-reading the same file multiple times | Each read consumes context | Save key findings, don't re-read |

---

## Proactive Triggers

| Signal | What to Flag |
|--------|-------------|
| Context feels "heavy" | "Approaching 50% — suggest /compact" |
| Large file just read and processed | "File content can be dropped — key points extracted" |
| Debugging just resolved | "Debug context is dead weight — compact recommended" |
| About to read a large file | "Consider: is the full file needed, or just specific sections?" |
| Multiple agents completed | "Agent results should be summarized — full outputs waste context" |
