# Pre-Compact Save Templates

> **Note**: These templates show what to save to a file BEFORE compacting. After compaction, re-read the file to restore context. Adapt the structure to your task.

---

## Research Phase — Save Before Compact

Save when: Research is complete and you're about to move to planning.

```markdown
## Research Summary: [Feature Name]

### Task
[What the user asked to research]

### Current State
[2-3 sentences: how the relevant part works now]

### Affected Files
- `path/to/file` — [what it does, why relevant]

### Key Patterns Found
- Naming: [convention with example]
- Error handling: [pattern]
- Testing: [framework, test location, naming]
- Reference implementation: `path/to/file` — [similar feature]

### Dependencies
- Internal: [list]
- External: [list]

### Risks
- High: [items]
- Medium: [items]

### Feasibility: [High/Medium/Low]
[Explanation]
```

### Filled Example

```markdown
## Research Summary: Add OAuth2 Login

### Task
Add Google and GitHub OAuth2 login to the existing email/password auth system.

### Current State
Auth handled by `src/auth/auth.service.ts` via Prisma ORM against PostgreSQL.
JWT tokens issued by controller, verified by middleware. Stateless sessions.

### Affected Files
- `src/auth/auth.controller.ts` — login/register endpoints, needs OAuth callback
- `src/auth/auth.service.ts` — core logic, needs OAuth user lookup
- `src/middleware/auth.middleware.ts` — JWT verification, no changes needed
- `prisma/schema.prisma` — User model, may need OAuth fields

### Key Patterns Found
- Naming: camelCase functions, kebab-case files, endpoints `/api/auth/*`
- Error handling: Custom `AppError` with HTTP status codes
- Testing: Jest + supertest, tests in `src/__tests__/`, naming `*.test.ts`
- Reference implementation: `src/auth/auth.controller.ts::register()` — similar flow

### Dependencies
- Internal: auth.middleware, jwt utils, config/env
- External: bcrypt, jsonwebtoken, @prisma/client, express

### Risks
- High: User model migration (adding OAuth fields)
- Medium: OAuth2 state/CSRF management

### Feasibility: High
Well-structured auth system. Register flow is close template for OAuth user creation.
```

---

## Build Phase — Save Before Compact

Save when: Mid-build, about to compact between phases.

```markdown
## Build Progress: [Feature Name]

### Plan Location
`docs/plans/YYYY-MM-DD-<slug>.md`

### Current Phase
Phase [N] of [Total]: [Phase Name]

### Completed Phases
- Phase 1: [Name] — DONE. [1-line summary]
- Phase 2: [Name] — DONE. [1-line summary]

### Current Phase Progress
- [x] Step 1: [description] — done
- [x] Step 2: [description] — done
- [ ] Step 3: [description] — next
- [ ] Step 4: [description]

### Files Modified So Far
- `path/to/file` — [what was changed]
- `path/to/file` — [what was changed]

### Test Status
- [test name]: PASS
- [test name]: PASS

### Open Issues
- [Any blockers or concerns discovered during implementation]
```

---

## Review/Ship Phase — Save Before Compact

Review and ship phases are usually short enough to not need saving. But if the review found issues and you need to compact before fixing them:

```markdown
## Review Status: [Feature Name]

### Verdict
[APPROVED / APPROVED WITH SUGGESTIONS / NEEDS REVISION]

### Blockers (must fix)
- `file:line` — [issue]

### High Priority (should fix)
- `file:line` — [issue]

### What to Do Next
[Specific next action: fix blockers, re-run review, or proceed to ship]
```

---

## General Emergency Save

When context is full and you don't have time for a structured template:

```markdown
## Context Dump — [Date]

### What I'm Doing
[1-2 sentences]

### Where I Am
[Phase, step, file being edited]

### What's Left
[Remaining steps or tasks]

### Important Context
[Any decisions, patterns, or findings that would be hard to re-derive]
```

Write this to any temp file (e.g., `docs/context-dump.md`), compact, then re-read.
