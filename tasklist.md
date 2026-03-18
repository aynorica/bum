# bum CLI — Task List

## target_structure build

- [x] `package.json` — npm manifest with name "bum", ESM, bin, commander dep
- [x] `bin/bum.js` — CLI entry point with shebang, registers init + pull
- [x] `src/commands/init.js` — `bum init --name` implementation
- [x] `src/commands/pull.js` — `bum pull` implementation
- [x] `src/lib/github.js` — fetchRaw / fetchEpiGenome
- [x] `src/lib/fs-utils.js` — ensureDir / writeFileWithDirs / computeSha256
- [x] `src/lib/config.js` — defaultConfig + env var overrides
- [x] `.npmignore` — exclude brain/planning files from npm tarball
- [x] `plan.md` — architecture and design rationale
- [x] `tasklist.md` — this file

## Next steps

- [ ] Run `npm install` and verify `node bin/bum.js --help`
- [ ] Publish to npm as `bum`
- [ ] Write integration tests
