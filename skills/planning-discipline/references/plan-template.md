# Plan Templates

## Template — Empty Plan

```markdown
# Plan: [Feature Name]

## Goal
[One sentence describing the outcome]

## Architecture Decisions
- [Decision]: [Rationale]

## Scope
- In scope: [what this plan covers]
- Out of scope: [what is explicitly excluded]

---

## Phase 1: [Name]

**Goal**: [What this phase achieves]

**Files**:
- `path/to/file` — [create/modify]: [what changes]

**Steps**:
1. [Exact step with file, function, and expected outcome]
2. [...]

**Tests**:
- [Test file]: [what to test]

**Verification**: [Command or check to confirm this phase works]

---

## Phase 2: [Name]

**Goal**: [What this phase achieves]

**Files**:
- `path/to/file` — [create/modify]: [what changes]

**Steps**:
1. [...]
2. [...]

**Tests**:
- [Test file]: [what to test]

**Verification**: [Command or check]

---

## Phase 3: [Name]

(Same structure)
```

---

## Example — Good Plan

> **Note**: The scenario below (email notifications) is arbitrary. This example illustrates the FORMAT of a well-written plan — level of detail, specificity of tasks, verification steps. Adapt the content to the actual feature being planned.

Scenario: Adding email notifications when a user registers.

```markdown
# Plan: Registration Email Notification

## Goal
Send a welcome email to users after they successfully register.

## Architecture Decisions
- Use existing `src/services/email.service.ts` for sending — avoids creating a new email infrastructure
- Send asynchronously via event emission — registration response is not delayed by email delivery
- Store notification status in database — enables retry on failure and tracking

## Scope
- In scope: Welcome email on registration, email template, retry on failure
- Out of scope: Email preferences/unsubscribe, other notification types, email queue system

---

## Phase 1: Event Infrastructure

**Goal**: Set up the event emission and listener infrastructure for user registration events.

**Files**:
- `src/events/user.events.ts` — create: define `USER_REGISTERED` event type and payload interface
- `src/events/index.ts` — modify: export the new event module
- `src/auth/auth.service.ts` — modify: emit `USER_REGISTERED` event after successful user creation

**Steps**:
1. Create `src/events/user.events.ts`. Define `USER_REGISTERED = 'user.registered'` constant and `UserRegisteredPayload` interface with fields: `userId: string`, `email: string`, `name: string`
2. Add export to `src/events/index.ts`: `export { USER_REGISTERED, UserRegisteredPayload } from './user.events'`
3. In `src/auth/auth.service.ts`, import `eventBus` from `src/events/event-bus.ts` (already exists). After line 34 (`return user`), add `eventBus.emit(USER_REGISTERED, { userId: user.id, email: user.email, name: user.name })`

**Tests**:
- `src/__tests__/events/user.events.test.ts`: Test that event is emitted with correct payload when user registers

**Verification**: Run `npm test` — existing auth tests pass. New event test passes. Verify event fires by adding a temporary `console.log` listener.

---

## Phase 2: Email Notification Handler

**Goal**: Create the notification handler that listens for registration events and sends welcome emails.

**Files**:
- `src/notifications/notification.handler.ts` — create: listener for `USER_REGISTERED` event
- `src/notifications/notification.service.ts` — create: business logic for sending and tracking notifications
- `src/services/email.service.ts` — modify: add `sendWelcomeEmail()` method using existing `sendEmail()` infrastructure

**Steps**:
1. In `src/services/email.service.ts`, add `sendWelcomeEmail(to: string, name: string)` method. Use the existing `sendEmail()` method with template `'welcome'`, subject `'Welcome to [App Name]'`, and payload `{ name }`
2. Create `src/notifications/notification.service.ts`. Method `sendRegistrationNotification(payload: UserRegisteredPayload)`: calls `emailService.sendWelcomeEmail(payload.email, payload.name)`, then stores notification record in DB via Prisma
3. Create `src/notifications/notification.handler.ts`. Register listener on `eventBus.on(USER_REGISTERED, notificationService.sendRegistrationNotification)`. Add error handling: log failures but don't throw (event handler must not crash the process)
4. Register the handler in `src/app.ts` at startup: import and call `notificationHandler.register()` after existing handler registrations

**Tests**:
- `src/__tests__/notifications/notification.service.test.ts`: Test `sendRegistrationNotification` — verify email service is called with correct args, verify DB record created
- `src/__tests__/notifications/notification.handler.test.ts`: Test handler registers listener, test error doesn't propagate

**Verification**: Run `npm test` — all tests pass. Manual check: register a user, verify email service receives the welcome email call (check logs).

---

## Phase 3: Email Template and Polish

**Goal**: Create the actual email template and add retry logic for failed notifications.

**Files**:
- `src/templates/emails/welcome.html` — create: HTML email template
- `src/notifications/notification.service.ts` — modify: add retry logic (max 3 attempts with exponential backoff)
- `src/notifications/notification.handler.ts` — modify: add logging for success/failure

**Steps**:
1. Create `src/templates/emails/welcome.html`. Use existing template structure from `src/templates/emails/reset-password.html` as reference. Include: greeting with `{{name}}`, brief welcome message, link to getting started guide
2. In `notification.service.ts`, wrap the email send in a retry loop: max 3 attempts, delay 1s/2s/4s. On final failure, mark notification record as `FAILED` in DB with error message
3. Add structured logging: `logger.info('Welcome email sent', { userId, email })` on success, `logger.error('Welcome email failed after retries', { userId, error })` on final failure

**Tests**:
- Update `notification.service.test.ts`: Test retry behavior — mock email service to fail twice then succeed, verify 3 attempts made. Test final failure marks record as FAILED

**Verification**: Run `npm test` — all tests pass. Manual check: register user, verify welcome email is received. Check logs for structured logging output.
```

---

## Counter-Example — Bad Plan

> **Note**: This illustrates FORMAT violations to avoid. The specific content is irrelevant — focus on why each line is badly written.

This is what a bad plan looks like. Do NOT write plans like this.

```markdown
# Plan: Add email notifications

## Goal
Send emails to users

## Phase 1: Backend
- Set up email stuff
- Add email functionality
- TBD: figure out which email service to use

## Phase 2: Frontend
- Add notification UI
- Similar to Phase 1 but for the frontend

## Phase 3: Testing
- Write tests for everything
```

**Why this is bad**:
| Problem | Which rule it violates |
|---------|----------------------|
| "Set up email stuff" | Vague step — no file, no function, no outcome |
| "TBD: figure out which email service" | TBD — research should happen before planning |
| "Add email functionality" | Placeholder — no specifics on what, where, how |
| "Similar to Phase 1 but for frontend" | "Similar to" reference — each task must be self-contained |
| "Write tests for everything" | Vague — which tests? which files? what scenarios? |
| "Phase 2: Frontend" | No connection to the research — scope unclear |
| No file paths specified | EVERY file must be specified |
| No verification steps | Every phase needs verification |
| No architecture decisions | No rationale for any choices |
| Mixed backend + frontend in separate phases without dependency analysis | Breakdown method unclear |
