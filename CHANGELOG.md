## [1.12.0](https://github.com/dodi-smart/dirahq-zavet/compare/v1.11.3...v1.12.0) (2027-01-01)

### ✨ Features

* **plugin:** accept seen: on a decision that records a mistake ([f8aa760](https://github.com/dodi-smart/dirahq-zavet/commit/f8aa760f5e435c31c3ba67d76916d7af9ad68687))
* **plugin:** name specs whose code is gone in zavet audit and check ([4ef8c83](https://github.com/dodi-smart/dirahq-zavet/commit/4ef8c8340d9814b39e1820a92e5431dd001d4982))

## [1.11.3](https://github.com/dodi-smart/dirahq-zavet/compare/v1.11.2...v1.11.3) (2027-01-01)

### 🐛 Bug Fixes

* **plugin:** compare spec slugs as plain text in verify --paths ([567c2c1](https://github.com/dodi-smart/dirahq-zavet/commit/567c2c19c628c4a21e1701c773e51db1c46d3f72))
* **plugin:** fail verify on an unreadable record and still check the others ([a4f79a8](https://github.com/dodi-smart/dirahq-zavet/commit/a4f79a832f4924241d5ee4ace6bfdc30cadda8be))
* **plugin:** reject an empty --id, --spec or --grep instead of running every check ([bda29a3](https://github.com/dodi-smart/dirahq-zavet/commit/bda29a3961a36cec14af84d0937b4e77893d58d9))

### 👷 Continuous Integration

* **ci:** fetch the full history for the version check ([e978e9e](https://github.com/dodi-smart/dirahq-zavet/commit/e978e9ecebb7db82e505aca6be590126aa990f9f))

## [1.11.2](https://github.com/dodi-smart/dirahq-zavet/compare/v1.11.1...v1.11.2) (2027-01-01)

### 🐛 Bug Fixes

* **plugin:** merge zavet's hooks into .cursor/hooks.json instead of replacing the file ([4ff40d4](https://github.com/dodi-smart/dirahq-zavet/commit/4ff40d4a88d8f28892e261d2e78135bf0022a0ae))

## [1.11.1](https://github.com/dodi-smart/dirahq-zavet/compare/v1.11.0...v1.11.1) (2027-01-01)

### 🐛 Bug Fixes

* **plugin:** match files whose names git quotes in the commit gate, check and audit ([ae25a22](https://github.com/dodi-smart/dirahq-zavet/commit/ae25a22841439524b934e7681b972b3e39b10ef2))
* **plugin:** read [ and ] in guards and paths as plain characters, not a character class ([5b290d0](https://github.com/dodi-smart/dirahq-zavet/commit/5b290d0569839b0ec4bd42125e3e159d864f0f4e))

## [1.11.0](https://github.com/dodi-smart/dirahq-zavet/compare/v1.10.0...v1.11.0) (2026-12-26)

### ✨ Features

* **plugin:** run each distinct check command once in zavet verify ([#38](https://github.com/dodi-smart/dirahq-zavet/issues/38)) ([c858718](https://github.com/dodi-smart/dirahq-zavet/commit/c858718eeb7388d9a53af9f65a13ed454c446b4d)), closes [#34](https://github.com/dodi-smart/dirahq-zavet/issues/34)

## [1.10.0](https://github.com/dodi-smart/dirahq-zavet/compare/v1.9.2...v1.10.0) (2026-12-22)

### ✨ Features

* **plugin:** deliver decisions reliably, link them, and make guards fast ([67dbd3c](https://github.com/dodi-smart/dirahq-zavet/commit/67dbd3c763272bbe07ce0693e060ef92a6008ff4))

### 🐛 Bug Fixes

* **plugin:** read a lineage list written without brackets ([0d9942c](https://github.com/dodi-smart/dirahq-zavet/commit/0d9942cb285826b6d89965225c0510881a6e85f6))

## [1.9.2](https://github.com/dodi-smart/dirahq-zavet/compare/v1.9.1...v1.9.2) (2026-11-11)

### 🐛 Bug Fixes

* **plugin:** skip release bot version bumps in zavet check guard trailers ([64d2aaf](https://github.com/dodi-smart/dirahq-zavet/commit/64d2aaf5a6b8f2414baf4e0a8f7d14f457656dd8))

### 📚 Documentation

* **repo:** ask reader-facing output to answer first, per the Letopis screen principle ([6a852c2](https://github.com/dodi-smart/dirahq-zavet/commit/6a852c2a5b9d8e48b4fe7b823dfee3246c7f230b))

## [1.9.1](https://github.com/dodi-smart/dirahq-zavet/compare/v1.9.0...v1.9.1) (2026-10-15)

### 🐛 Bug Fixes

* **plugin:** resolve specs --json oids from the repo top, not the cwd ([f5cd39d](https://github.com/dodi-smart/dirahq-zavet/commit/f5cd39dcc963292c992e36ded2995f8e902709b2))

## [1.9.0](https://github.com/dodi-smart/dirahq-zavet/compare/v1.8.0...v1.9.0) (2026-10-15)

### ✨ Features

* **plugin:** surface framework constitutions as rule sources that follow spec sources ([e0c991e](https://github.com/dodi-smart/dirahq-zavet/commit/e0c991ea3e0a49d000d6ff14da3d8eb4e3fbc514)), closes [#25](https://github.com/dodi-smart/dirahq-zavet/issues/25)

## [1.8.0](https://github.com/dodi-smart/dirahq-zavet/compare/v1.7.1...v1.8.0) (2026-10-12)

### ✨ Features

* **plugin:** spec sources for OpenSpec, Spec Kit, BMAD and superpowers ([fa411be](https://github.com/dodi-smart/dirahq-zavet/commit/fa411be124f57bf44acbce536525839b30fe3e3d))

## [1.7.1](https://github.com/dodi-smart/dirahq-zavet/compare/v1.7.0...v1.7.1) (2026-09-29)

### 🐛 Bug Fixes

* **plugin:** write an empty prefix-aliases without a trailing space ([5ac8758](https://github.com/dodi-smart/dirahq-zavet/commit/5ac875840d3c5ebcaddd96b93ccfe7468970bc38)), closes [#21](https://github.com/dodi-smart/dirahq-zavet/issues/21)

## [1.7.0](https://github.com/dodi-smart/dirahq-zavet/compare/v1.6.0...v1.7.0) (2026-09-29)

### ✨ Features

* **plugin:** hk-aware adapters hint and opt-in Grok adapter ([b7a15e4](https://github.com/dodi-smart/dirahq-zavet/commit/b7a15e4698f58150252b7e0337ee0ea3b8873647)), closes [#19](https://github.com/dodi-smart/dirahq-zavet/issues/19)

## [1.6.0](https://github.com/dodi-smart/dirahq-zavet/compare/v1.5.0...v1.6.0) (2026-09-29)

### ✨ Features

* **plugin:** run the git-hook floor as hk steps when hk owns the hooks ([a942039](https://github.com/dodi-smart/dirahq-zavet/commit/a9420398512fe93b1e13875ba7a9df51e12ead6c)), closes [#17](https://github.com/dodi-smart/dirahq-zavet/issues/17)

## [1.5.0](https://github.com/dodi-smart/dirahq-zavet/compare/v1.4.1...v1.5.0) (2026-08-21)

### ✨ Features

* **plugin:** give every generated artifact a house writing style ([88e7642](https://github.com/dodi-smart/dirahq-zavet/commit/88e7642b8cc7c6166e12be6a57a860893ff82667))

## [1.4.1](https://github.com/dodi-smart/dirahq-zavet/compare/v1.4.0...v1.4.1) (2026-08-14)

### 🐛 Bug Fixes

* **plugin:** close guard-wall bypasses, id-counter inflation, and per-edit refresh churn ([fdf79a3](https://github.com/dodi-smart/dirahq-zavet/commit/fdf79a350bf7c99e8f566b6d776dce41fbaa3989))

### 👷 Continuous Integration

* **plugin:** bound fixture-sync and fail gen-adapters loudly on a missing source ([fe8d83d](https://github.com/dodi-smart/dirahq-zavet/commit/fe8d83d2f5cd2b77f7149121d88a82abed854eed))

## [1.4.0](https://github.com/dodi-smart/dirahq-zavet/compare/v1.3.0...v1.4.0) (2026-08-09)

### ✨ Features

* **plugin:** report guard events from the git-hook floor under _git kinds ([3db2558](https://github.com/dodi-smart/dirahq-zavet/commit/3db2558032069d549a322f0de2729cc147f67b2a)), closes [#13](https://github.com/dodi-smart/dirahq-zavet/issues/13)

### 🐛 Bug Fixes

* **ci:** fetch the canonical MANIFEST over raw, not the rate-limited API ([e36fbed](https://github.com/dodi-smart/dirahq-zavet/commit/e36fbed8e6e0af10ca16c3c47db2f556f2e96ca2))

## [1.3.0](https://github.com/dodi-smart/dirahq-zavet/compare/v1.2.0...v1.3.0) (2026-08-07)

### ✨ Features

* **plugin:** make zavet work on every harness, not just Claude Code ([92778f9](https://github.com/dodi-smart/dirahq-zavet/commit/92778f9cb883e3650f4f6e805c31869288d8bbb8))

## [1.2.0](https://github.com/dodi-smart/dirahq-zavet/compare/v1.1.1...v1.2.0) (2026-08-07)

### ✨ Features

* **plugin:** give each repo its own decision-id prefix ([9d724f2](https://github.com/dodi-smart/dirahq-zavet/commit/9d724f25966e3797b3225e612240c00a5eb132fa)), closes [dodi-smart/dirahq-cli#97](https://github.com/dodi-smart/dirahq-cli/issues/97)

## [1.1.1](https://github.com/dodi-smart/dirahq-zavet/compare/v1.1.0...v1.1.1) (2026-08-02)

### 🐛 Bug Fixes

* **plugin:** stop two branches from claiming the same decision id ([19f3000](https://github.com/dodi-smart/dirahq-zavet/commit/19f3000e934ad63e947d58e1e5ef18a8f69a0a08))

## [1.1.0](https://github.com/dodi-smart/dirahq-zavet/compare/v1.0.0...v1.1.0) (2026-08-01)

### ✨ Features

* **plugin:** record how an invariant is verified, and correct without replacing ([#9](https://github.com/dodi-smart/dirahq-zavet/issues/9)) ([35fbdc3](https://github.com/dodi-smart/dirahq-zavet/commit/35fbdc3313b99a0c6b359c012b637ab40181beb6)), closes [dodi-smart/dirahq-cli#82](https://github.com/dodi-smart/dirahq-cli/issues/82)

### 👷 Continuous Integration

* **ci:** make cross-repo dialect drift a hard failure ([#8](https://github.com/dodi-smart/dirahq-zavet/issues/8)) ([9909250](https://github.com/dodi-smart/dirahq-zavet/commit/99092504fe8cf51084914c0de9b92c41cb235930))

## 1.0.0 (2026-07-20)

### ✨ Features

* **plugin:** /zavet:audit — report-only knowledge health sweep ([7571e66](https://github.com/dodi-smart/dirahq-zavet/commit/7571e662c5bc054d73b00289ff456126fb5518f5))
* **plugin:** /zavet:backfill — reverse-engineer existing codebases into unverified records ([a83fd5f](https://github.com/dodi-smart/dirahq-zavet/commit/a83fd5f81237616fd8ac07dc03d248722a0cddae))
* **plugin:** /zavet:wiki browse command; /zavet:why leans on dira's free-text search when present ([883ce7b](https://github.com/dodi-smart/dirahq-zavet/commit/883ce7b52034071d5ae778847ef02064040991ed))
* **plugin:** add a version subcommand and the version --json contract ([fcd2a88](https://github.com/dodi-smart/dirahq-zavet/commit/fcd2a88ba57941875401b22c519c600843eff41e))
* **plugin:** living specs — transparent document flow, /zavet:spec, spec-currency nudge ([80b4ffb](https://github.com/dodi-smart/dirahq-zavet/commit/80b4ffb78946ba3c59d121f3e613069234973045)), closes [dodi-smart/dirahq-zavet#2](https://github.com/dodi-smart/dirahq-zavet/issues/2)
* **plugin:** zavet audit plumbing — stale specs, stale decisions, guard pressure ([dd7c928](https://github.com/dodi-smart/dirahq-zavet/commit/dd7c928175785afd1babbc5283d3e8399a4bb594))
* **plugin:** zavet check — CI trailer floor over a commit range ([1473ddd](https://github.com/dodi-smart/dirahq-zavet/commit/1473ddd15ebb85fc697ca8f1133eca53895fd250))
* **plugin:** zavet knowledge-layer plugin — guard hooks, commands, skill, templates, zavet helper ([d25fcc0](https://github.com/dodi-smart/dirahq-zavet/commit/d25fcc04fe941cb50a628d12a9ae5f559ba2d20f))
* **release:** automate releases with semantic-release ([2fca0e3](https://github.com/dodi-smart/dirahq-zavet/commit/2fca0e3fd0e8eedb0dccff5fe9a28e1a8913e890))

### 🐛 Bug Fixes

* **plugin:** align block-list edge semantics with the Rust reference dialect ([4f8b2bd](https://github.com/dodi-smart/dirahq-zavet/commit/4f8b2bd013866c6a49fd4f5cd7ad96c44f03b964))
* **plugin:** expose spec-paths in dispatch and usage ([e63bdf8](https://github.com/dodi-smart/dirahq-zavet/commit/e63bdf8d40afff8f0e5207e6c272ee5f5bc5148d))
* **plugin:** scaffold the decision template outside decisions/ ([3b25e54](https://github.com/dodi-smart/dirahq-zavet/commit/3b25e54e4e76f53f45d60ab49989fadeb509e324))

### ⚡ Performance Improvements

* **plugin:** single-pass guards parsing, batch path matching, shared deny/root helpers ([4b5436a](https://github.com/dodi-smart/dirahq-zavet/commit/4b5436a5e4e3248aaf5687242c81926c2d9ea15c))

### 📚 Documentation

* **repo:** document install, the dira contract, and going public ([b05e15b](https://github.com/dodi-smart/dirahq-zavet/commit/b05e15b1ab428478167b7fbc251e5e7d839aed1b))

### ♻️ Code Refactoring

* **plugin:** factor glob normalization out of run_match ([1fb6411](https://github.com/dodi-smart/dirahq-zavet/commit/1fb64112b1660fe67b20a36fb055d396ad18e528))
* **plugin:** one commit hook, parser parity with dira, leaner spec listing ([e5a00f3](https://github.com/dodi-smart/dirahq-zavet/commit/e5a00f30202d2e1eef0096bcfdd152080045a103)), closes [dodi-smart/dirahq-zavet#2](https://github.com/dodi-smart/dirahq-zavet/issues/2)

### ✅ Tests

* **plugin:** frontmatter dialect goldens + POSIX test runner ([9b54741](https://github.com/dodi-smart/dirahq-zavet/commit/9b5474168227b634018b1d6bd6d7210c8b6847ba))

### 👷 Continuous Integration

* **plugin:** appease newer shellcheck — single gc helper, SC2015 disables at guard idioms ([080d8b9](https://github.com/dodi-smart/dirahq-zavet/commit/080d8b9ac9bfa84eeec9cbb5b3fd14318f6f51bb))
* **plugin:** GitHub Actions — sh tests on ubuntu+macos, shellcheck, fixture sync guard ([2a220cb](https://github.com/dodi-smart/dirahq-zavet/commit/2a220cb979b7843b5b8c85d22ab4dc4844071af4))
* **plugin:** harden CI and make fixture-sync tell drift from unavailability ([4dc61e3](https://github.com/dodi-smart/dirahq-zavet/commit/4dc61e3c7285729e04ca5891ebbbbdafa92c9f2a))
