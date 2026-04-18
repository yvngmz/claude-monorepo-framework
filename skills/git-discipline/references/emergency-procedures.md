# Emergency Git Procedures

> **Note**: These procedures are for recovering from mistakes. Always confirm with the user before running any of these commands — they modify git history or state.

---

## Accidental Commit to Main

You committed directly to `main` and shouldn't have.

### If NOT yet pushed

```bash
# Undo the commit but keep the changes staged
git reset --soft HEAD~1

# Create the correct branch
git checkout -b feat/correct-branch

# Commit again on the correct branch
git commit -m "feat(scope): correct commit message"
```

### If ALREADY pushed

```bash
# Revert the commit (creates a new commit that undoes it)
git revert <commit-hash>

# Then create a branch and redo the work properly
git checkout -b feat/correct-branch
# Re-apply changes, commit, push, create PR
```

**Why revert instead of reset**: `git reset --hard` rewrites public history. Other developers may have pulled the commit. `git revert` is safe — it creates a new commit that undoes the previous one.

---

## Accidental Force Push

You force-pushed and overwrote commits on a shared branch.

### Recovery

```bash
# Find the lost commits using the reflog
git reflog

# Identify the commit hash from before the force push
# Look for the line like: "HEAD@{2}: push: abc123... (before force push)"

# Create a branch from the lost state
git branch recovery-branch <lost-commit-hash>

# Push the recovery branch
git push origin recovery-branch

# Merge recovery-branch back into the affected branch via PR
```

The reflog keeps history for ~90 days by default. Act quickly.

---

## Committed Secrets

You accidentally committed a file containing secrets.

### If NOT yet pushed

```bash
# Remove the file from staging
git reset HEAD <secret-file>

# Add to .gitignore
echo "<secret-file>" >> .gitignore

# Commit without the secret
git commit -m "feat(scope): description without secret"
```

### If ALREADY pushed

1. **Rotate the secret immediately** — consider it compromised. Generate new keys, change passwords.
2. Then remove from git history:

```bash
# Remove the file from all history (rewrites history!)
git filter-branch --force --index-filter \
  "git rm --cached --ignore-unmatch <secret-file>" \
  --prune-empty --tag-name-filter cat -- --all

# Force push (necessary after history rewrite)
git push origin --force --all
```

**Important**: If the repo is public or has other contributors, notify them. They need to re-clone or reset their local copies.

---

## Merged Wrong Branch

You merged a feature branch into main that wasn't ready.

### If NOT yet pushed

```bash
# Undo the merge (keep changes in working directory)
git reset --hard HEAD~1
```

### If ALREADY pushed

```bash
# Revert the merge commit
git revert -m 1 <merge-commit-hash>

# -m 1 means "keep the parent side (main), undo the merged branch"
```

---

## Committed to Wrong Branch

You made commits on `main` that should be on `feat/new-feature`.

### If NOT yet pushed

```bash
# Note the commit hashes you want to move
git log --oneline -5

# Create the target branch from current state
git branch feat/new-feature

# Reset main to before your commits
git reset --hard origin/main  # or the last correct commit hash

# Switch to the feature branch (has your commits)
git checkout feat/new-feature
```

### If ALREADY pushed

```bash
# Cherry-pick the commits onto a new branch
git checkout -b feat/new-feature origin/main
git cherry-pick <commit-hash-1> <commit-hash-2>

# Revert the commits from main
git checkout main
git revert <commit-hash-1> <commit-hash-2>
```

---

## Lost Commits (General Recovery)

You can't find commits you made. Maybe you did `git reset --hard` by mistake.

```bash
# Check the reflog for recent operations
git reflog --all

# Each line shows: hash, operation, and message
# Find the hash of the state you want to recover

# Create a branch from that state
git branch recovered-work <hash>

# Verify the recovered branch has what you need
git log recovered-work --oneline
```

---

## Undo Last Commit (Keep Changes)

The most common operation — you committed too early or with wrong message.

```bash
# Undo commit, keep changes staged
git reset --soft HEAD~1

# Modify and recommit
git add <additional files if needed>
git commit -m "corrected commit message"
```
