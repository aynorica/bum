---
description: "Publish the BUM npm package to the npm registry. Use when: releasing a new version after brain model changes; bumping version; tagging a release. Handles version bump, changelog entry, git tag, and npm publish in sequence."
name: "publish-npm"
argument-hint: "Version bump type: patch | minor | major (default: patch)"
agent: "agent"
model: "Claude Sonnet 4.6"
tools: [read, edit, search, execute, todo]
---

# publish-npm

Publish this brain as a versioned npm package — bump the version, commit, tag, publish, and push in one clean sequence.

---

## Constraints

- **Never** modify `.bum/` genome files or `.github/` brain model files — version/publish operations only.
- **Never** run `npm publish --force`.
- Read the package name from `package.json` — do not hardcode it.
- Abort at the first failure; do not partially complete the sequence.

---

## Step 0: Prerequisites Check

Run the following checks before doing anything else:

```bash
npm whoami
```

If this fails, tell the user: _"You are not authenticated with npm. Run `npm login` first."_ then **abort**.

```bash
git status --porcelain
```

If output is non-empty, tell the user: _"Working tree is not clean. Commit or stash all changes before publishing."_ then **abort**.

Read `package.json`:
- Extract `name` (the package name) and `version` (the current version).
- If `package.json` is missing, **abort**.

## Step 1: Gather Parameters

Accept the version bump type from the prompt argument. Valid values: `patch`, `minor`, `major`. Default to `patch` if not provided.

Compute the new version by applying the bump type to the current version (e.g., `1.2.3` + `patch` → `1.2.4`).

Show the user:

```
Package:      <name>
Current:      <current-version>
Bump type:    <patch|minor|major>
New version:  <new-version>
```

Ask: _"Proceed with publishing v<new-version>?"_ — abort if the user says no.

## Step 2: Pre-publish Validation

**Build** (if a `build` script exists in `package.json`):

```bash
npm run build
```

Abort on non-zero exit.

**Dry-run pack** — show what will be included in the published tarball:

```bash
npm pack --dry-run
```

Review the output. Warn the user if `.bum/` or `.github/` directories appear in the file list — those should typically be excluded via `.npmignore` or `files` in `package.json`.

**Controlled-files check** — read `.bum/epi-genome.json` and verify every entry in `controlled_files` that has a non-null `path` exists on disk. Report any missing paths and abort if found.

## Step 3: Version Bump

```bash
npm version <bump-type> --no-git-tag-version
```

This updates `version` in `package.json` (and `package-lock.json` if present) without creating a git commit or tag — those happen in the next step.

Read the updated `version` field from `package.json` to confirm the bump succeeded.

## Step 4: Git Commit and Tag

```bash
git add -A
git commit -m "release: v<new-version>"
git tag v<new-version>
```

Abort on any non-zero exit.

## Step 5: Publish

```bash
npm publish --access public
```

Verify the command exits with code 0. If it fails, **do not push** — tell the user to resolve the publish error, then re-run from Step 5 (the commit and tag already exist locally).

## Step 6: Push

```bash
git push origin main --tags
```

Abort and warn the user if this fails (the package is already live on npm; they will need to push manually).

## Step 7: Report

Print a summary:

```
Published successfully.

Package:     <name>
Old version: <old-version>
New version: <new-version>
npm URL:     https://www.npmjs.com/package/<name>
Git tag:     v<new-version>
```
