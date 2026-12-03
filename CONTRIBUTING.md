# Contributing to Zavet

Thank you for your interest in contributing. Zavet is the knowledge-layer sibling of
[dira](https://github.com/dodi-smart/dirahq-cli) — a Claude Code plugin, licensed under
Apache-2.0, from the same org. This document mirrors
[dirahq-cli's `CONTRIBUTING.md`](https://github.com/dodi-smart/dirahq-cli/blob/develop/CONTRIBUTING.md)
deliberately: same org, same license, both repos take outside patches, and there's no good
reason for two different contribution bars across two halves of one product. The differences
that do exist follow from this being a plugin (POSIX `sh`, single release channel) rather
than a set of Rust binaries, and are called out explicitly below.

By participating, you agree to abide by our [Code of Conduct](CODE_OF_CONDUCT.md).

**Found a security issue?** Don't open a public issue — see [SECURITY.md](SECURITY.md) for
private reporting. Note the bar is lower than usual here: these hooks run shell scripts on
every `Edit`/`Write`/`Bash` tool call in a user's session, so anything that widens that
surface is worth reporting even if you can't demonstrate an exploit.

## Developer Certificate of Origin (DCO)

We use the [Developer Certificate of Origin](https://developercertificate.org/). By signing
off on your commits, you certify that you wrote the patch or have the right to submit it
under the project's Apache-2.0 license.

Add a sign-off line to every commit:

    git commit -s -m "feat(plugin): add ..."

which appends:

    Signed-off-by: Your Name <your.email@example.com>

Pull requests whose commits are not signed off will be asked to amend.

## Ground rules

- Conventional commit messages with a mandatory scope, one of `plugin`, `ci`, `release`,
  `repo`, `docs`, `deps` (enforced by `commitlint.config.mjs`, in the commitlint step of PR Checks and in the
  `commit-msg` git hook).
  Keep each line under 180 characters.
- Run `sh test/run.sh` and `hk check --all` before opening a PR — this repo's equivalent of
  dira's `just ci`. Everything shipped here is POSIX `sh`; there is no compile step, so these
  two commands are the whole local gate. `hk check --all` runs shellcheck (over `bin/zavet`
  too, by its shebang), typos, gitleaks and the workflow linter, with the versions pinned in
  `mise.toml`, which are the versions CI runs.
- If your change touches `test/fixtures/dialect/`, also run `sh test/sync-check.sh` and read
  its [`README.md`](test/fixtures/dialect/README.md) first — those fixtures are a
  byte-identical, MANIFEST-guarded mirror of a Rust implementation in a different repo, not
  free-standing test data.
- **`.agents/skills/` is generated — never hand-edit it.** If your change touches
  `commands/*.md` or `skills/zavet/SKILL.md`, run `sh scripts/gen-adapters.sh` and commit the
  result. Those files are the canonical prose; `.agents/skills/` is the portable
  [Agent Skills](https://agentskills.io) form derived from them, which is how zavet reaches
  Grok Build, Codex, Cursor and the rest. PR Checks runs
  `sh scripts/gen-adapters.sh --check` and fails on drift, because two copies of a workflow
  that teach different things both look fine in review.
- If you add or rename a workflow, update the `COMMANDS` list in
  `scripts/gen-adapters.sh` **and** the `skills` array in
  `.claude-plugin/marketplace.json` — the array is what `npx skills add` reads to find them,
  so a skill missing from it is silently not installed. `test/run.sh` asserts every declared
  path exists, but nothing can tell you about a skill you forgot to declare.
- Contributions to this repository are licensed under Apache-2.0.
- "Zavet", "Dira", and their logos are trademarks of Dodi Smart OOD and are not licensed for
  use in derivative or competing products.

## Git hooks

Lint runs as git hooks through [hk](https://hk.jdx.dev), configured in `hk.pkl`. Running `mise install` turns them on for your clone: the `postinstall` hook in `mise.toml` runs `hk install --mise`. CI skips it.

- Run the checks by hand with `hk check --all`, or fix what can be fixed with `hk fix --all`.
- Skip the hooks for one commit with `HK=0 git commit ...`.
- The hook config is shared by every worktree of the clone. On a branch without `hk.pkl` the hooks do nothing, as long as hk is available globally: `mise use -g aqua:jdx/hk@2.13.0`. Alternatively, install once per machine with `hk install --global --mise` (Git 2.54 or later), which skips repos without hk config.

## Branching: PRs target `main`

Unlike dira, zavet has no `develop` / prerelease branch — **open PRs directly against
`main`**.

Why: a Claude Code `github` marketplace source (see `.claude-plugin/marketplace.json`)
records no `ref`, so `claude plugin install` and `claude plugin update` always clone the
default branch. A `develop` channel here would be invisible to every installed user, and
anything on `main` short of release-ready would ship broken or half-finished behavior to
everyone the moment it merges. `main` *is* the release channel, so it must always be
installable — that constraint is what keeps this repo single-branch where dira is not.

## Releases (automated — never bump versions by hand)

Releases are run by [semantic-release](https://semantic-release.gitbook.io/) on every push
to `main`: it tags `v${version}` and
bumps `.claude-plugin/plugin.json`'s `version` field via `scripts/set-version.sh` as part of
that release commit. Don't hand-edit the version, and don't add custom keys to
`plugin.json` — `claude plugin validate --strict` treats unrecognized fields as errors.

Don't cut tags by hand either, including with `claude plugin tag` — that command uses a
different format (`zavet--v${version}`, two dashes) and would start a parallel tag series
that semantic-release does not read. Releasing is the only thing that creates a tag.
