# Rollback Plans by Deploy Type

> **Note**: These are templates. Adapt to the project's actual infrastructure and deploy process.

---

## General Rollback Principle

A rollback plan must answer three questions:
1. **How to revert** — the exact steps
2. **How long it takes** — time to execute the rollback
3. **What data is at risk** — any data that can't be recovered

If you can't answer all three, the deploy is not ready.

---

## Config Change Rollback

**Scenario**: Changed a feature flag, env var, or setting.

**Rollback steps**:
1. Revert the config value to its previous state
2. Verify the application picks up the change (restart if needed)
3. Confirm behavior returns to previous state

**Time to execute**: Minutes — config changes are fast to revert.

**Data risk**: None — config changes don't affect data.

**Template**:
```
Rollback: revert [CONFIG_KEY] from [NEW_VALUE] to [OLD_VALUE]
Command: [config update command]
Verify: [how to confirm the revert worked]
```

---

## Frontend Rollback

**Scenario**: Deployed CSS, HTML, or JS changes.

**Rollback steps**:
1. Redeploy the previous version of the frontend assets
2. Clear CDN cache if applicable
3. Verify users see the previous version

**Time to execute**: Minutes — redeploy previous build.

**Data risk**: None — frontend changes don't affect data.

**Template**:
```
Rollback: redeploy previous frontend build
Previous build: [commit hash or version]
Deploy command: [deploy command for previous version]
CDN clear: [cache invalidation command if applicable]
Verify: [how to confirm users see previous version]
```

---

## API / Backend Rollback

**Scenario**: Deployed new or modified API endpoints.

**Rollback steps**:
1. Redeploy the previous version of the service
2. Verify existing endpoints respond correctly
3. Monitor error rates for 10-15 minutes

**Time to execute**: Minutes to redeploy.

**Data risk**: Low — code rollback doesn't affect data. Unless the new code wrote data in an incompatible format.

**Important**: If the API change is additive (new endpoint, new field), rollback is safe. If it modified existing behavior, consumers may have adapted to the new behavior — check downstream services.

**Template**:
```
Rollback: redeploy previous service version
Previous version: [commit hash or version]
Deploy command: [deploy command]
Verify: curl [health endpoint] && curl [critical endpoint]
Monitor: [dashboard or log command to watch for errors]
```

---

## Database Migration Rollback

**Scenario**: Applied schema or data changes to the database.

### Additive Changes (safe, easy rollback)

Adding tables, columns, or indexes.

**Rollback steps**:
1. Run the reverse migration (DROP COLUMN, DROP TABLE, DROP INDEX)
2. Redeploy previous code version if it doesn't expect the new columns
3. Verify the application works with the reverted schema

**Time to execute**: Minutes for schema changes, potentially longer for large indexes.

**Data risk**: Low — new columns have no data to lose. New tables can be dropped.

**Template**:
```
Rollback: run reverse migration
Reverse migration: [migration file path or command]
Command: [e.g., npx prisma migrate revert or python manage.py migrate app 0004]
Verify: [schema matches previous state]
```

### Destructive Changes (dangerous, careful rollback)

Removing columns, renaming tables, changing data types.

**Rollback steps**:
1. Restore from database backup taken before migration
2. Redeploy previous code version
3. Verify data integrity

**Time to execute**: Minutes to hours depending on database size and backup method.

**Data risk**: HIGH — any data created between migration and rollback is lost.

**Template**:
```
Rollback: restore database from pre-migration backup
Backup location: [backup path or identifier]
Restore command: [restore command]
Expected data loss: [what data created between deploy and rollback will be lost]
Redeploy: [previous code version]
Verify: [data integrity checks]
```

### Data Migrations (modifying existing data)

**Rollback steps**:
1. Run reverse data migration (must be prepared before deploy)
2. Verify data matches previous state
3. If no reverse migration: restore from backup

**Time to execute**: Depends on data volume.

**Data risk**: MEDIUM — reverse migration may not perfectly restore all data.

**Template**:
```
Rollback: run reverse data migration
Reverse migration: [script path]
Command: [run command]
Spot check: [queries to verify critical data points]
If reverse migration fails: restore from backup [backup identifier]
```

---

## Dependency Update Rollback

**Scenario**: Updated a package or library version.

**Rollback steps**:
1. Revert the manifest and lock file to the previous version
2. Run install to sync
3. Redeploy

**Time to execute**: Minutes.

**Data risk**: None — dependencies don't affect data. But behavior may change.

**Template**:
```
Rollback: revert [package] to [previous version]
Command: git checkout [previous commit] -- package-lock.json package.json && npm install
Redeploy: [deploy command]
Verify: [check that previous behavior is restored]
```

---

## Hotfix Rollback

**Scenario**: Emergency fix deployed quickly, may have issues.

**Rollback steps**:
1. Redeploy the version from before the hotfix
2. Verify the hotfix-specific behavior is gone
3. Monitor for the original issue (the bug the hotfix was fixing)

**Time to execute**: Minutes.

**Data risk**: Depends on what the hotfix did. If it included a migration, see DB migration rollback.

**Template**:
```
Rollback: redeploy pre-hotfix version
Pre-hotfix version: [commit hash]
Deploy command: [deploy command]
Original issue: [description of the bug the hotfix was fixing — it will resurface]
Monitor: [watch for the original bug to resurface]
```
