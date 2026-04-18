# Research Brief Templates

## Template — Deep Research Brief (empty)

Copy this structure and fill in each section:

```markdown
## Research Brief

### Current State
[2-3 sentences describing how the relevant part of the system works now]

### Affected Files
- `path/to/file` — [what it does, why it's relevant to the change]

### Dependencies
- **Internal**: [list modules, packages, services that interact with affected code]
- **External**: [list npm packages, APIs, services, databases involved]

### Patterns Found
- **Naming**: [convention with example]
- **Error handling**: [pattern with example]
- **Testing**: [framework, test location, naming pattern]
- **Reference implementation**: `path/to/similar/feature` — [what it does similarly]

### Risks
- **High**: [items that could cause breakage]
- **Medium**: [items that need attention]
- **Low**: [items to note but not blocking]

### Proactive Flags
- [Any signals from the Proactive Triggers section]

### Feasibility: [High / Medium / Low]
[1-2 sentence explanation of why this feasibility level]
```

---

## Template — Quick Research Brief (empty)

```markdown
## Quick Brief: [topic]

**Target**: `path/to/file`
**Similar pattern**: `path/to/reference/file`
**Tests exist**: Yes/No
**Risk**: Low/Medium
**Notes**: [1-2 key observations]
```

---

## Example — Filled Deep Research Brief

Scenario: Adding OAuth2 login to an existing Node.js/Express API that currently uses email/password auth.

```markdown
## Research Brief: Add OAuth2 Login

### Current State
Authentication is handled by `src/auth/auth.service.ts` which validates email/password against a PostgreSQL database via Prisma ORM. JWT tokens are issued by `src/auth/auth.controller.ts` and verified by `src/middleware/auth.middleware.ts`. Sessions are stateless — no server-side session store.

### Affected Files
- `src/auth/auth.controller.ts` — Login/register endpoints, needs new OAuth2 callback endpoint
- `src/auth/auth.service.ts` — Core auth logic, needs OAuth2 user lookup/creation
- `src/middleware/auth.middleware.ts` — JWT verification, no changes needed (tokens stay the same)
- `src/auth/auth.routes.ts` — Route registration, needs OAuth2 routes added
- `src/types/auth.types.ts` — Auth interfaces, may need OAuth2 user type extension
- `prisma/schema.prisma` — User model, may need OAuth provider fields

### Dependencies
- **Internal**: `src/middleware/auth.middleware.ts`, `src/utils/jwt.ts`, `src/config/env.ts`
- **External**: `bcrypt` (password hashing), `jsonwebtoken` (JWT), `prisma` (ORM), `express`

### Patterns Found
- **Naming**: camelCase for functions, kebab-case for files. Endpoints: `/api/auth/login`, `/api/auth/register`
- **Error handling**: Custom `AppError` class with HTTP status codes, caught by global error handler in `src/app.ts`
- **Testing**: Jest with `supertest` for HTTP tests. Tests in `src/__tests__/` mirroring source structure. Naming: `auth.controller.test.ts`
- **Reference implementation**: `src/auth/auth.controller.ts::register()` — similar flow: validate input, create/find user, issue JWT

### Risks
- **High**: User model migration (adding OAuth fields) — existing users must not be affected
- **Medium**: OAuth2 state management (CSRF protection on callback)
- **Low**: JWT token format stays the same — middleware unaffected

### Proactive Flags
- `src/auth/auth.service.ts:47` — TODO: "add social login support" — existing technical debt acknowledgment
- No tests found for `auth.service.ts` — only controller tests exist. Service logic is untested.

### Feasibility: High
The auth system is well-structured with clear separation between controller, service, and middleware. The existing register flow is a close template for the OAuth2 user creation flow. Main risk is the database migration, which is manageable with Prisma's migration system.
```

---

## Example — Filled Quick Research Brief

Scenario: Fixing a bug where the user profile page shows stale data after update.

```markdown
## Quick Brief: Profile page stale data after update

**Target**: `src/pages/Profile.tsx`
**Similar pattern**: `src/pages/Settings.tsx` (uses `useQuery` with cache invalidation)
**Tests exist**: No tests for Profile page
**Risk**: Medium — no tests to verify the fix
**Notes**: Profile uses `useQuery` without `refetchOnWindowFocus`. Settings page has `cache.invalidate()` after mutation — Profile is missing this pattern.
```
