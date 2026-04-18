# Dependency Graph Template

## How to Map Dependencies

### Internal Dependencies

Trace these connections within the codebase:

| Connection Type | How to Find | Example |
|----------------|-------------|---------|
| Direct imports | `import X from './Y'` or `require('./Y')` | Controller imports Service |
| Function calls | Function A calls Function B | `authService.validate()` called by controller |
| Shared types | Same interface/type used in multiple files | `User` interface imported by 3 modules |
| Event/message passing | Pub/sub, event emitters, message queues | `eventBus.emit('user.created')` |
| Database shared state | Same table/collection accessed by multiple services | `users` table read by auth and profile services |
| Configuration shared | Same config/env var used in multiple places | `DATABASE_URL` used by all services |

### External Dependencies

| Type | What to Note |
|------|-------------|
| npm/pip/go packages | Package name, version, what it's used for |
| External APIs | Base URL, auth method, rate limits if known |
| Database | Type (Postgres, MongoDB, etc.), ORM used |
| Cloud services | Service name, SDK used, config location |
| Third-party SDKs | SDK name, version, initialization pattern |

### Depth Rules

- **Level 1**: Target file itself — what it imports and what imports it
- **Level 2**: Direct dependencies of Level 1 files
- **Level 3**: Direct dependencies of Level 2 files (STOP here for Deep Research)

Do not trace beyond Level 3. Note deeper dependencies as "uses [X] via [Y] via [Z]" without opening those files.

---

## Output Format

### Text-Based Dependency Map

```
TARGET: src/auth/auth.controller.ts

LEVEL 1 (direct):
├── imports: src/auth/auth.service.ts, src/types/auth.types.ts, src/middleware/auth.middleware.ts
├── imported by: src/auth/auth.routes.ts
└── external: express, jsonwebtoken

LEVEL 2 (dependencies of Level 1):
├── auth.service.ts
│   ├── imports: prisma/client, bcrypt, src/utils/jwt.ts
│   └── imported by: src/auth/auth.controller.ts
├── auth.types.ts
│   ├── imports: (none)
│   └── imported by: auth.controller.ts, auth.service.ts, auth.middleware.ts
└── auth.middleware.ts
    ├── imports: jsonwebtoken, src/config/env.ts
    └── imported by: src/app.ts (global middleware)

LEVEL 3 (select):
└── prisma/client
    └── connects to: PostgreSQL (DATABASE_URL)
```

### External Dependencies Summary

```
PACKAGES:
- express@4.18.2 (HTTP framework)
- jsonwebtoken@9.0.0 (JWT generation/verification)
- bcrypt@5.1.0 (password hashing)
- @prisma/client@5.0.0 (ORM)

SERVICES:
- PostgreSQL database (via Prisma)

CONFIGURATION:
- DATABASE_URL (required)
- JWT_SECRET (required)
- JWT_EXPIRES_IN (optional, default "7d")
```

---

## Example — Filled Dependency Map

Scenario: Researching the authentication module of a Node.js/Express app.

```
TARGET: src/auth/auth.controller.ts

LEVEL 1 (direct):
├── imports:
│   ├── src/auth/auth.service.ts (core auth logic)
│   ├── src/types/auth.types.ts (LoginDTO, RegisterDTO, AuthResponse types)
│   ├── src/middleware/validate.ts (request validation middleware)
│   └── src/utils/logger.ts (structured logging)
├── imported by:
│   └── src/auth/auth.routes.ts (registers POST /login, POST /register)
└── external:
    ├── express (Request, Response, NextFunction)
    └── http-status-codes (StatusCodes enum)

LEVEL 2:
├── auth.service.ts
│   ├── imports: @prisma/client, bcrypt, src/utils/jwt.ts, src/config/env.ts
│   ├── calls: prisma.user.findUnique(), prisma.user.create(), bcrypt.compare(), jwt.sign()
│   └── exported by: (only used by auth.controller.ts)
├── validate.ts
│   ├── imports: express, joi (validation library)
│   └── used by: 5 other controllers (shared validation middleware)
├── auth.types.ts
│   ├── imports: (none — pure type definitions)
│   └── imported by: auth.controller.ts, auth.service.ts, auth.middleware.ts, __tests__/auth.test.ts
└── auth.routes.ts
    ├── imports: express.Router(), auth.controller.ts, validate.ts
    └── imported by: src/app.ts (mounts /api/auth routes)

LEVEL 3:
├── @prisma/client → PostgreSQL (DATABASE_URL)
├── src/utils/jwt.ts → jsonwebtoken package
└── src/config/env.ts → dotenv package, reads .env file

CROSS-PACKAGE IMPACT:
- auth.middleware.ts is applied globally in src/app.ts — changes affect ALL routes
- validate.ts is used by 5 controllers — changes to its interface cascade

EXTERNAL SUMMARY:
- Packages: express, jsonwebtoken, bcrypt, @prisma/client, joi, dotenv, http-status-codes
- Services: PostgreSQL (via Prisma ORM)
- Config: DATABASE_URL, JWT_SECRET, JWT_EXPIRES_IN
```
