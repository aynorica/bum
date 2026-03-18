# bum CLI — Plan

## Summary

`bum` is a zero-dependency CLI (runtime: `commander` only) that installs and updates VS Code Copilot brain models in downstream projects. It is published to npm as the `bum` package so that developers can run `npx bum init --name <project>` to scaffold a brain model or `bum pull` to sync updates from upstream.

## Architecture

```
bin/bum.js              ← CLI entry point (shebang, commander setup)
src/commands/init.js    ← bum init  (fetch + write all controlled files)
src/commands/pull.js    ← bum pull  (diff + update only changed files)
src/lib/github.js       ← fetchRaw / fetchEpiGenome via native fetch()
src/lib/fs-utils.js     ← ensureDir / writeFileWithDirs / computeSha256
src/lib/config.js       ← defaultConfig + BUM_OWNER/REPO/BRANCH overrides
```

## Key Decisions

- **ESM only** — `"type": "module"` in package.json; no CommonJS shim.
- **Node 18+** — uses native `fetch()`, no polyfill required.
- **Single runtime dependency** — `commander`. Everything else is Node built-ins.
- **Path traversal protection** — all paths from upstream epi-genome are validated before write; `..` and absolute paths are rejected.
- **Configurable upstream** — `BUM_OWNER`, `BUM_REPO`, `BUM_BRANCH` env vars override the hardcoded defaults so forks can point to their own repo.

## Phases

1. Scaffold initial structure (target_structure from DNA.json) ← **current**
2. Publish to npm registry
3. Add `bum new` command for creating child brains
