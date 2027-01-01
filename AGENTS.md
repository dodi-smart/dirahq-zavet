# Contributing to zavet, as an agent

Zavet is a knowledge layer for AI-assisted development, and it ships as both a
Claude Code plugin and a set of portable Agent Skills. It should be workable
from any harness — so this file exists rather than only a `CLAUDE.md`.

Read [CONTRIBUTING.md](CONTRIBUTING.md) for the human-facing rules (release
channel, commit conventions, how to run `claude plugin validate`). This file
covers only what an agent gets wrong here.

## The shape of the thing

| Path | What it is |
|---|---|
| `bin/zavet` | The whole implementation. POSIX sh, ~4900 lines, no runtime deps beyond `git`/`awk`/`sed` (`jq` is a soft dep of the hooks, and of merging into an existing `.cursor/hooks.json`). |
| `commands/*.md` | The nine workflows, as Claude Code slash commands. **Canonical prose.** |
| `skills/zavet/SKILL.md` | The ambient knowledge-layer skill. **Canonical prose.** |
| `.agents/skills/**` | **Generated.** Portable Agent Skills derived from the two rows above. |
| `hooks/hooks.json`, `hooks/scripts/*.sh` | Claude Code plugin hook manifest and thin wrappers over `zavet hook`. |
| `templates/*.md` | What `zavet init` copies into a repo's `.zavet/`. |
| `test/run.sh` | The whole test suite. POSIX sh, no framework. |
| `test/fixtures/dialect/` | The frontmatter-dialect corpus shared with `dirahq-cli`. Vendored — see below. |

## Rules that are not negotiable

**Spec-framework adapters live once, in `bin/zavet`.** The OpenSpec, Spec Kit,
BMAD and superpowers parsers, the `spec-source:` config lines and the
`zavet specs --json` rows are all implemented there and nowhere else. dira
captures source-backed specs by running that command and never parses those
frameworks itself, so do not add a second parser in a command, a hook or the
docs. Source roots are read-only: nothing in this repo writes into one.

**Never hand-edit `.agents/skills/**`.** It is generated. Edit
`commands/<slug>.md` or `skills/zavet/SKILL.md`, then run:

```bash
sh scripts/gen-adapters.sh
```

CI runs `--check` and fails the build on drift. If you find yourself wanting to
say something in the portable skill that is not true of the Claude Code command,
change the generator, not the output.

**POSIX sh only, and it has to survive both awks.** No bashisms — no arrays, no
`[[`, no `local`, no `${var,,}`, no `$'...'`. CI runs the suite on
Linux (dash + gawk, the shared PR Checks lane) *and* `macos-latest` (BSD awk +
Apple's `/bin/sh`, the repo-local `sh tests (macOS)` job); those two legs together **are** the portability test for the
frontmatter dialect, so a change that only passes on one is not done. `shellcheck`
must be clean at info level — the repo has no accepted findings, so a new
`# shellcheck disable=` needs a comment saying why the finding is wrong.

**CI's `shellcheck` is the one pinned in `mise.toml`, not the one you have.** A
different build reports different findings (SC2317 alongside SC2329, for
instance), so a clean run of your own `shellcheck` is not proof. CI runs it as an
hk step; reproduce exactly that with:

```bash
mise install && hk check --all
```

**`zavet check` exempts release commits and nothing else.** `is_release_commit`
needs BOTH a bot author (`*[bot]`, `semantic-release-bot`, or a
`…[bot]@users.noreply.github.com` address) AND a `chore(release): … [skip ci]`
subject, and every skip prints a `skip-release` row. semantic-release commits the
bumped version file onto develop/main, so a decision guarding `Cargo.toml` or
`package.json` failed every promotion PR on a trailer no bot can write, and
people merged over the red check. Do not widen this to all bots, or to the
subject alone: a scheduled bot commit can carry a trailer, and so can a person.
The org's shared CI action applies the same rule in its own script, because it
runs each repo's vendored CLI, which may predate this; keep the two in step.

**Hooks fail open, always.** Every path in `zavet hook` and every script under
`hooks/scripts/` must exit 0 and print nothing when anything is unexpected — no
`jq`, no `git`, an unreadable file, a repo without `.zavet/`. A guard that wedges
the agent loop gets uninstalled, and an uninstalled guard protects nothing. The
one exception is a real, deliberate `deny`.

**The guard wall has exactly one implementation.** It is `zavet gate`. The Claude
Code hook, the Grok Build hook, the Cursor hook and the `commit-msg` git hook are
all callers; `zavet check` shares its two trailer patterns via `zavet_refs_re`
and `ZAVET_SPEC_RE`. Do not add a fifth place that re-derives the rule — a repo
that enforces one rule in the agent loop and a different one at `git commit`
teaches a lesson CI then rejects.

**The live hook's `git commit` detection cannot resolve aliases.** It is a
cheap text gate on the Bash command string, not a shell parse, so `git ci` — a
user alias for `commit` — passes the live hook undetected. The commit-msg git
hook and `zavet check` in CI are what catch those, since both see the real
commit after Git has already expanded the alias.

**A file another tool also writes is merged, never replaced.** `.cursor/hooks.json`
is the one such file `zavet adapters` writes: Cursor reads a single hooks file per
project. Writing it whole deleted other tools' hooks on every update. Add zavet's
entries, keep everything else, and when that is not possible leave the file alone
and say so.

**`zavet deny` output shapes are per-harness and cannot be guessed.** Claude Code
reads `hookSpecificOutput.permissionDecision`; Grok Build reads a flat
`decision`/`reason` and ignores `hookSpecificOutput` outside Stop hooks; Cursor
reads `permission` plus `agent_message`. Handing a harness the wrong shape is a
silent **allow** — a guard that looks installed and enforces nothing. That is why
the flavor is detected (`GROK_HOOK_EVENT`, then envelope shape) or passed
explicitly, never assumed.

**`zavet deny` bare output is frozen.** `zavet deny <reason>` and
`--format claude` must stay byte-identical to each other and to what shipped
before formats existed. README's *Integration contract* §3 is a real contract
with `dirahq-cli`; changing it needs a coordinated release, not a same-day fix.
`test/run.sh` pins the exact string.

**`zavet verify` is the only subcommand that may execute repository content.**
Never wire it into a hook, and never run a `checks:` command because a record
mentions one. See [SECURITY.md](SECURITY.md).

**Decision records are append-only for meaning.** The only permitted frontmatter
edits are `status: active → superseded` plus `superseded-by:`, adding
`corrected-by:`, and adding an entry to `seen:`. A body may get a prose-only pass that changes no claim: fixing a
title, a typo, a broken link, or wording that breaks the house writing style,
while every section still asserts exactly what it asserted before. Say "reword
only, no meaning change" in the commit so the diff is trusted without a re-read.
Never use that path to soften, hedge, or add a claim. That is a correction
(`corrected-by:`) or a new decision. This applies to the fixtures too.

**Reader-facing output answers first.** This is the Letopis suite principle, recorded in `dirahq-cloud` as
D-0090. It covers `zavet wiki`, audit summaries and anything a person reads.
- Open with at most four sentences or figures that a non-technical reader can act on.
- Put lists and method notes after the answer, never above it.
- Write missing data in words, never as `0`.

## The vendored fixture corpus

`test/fixtures/dialect/` is a copy; the canonical one lives in `dirahq-cli` at
`cli/core/testdata/zavet-dialect/`. Two parsers read the same frontmatter
dialect, and drift between them is the failure mode the corpus exists to catch.

After changing any fixture:

```bash
sh test/sync-check.sh --write   # regenerate MANIFEST
```

CI additionally diffs this MANIFEST against `dirahq-cli`'s `develop` branch, so
a dialect change here needs the matching change there. If that job fails, do not
"fix" it by regenerating the MANIFEST — the two corpora genuinely disagree, and
one of them is wrong.

## Verifying a change

```bash
sh test/run.sh
```

Runs everything: the dialect corpus, glob matching, the CI trailer floor,
audit, the version contract, verify, id collisions, prefix derivation, the
hooks, the cross-harness adapters, and the per-harness deny envelopes. There
is no watch mode and no partial run — it takes seconds.

Before touching anything under `.agents/skills/`, `AGENTS.md`, `.grok/` or
`.zavet/githooks/` in a *consuming* repo, remember those are all generated by
`zavet adapters`. The templates for them live in `bin/zavet` itself
(`ctx_render_*`), not in `templates/`.

## Triage & labels (dodi-smart standard)

Issues follow the org-wide model, and each fact lives on exactly one axis:

- **Issue Type** (Bug, Feature, Improvement, Task, Chore, Spike, Epic, Initiative)
  says what kind of work it is. There is no `type:bug` label.
- **Issue Fields** (Priority, Effort, Risk, Source, Triage state, Agent mode)
  say how urgent, big or risky it is and where it is in the pipeline. There is
  no `priority:high` label.
- **Labels** say where in the code (`area:*`, mapped from paths by
  [`.github/areas.yml`](.github/areas.yml); keep it in sync with the code and
  the label list) and what is blocking (`needs:*`).

**A label is a request; a field is a state.** `agent:triage` asks for triage,
`agent:implement` asks for a draft PR (requires `Triage state = Plan ready`),
`agent:review` asks for a PR review (or a dependency re-verify on a Renovate PR),
and `agent:no-touch` stops every agent with no exemption. Agent labels clear
themselves; never leave one as a record. `@claude <verb>` comments trigger the
same workflows. When filing an issue locally, set the type and fields and apply
`area:*` labels per `areas.yml`, the same taxonomy the CI agents use.

CI is `.github/workflows/pr-checks.yml`, a thin caller of the shared
`dodi-smart/.github` workflow; its comments say what runs where. Fleet sync
re-renders the callers weekly, so change one only inside its `with:` block or
by adding a job.

## This file has no `zavet:agents` block

In a repo that uses zavet, `zavet adapters` maintains a generated block here
carrying the standing rules and decision index. This repo has no `.zavet/` — it
builds the tool, it does not yet record its own decisions with it — so there is
nothing to generate and no markers to keep current. Everything above is
hand-written and stays that way until that changes.
