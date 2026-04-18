---
name: deploy-checklist
description: "Pre-deploy and post-deploy verification by change type. Covers blast radius assessment, type-specific checks, rollback planning, and post-deploy verification. Use when: preparing to deploy, creating a PR for merge, pushing to production, running /lk-ship. Does NOT apply to: code review (use review-checklist), git operations (use git-discipline)."
user-invocable: true
---

# Deploy Checklist

**Tier:** FLEXIBLE
**Category:** Verification

Pre-deploy and post-deploy verification to catch issues before they reach production. Deploying is the highest-risk operation — a bug in code affects one user session, a broken deploy affects everyone.

---

## When This Skill Activates

- Preparing to push code or create a PR
- Running `/lk-ship` or any deploy workflow
- Reviewing deployment readiness after code review
- Any time code is about to leave the local environment

---

## Step 1: Detect Deploy Type

| Deploy Type | Signals | Risk Level |
|-------------|---------|-----------|
| **Config change** | Env vars, feature flags, settings files | Medium — affects behavior without code change |
| **Frontend change** | CSS, HTML, UI components, static assets | Low — usually reversible, no data impact |
| **API change** | New/modified endpoints, request/response format | Medium-High — consumers depend on contracts |
| **DB migration** | Schema changes, data migrations, seed data | High — data changes are hard to reverse |
| **Backend logic** | Business rules, calculations, processing | Medium — depends on what the logic controls |
| **Dependency update** | Package version changes | Medium — may introduce subtle breakage |
| **Hotfix** | Urgent targeted fix, skipping normal flow | High — urgency increases error risk |

If unsure, default to the higher risk level.

---

## Step 2: Assess Blast Radius

Before running any checks, understand what's at stake:

| Question | Answer |
|----------|--------|
| How many users are affected? | All / Subset / Internal only |
| Is there a data component? | Yes — data changes persist / No — only code |
| Are there downstream consumers? | Yes — other services/APIs depend on this / No |
| Can it be reverted quickly? | Yes — redeploy previous version / No — migration needed |
| What's the worst case if it fails? | Downtime / Data corruption / Degraded experience / Cosmetic only |

This assessment determines how strict the pre-deploy checks should be. High blast radius = verify everything twice.

---

## Step 3: Pre-Deploy Checks

### Universal Checks (apply to ALL deploys)

- [ ] All tests pass (unit + integration)
- [ ] Build succeeds without errors or warnings
- [ ] Lint passes with no errors
- [ ] Code review completed and approved
- [ ] No debug code in the diff (console.log, print, breakpoints)
- [ ] No secrets in the diff (.env, credentials, API keys)
- [ ] Branch is up to date with target branch (no merge conflicts)

### Config Changes

- [ ] New environment variables documented and set in target environment
- [ ] Feature flags have a default value for the off state
- [ ] Config change is backward-compatible (old code works with new config)
- [ ] Rollback plan: revert the config change

### API Changes

- [ ] New endpoints have auth middleware
- [ ] Request/response schema documented (or updated in API spec)
- [ ] Breaking changes flagged and communicated (or versioned)
- [ ] Rate limiting applied if endpoint is expensive
- [ ] Backward compatibility verified — old clients still work
- [ ] Rollback plan: revert code, previous version handles same traffic

### Database Migrations

- [ ] Migration is backward-compatible (old code works with new schema)
- [ ] No destructive DDL without rollback migration
- [ ] Migration tested against production-like data volume (or at least staging)
- [ ] Data migration has a dry-run mode or can be re-run safely (idempotent)
- [ ] Large data changes run in batches, not single transaction
- [ ] Rollback plan: reverse migration exists and is tested
- [ ] **If migration is NOT backward-compatible**: coordinated deploy plan (deploy code + migrate in sequence)

### Dependency Updates

- [ ] Changelog reviewed for breaking changes
- [ ] Lock file updated and committed alongside manifest
- [ ] No peer dependency warnings in install output
- [ ] Rollback plan: revert to previous version in lock file

---

## Step 4: Post-Deploy Verification

After deploying, verify it actually works:

### Quick Smoke Test (all deploys)

- [ ] Application starts without errors
- [ ] Health check endpoint returns OK (if applicable)
- [ ] Basic user flow works (login, main action, logout)

### API Deploys

- [ ] New endpoint returns expected response (curl or test script)
- [ ] Existing endpoints still respond correctly
- [ ] Error rates in logs are within normal range

### DB Migration Deploys

- [ ] Schema change applied successfully (check migration status)
- [ ] Data migrated correctly (spot check critical records)
- [ ] Application reads/writes work with new schema
- [ ] No performance degradation on affected queries

### Frontend Deploys

- [ ] Page loads without console errors
- [ ] Critical user flow works (manual check or E2E)
- [ ] No visual regressions on key pages
- [ ] Assets loaded correctly (no 404s on CSS/JS/images)

---

## PR Description Template

```markdown
## What changed
[2-3 bullet points summarizing the changes]

## Why
[1-2 sentences on the motivation — what problem this solves or what opportunity it enables]

## Testing done
- [Specific test: unit tests, integration tests, manual verification]
- [Test command run and result]

## Deploy type
[Config / Frontend / API / DB Migration / Backend logic / Dependency update]

## Blast radius
[All users / Subset / Internal only] — [What could break]

## Rollback plan
[Specific steps to revert — reference rollback plan if complex]

## Post-deploy verification
[What to check after deploy to confirm success]
```

---

## Proactive Triggers

Flag these automatically during deploy preparation:

| Signal | What to Flag |
|--------|-------------|
| Migration with `DROP TABLE` or `DROP COLUMN` | "Destructive DDL detected — is a rollback migration prepared?" |
| New env var not in target environment | "Environment variable [VAR] not set in [environment] — deploy will fail" |
| Lock file not committed with manifest | "Lock file out of sync — run install and commit lock file" |
| Breaking API change without versioning | "Breaking change detected — consumers may break. Consider versioning." |
| Large migration without batching | "Large data change detected — consider batching to avoid locks" |
| No tests for the change being deployed | "No tests found — Iron Law 5 risk at deploy time" |

For rollback plan templates by deploy type, see [rollback-plans.md](rollback-plans.md).
