# Feature records, slice 0: implementation plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** `zavet verify` never passes because it skipped something, and `zavet audit` and `zavet check` name the specs whose code is gone.

**Architecture:** Everything is in `bin/zavet`. Every command that reads a record gets its file list through one filter, so an unreadable file cannot stop the others. One new function, `record_rows`, works out the three new rows. `audit` prints them as they are, `check` prints them as warnings.

**Tech stack:** POSIX sh and awk, git. Tests in `test/run.sh`.

**Spec:** `docs/superpowers/specs/2026-12-31-feature-records-design.md`, slice 0 under "Order of work", "Records about code that is gone" and "Mistakes that must not come back".

## Global constraints

- POSIX sh only: no arrays, `[[`, `local` or `$'...'`. It has to run under dash and under Apple's `/bin/sh`, with gawk, mawk and BSD awk.
- `hk check --all` is clean. A new `# shellcheck disable=` needs a comment that says why the finding is wrong.
- `zavet verify` stays the only command that runs repository content. Hooks fail open and stay as fast as they are.
- `zavet check` exits 0 for the new rows: "a pull request must not fail for a spec it never touched".
- `test/fixtures/dialect/` is not touched. It is shared with `dirahq-cli`, and nothing here changes parsing.
- `.agents/skills/` is generated. Edit `commands/*.md` or `skills/zavet/SKILL.md`, then run `sh scripts/gen-adapters.sh`.
- Commits are signed off (`git commit -s`), conventional, scope `plugin`, every line under 180 characters. Never edit the version.
- This repository is public. No file, commit or pull request names a client, a private repository, a host or an internal decision id.

## Two pull requests, in this order

| Branch | Tasks | Releases as |
|---|---|---|
| `fix/verify-skips-nothing` | 1 to 3. The body says `Closes #39`, `Closes #40`, `Closes #41` | patch |
| `feat/dead-spec-rows`, from `main` after the first has merged | 4 to 7 | minor |

Every merge to `main` releases to all users, so each has to be complete by itself. The first also gives the second the list of readable files.

## Calls made in this plan

The spec leaves these open. Change them here before the work starts if one is wrong.

- An unreadable record fails every `zavet verify` call, also one that selects another record with `--id` or `--spec`. A rule that depends on the selection would let CI pass again in some calls.
- A directory named `x.md` is unreadable too.
- `skipped-record` has a third reason, `unreadable`, besides the two in the spec. `audit` would otherwise say nothing about a dangling link.
- Only specs in `.zavet/specs/` get the new rows. A unit from a linked framework (`openspec:...`) does not: those files are not ours to edit, and finished work there often describes code that was removed later.
- A spec counts as alive when one of its paths matches one tracked file. Staged files count.
- A decision with broken frontmatter gets no row, because the spec names `specs/` and `features/` only. Its guards do silently nothing, so this may deserve its own issue.

## Review focus

Each has a test in the task named.

1. A spec saved with Windows line endings. zavet reads no frontmatter in it. It must be named, not ignored (Task 4).
2. Code that was moved, not deleted. The spec is dead, and the row names the commit that moved it (Task 4).
3. A new spec together with new code that is staged and not committed. No row (Task 4).
4. A spec whose file name holds a space. It gets its own row and does not break the others (Task 4).
5. A CI job with a shallow clone. Nothing is called dead there, and stderr says why (Task 5).

## Files

| File | Change |
|---|---|
| `bin/zavet` | All code. Functions are named in the tasks, because line numbers move |
| `test/run.sh` | Tasks 1 to 3 go at the end of the `-- verify` section, before the `ids` banner. Tasks 4 to 6 go at the end of the `-- audit` section, before the `version` banner |
| `README.md` | "Checks", the audit table, the output list of `zavet check`, the permitted frontmatter edits |
| `commands/audit.md`, `commands/verify.md`, `commands/decide.md`, `skills/zavet/SKILL.md` | What the agent does with the new output |
| `templates/decision.md`, `AGENTS.md` | `seen:` as a permitted key |
| `.agents/skills/**` | Regenerated |

The tests use what `test/run.sh` already has: `new_repo`, `gc`, `assert_eq`, `$Z`, `$TMP`. To see one result: `sh test/run.sh | grep -A3 FAIL`. The suite takes one to three minutes.

---

### Task 1: an empty value is an error (#39)

**Files:** `bin/zavet` (`cmd_verify`), `test/run.sh`

**Interfaces:**
- Produces: `verify_value <value>`, which dies with the usage line when the value is empty or starts with `--`.

- [ ] **Step 1: Write the failing test**

```sh
# An empty or missing value is an unset variable in the caller's script. It asked
# for one record, so it must not run every command in the repo.
R="$TMP/verify-value"
new_repo "$R"
printf -- '---\nid: D-0001\ntitle: Marker\nstatus: active\nchecks:\n  - marker :: touch ran-marker\n---\nb\n' \
    >"$R/.zavet/decisions/D-0001-marker.md"
usage="zavet: usage: zavet verify [--id D-NNNN] [--spec <slug>] [--paths f...] [--grep <substr>]"
for _sh in sh dash bash; do
    command -v "$_sh" >/dev/null 2>&1 || continue
    for _flag in --id --spec --grep; do
        err=$( (cd "$R" && "$_sh" "$Z" verify "$_flag" "" 2>&1 >/dev/null) ); rc=$?
        assert_eq "verify ($_sh): an empty $_flag is a usage error" "$usage rc=1" "$err rc=$rc"
        err=$( (cd "$R" && "$_sh" "$Z" verify "$_flag" 2>&1 >/dev/null) ); rc=$?
        assert_eq "verify ($_sh): a bare $_flag is a usage error" "$usage rc=1" "$err rc=$rc"
        err=$( (cd "$R" && "$_sh" "$Z" verify "$_flag" --paths 2>&1 >/dev/null) ); rc=$?
        assert_eq "verify ($_sh): $_flag does not take the next flag as its value" "$usage rc=1" "$err rc=$rc"
    done
done
assert_eq "verify: a usage error runs no check" "absent" "$([ -e "$R/ran-marker" ] && echo ran || echo absent)"
```

- [ ] **Step 2: Run it.** `sh test/run.sh | grep FAIL`. Expected: every case for an empty or bare flag fails, and the marker reads `ran`.
- [ ] **Step 3: Implement.** Move the existing usage text to one variable and use it in both places. In the three cases call `verify_value "${2-}"` before the value is stored, so dash never reaches a `shift` it cannot do. `--paths` keeps its loop.
- [ ] **Step 4: Run the suite.** Expected: `all tests passed`.
- [ ] **Step 5: Commit.** `fix(plugin): reject an empty --id, --spec or --grep instead of running every check`

### Task 2: a slug is plain text (#41)

**Files:** `bin/zavet` (`cmd_verify`), `test/run.sh`

**Interfaces:**
- Produces: the test helper `mk_check_spec <slug> <glob> <command>`, also used in Task 3.

- [ ] **Step 1: Write the failing test**

```sh
R="$TMP/verify-slug"
new_repo "$R"
mk_check_spec() { # $1 = slug, $2 = glob, $3 = command
    printf -- '---\ntitle: T\norigin: session\npaths: [%s]\nchecks:\n  - chk :: %s\n---\nb\n' "$2" "$3" \
        >"$R/.zavet/specs/$1.md"
}
mk_check_spec a.b 'src/a.b/**' false
mk_check_spec axb 'src/axb/**' true
mk_check_spec 'p[q' 'src/pq/**' false
out=$( (cd "$R" && sh "$Z" verify --paths src/axb/f.ts 2>/dev/null) ); rc=$?
assert_eq "verify --paths compares a slug as plain text" "PASS	axb	chk rc=0" "$out rc=$rc"
out=$( (cd "$R" && sh "$Z" verify --paths src/pq/f.ts 2>/dev/null) ); rc=$?
assert_eq "verify --paths finds a slug that holds a bracket" "FAIL	p[q	chk rc=1" "$out rc=$rc"
```

- [ ] **Step 2: Run it.** Expected: the first prints an extra `FAIL a.b` row. The second prints nothing and exits 0, so a failing check is skipped.
- [ ] **Step 3: Implement.** Add `-F` to both `grep -qx -- "$subject"` calls.
- [ ] **Step 4: Run the suite.** Expected: `all tests passed`.
- [ ] **Step 5: Commit.** `fix(plugin): compare spec slugs as plain text in verify --paths`

### Task 3: an unreadable record hides nothing (#40)

**Files:** `bin/zavet`, `test/run.sh`, `README.md`, `commands/verify.md`

**Interfaces:**
- Produces:
  - `readable_only`: paths on stdin, one per line. Prints those that are regular files and can be read.
  - `unreadable_records <root>`: the decision and spec files that exist, or are links to nothing, and that `readable_only` drops. One path per line, relative to the root.
  - `native_specs <root> <mode>`: `spec_frontmatter <mode>` over every readable file in `.zavet/specs/`. The counterpart of `decision_frontmatter`.

- [ ] **Step 1: Write the failing test**

```sh
R="$TMP/verify-unreadable"
new_repo "$R"
mk_check_spec beta 'src/**' false
for _bad in alpha zeta; do
    ln -s /nonexistent "$R/.zavet/specs/$_bad.md"
    out=$( (cd "$R" && sh "$Z" verify 2>"$TMP/bad.err") ); rc=$?
    assert_eq "verify: a dangling $_bad.md hides no other spec" "FAIL	beta	chk rc=1" "$out rc=$rc"
    assert_eq "verify: it names $_bad.md" "zavet: cannot read .zavet/specs/$_bad.md" "$(grep 'cannot read' "$TMP/bad.err")"
    out=$( (cd "$R" && sh "$Z" spec-checks 2>&1) ); rc=$?
    assert_eq "spec-checks: a dangling $_bad.md is skipped" "beta	chk	false rc=0" "$out rc=$rc"
    assert_eq "specs and spec-paths: so are they" "beta beta" \
        "$( (cd "$R" && sh "$Z" specs 2>&1) | cut -f 1) $( (cd "$R" && sh "$Z" spec-paths 2>&1) | cut -f 1)"
    rm "$R/.zavet/specs/$_bad.md"
done
mk_check_spec beta 'src/**' true
mkdir "$R/.zavet/specs/folder.md"
out=$( (cd "$R" && sh "$Z" verify 2>"$TMP/bad.err") ); rc=$?
assert_eq "verify: passing checks do not hide an unreadable record" "PASS	beta	chk rc=1" "$out rc=$rc"
assert_eq "verify: a directory named like a record is one" "zavet: cannot read .zavet/specs/folder.md" "$(grep 'cannot read' "$TMP/bad.err")"
rmdir "$R/.zavet/specs/folder.md"
rm "$R/.zavet/specs/beta.md"
ln -s /nonexistent "$R/.zavet/specs/only.md"
out=$( (cd "$R" && sh "$Z" verify 2>"$TMP/bad.err") ); rc=$?
assert_eq "verify: the only record being unreadable is a failure" "zavet: cannot read .zavet/specs/only.md
zavet: no checks matched rc=1" "$(cat "$TMP/bad.err") rc=$rc"
rm "$R/.zavet/specs/only.md"
printf -- '---\nid: D-0001\ntitle: T\nstatus: active\nchecks: [ok :: true]\n---\nb\n' >"$R/.zavet/decisions/D-0001-a.md"
ln -s /nonexistent "$R/.zavet/decisions/D-0002-b.md"
out=$( (cd "$R" && sh "$Z" verify --id D-0001 2>"$TMP/bad.err") ); rc=$?
assert_eq "verify: a dangling decision fails a call for another one" "PASS	D-0001	ok rc=1" "$out rc=$rc"
assert_eq "verify: and is named" "zavet: cannot read .zavet/decisions/D-0002-b.md" "$(grep 'cannot read' "$TMP/bad.err")"
```

- [ ] **Step 2: Run it.** Expected: `verify` exits 0 in each case. With BSD awk and mawk, `spec-checks` also prints `can't open file`.
- [ ] **Step 3: Implement the three functions and use them.**
  - `each_decision` and `each_spec` do not change. `next-id`, the duplicate check and `renumber` need the names of all files, also of unreadable ones, or an id could be handed out twice.
  - `decision_frontmatter` and `each_record` pass their list through `readable_only`.
  - `cmd_specs_native`, `cmd_spec_paths`, `cmd_spec_checks` and `sdlc_native_stream` call `native_specs`. All four have the bug from the issue: they test only the first file and give awk the rest.
  - Give the variables of `native_specs` their own prefix. `decision_frontmatter` already uses `_root` and `_mode`, and POSIX sh has no locals.
- [ ] **Step 4: Let `cmd_verify` report it.** Remove the `2>/dev/null` around the list. Before the first check runs, print `zavet: cannot read <path>` on stderr for each line of `unreadable_records`. Return 1 at the end if there was one, also after `no checks matched`.
- [ ] **Step 5: Run the suite.** Expected: `all tests passed`.
- [ ] **Step 6: Document it.** In the README under "Checks", and in step 2 of `commands/verify.md`: "A record that cannot be read, such as a link to nothing, is named on stderr and makes the call exit 1, whatever was selected. The other records are still checked." Then run `sh scripts/gen-adapters.sh`.
- [ ] **Step 7: Commit.** `fix(plugin): fail verify on an unreadable record and still check the others`
- [ ] **Step 8: Open the first pull request** from the repository's template, against `main`. Do not merge it.

### Task 4: `audit` names records about code that is gone

**Files:** `bin/zavet` (new `record_rows`, `cmd_audit`, `usage`), `test/run.sh`, `README.md`, `commands/audit.md`

**Interfaces:**
- Consumes: `native_specs`, `commit_matches`, `globrow`, `covered`, `unquote_paths`.
- Produces: `record_rows <root>`, used again in Task 5. Columns are separated by a tab:

| Row | Second column | Third column |
|---|---|---|
| `dead-spec` | slug | short sha of the newest commit that touched one of its paths |
| `unmatched-paths` | record file | its globs, separated by a space |
| `skipped-record` | record file | `no-frontmatter`, `unclosed-frontmatter` or `unreadable` |

The last two name the file, because a feature and a spec may share a slug from slice 1 on.

- [ ] **Step 1: Write the failing test**

```sh
R="$TMP/audit-gone"
new_repo "$R"
mk_spec() { # $1 = slug, $2 = origin, $3 = paths value
    printf -- '---\ntitle: T\norigin: %s\npaths: %s\n---\nb\n' "$2" "$3" >"$R/.zavet/specs/$1.md"
}
record_rows_of() { # the rows about records, from audit
    (cd "$R" && sh "$Z" audit 2>"$TMP/rows.err") | grep -E '^(dead-spec|unmatched-paths|skipped-record)'
}
mkdir -p "$R/old" "$R/was" "$R/app/[id]"
echo 1 >"$R/old/a.ts"; echo 1 >"$R/was/b.ts"; echo 1 >"$R/app/[id]/p.tsx"; echo 1 >"$R/it's \"q\".ts"
gc add -A && gc commit -qm "feat: code"
gc rm -q old/a.ts && gc commit -qm "feat: remove old"
gone=$(gc rev-parse --short HEAD)
mkdir -p "$R/now" && gc mv was/b.ts now/b.ts && gc commit -qm "refactor: move"
moved=$(gc rev-parse --short HEAD)
mk_spec live session '["app/[id]/**"]'
mk_spec quoted session '[it*.ts]'
mk_spec partly session '[old/**, now/]'
mk_spec no-paths session '[]'
mk_spec planned designed '[later/**]'
assert_eq "audit: a spec with code, without paths or still planned gets no row" "" "$(record_rows_of)"
mk_spec dead session '[old/**]'
mk_spec 'two words' session '[old/**]'
mk_spec dead-plan designed '[old/**]'
mk_spec renamed session '[was/**]'
mk_spec typo session '[srk/**, lib/x.ts]'
mk_spec no-slash session '[app]'
printf 'no frontmatter\n' >"$R/.zavet/specs/plain.md"
printf -- '---\ntitle: T\npaths: [app/]\n' >"$R/.zavet/specs/open.md"
: >"$R/.zavet/specs/empty.md"
printf -- '---\r\ntitle: T\r\npaths: [app/]\r\n---\r\n' >"$R/.zavet/specs/crlf.md"
ln -s /nonexistent "$R/.zavet/specs/dangling.md"
rows="dead-spec	dead	$gone
dead-spec	dead-plan	$gone
dead-spec	renamed	$moved
dead-spec	two words	$gone
skipped-record	.zavet/specs/crlf.md	no-frontmatter
skipped-record	.zavet/specs/dangling.md	unreadable
skipped-record	.zavet/specs/empty.md	no-frontmatter
skipped-record	.zavet/specs/open.md	unclosed-frontmatter
skipped-record	.zavet/specs/plain.md	no-frontmatter
unmatched-paths	.zavet/specs/no-slash.md	app
unmatched-paths	.zavet/specs/typo.md	srk/** lib/x.ts"
assert_eq "audit: names specs whose code is gone, never was, or that it skips" "$rows" "$(record_rows_of | LC_ALL=C sort)"
mkdir -p "$R/srk" && echo 1 >"$R/srk/new.ts" && gc add srk
assert_eq "audit: a staged file counts as code" "" "$(record_rows_of | grep typo)"
gc rm -qf srk/new.ts
```

- [ ] **Step 2: Run it.** Expected: the test over all rows fails with nothing printed.
- [ ] **Step 3: Implement `record_rows`.**
  1. Match the globs of every native spec against `git ls-files`, in one awk that uses `covered`. Keep the specs without a hit. A spec without globs is not among them.
  2. Only if some are left, walk the history: `git rev-list HEAD | commit_matches <table> "" --root`. Its first line for a record is the newest commit. This is the walk `stale_rows` uses, so a path means the same in both, and a move counts as a change to the old path.
  3. `commit_matches` prints its keys separated by spaces. Use a number as the key and not the slug, as `stale_rows` does, or a slug with a space falls apart.
  4. A record with a commit is `dead-spec`. Without one it is `unmatched-paths`, and nothing when its origin is `designed`.
  5. For `skipped-record`, compare the files in `.zavet/specs/` with the slugs that `native_specs <root> meta` prints. A first line of exactly `---` means `unclosed-frontmatter`.
- [ ] **Step 4: Call it in `cmd_audit`** right after the block that reads every record. It must come before the early return for a repository without guards.
- [ ] **Step 5: Run the suite.** Expected: `all tests passed`.
- [ ] **Step 6: Document it.** Add the three rows to the comment above `cmd_audit`, and "specs whose code is gone" to `audit` in `usage`. Add this table to the README, before the one about the cross-harness layer:

```markdown
`zavet audit` names specs that no longer describe anything:

| Row | Means |
|---|---|
| `dead-spec` | None of its `paths` matches a tracked file, and git shows they once did. The sha is the last commit that touched them, usually the one that removed or moved the code. Delete the spec or correct its `paths`. |
| `unmatched-paths` | None of its `paths` ever matched. Often a typo, or a directory written without its trailing `/`. Not reported for `origin: designed`, where the code may not exist yet. |
| `skipped-record` | zavet reads nothing from this file: it has no frontmatter, its frontmatter is never closed, or it cannot be opened. Windows line endings count as no frontmatter. |
```

  In `commands/audit.md`, add the rows to the list in step 2, and this to step 4: "For a `dead-spec`, look at the commit with `git show --stat <sha>` and say whether the code was removed or moved. Suggest deleting the spec or correcting its `paths`. For `unmatched-paths` and `skipped-record`, name the file and the likely cause." Then run `sh scripts/gen-adapters.sh`.
- [ ] **Step 7: Commit.** `feat(plugin): name specs whose code is gone in zavet audit`

### Task 5: `check` warns about the same

**Files:** `bin/zavet` (`check_tree`, new `check_records`, `record_rows`), `test/run.sh`, `README.md`

**Interfaces:**
- Consumes: `record_rows <root>`, and from the tests of Task 4 the repository, `$rows` and `record_rows_of`.
- Produces: `check_records <root>`, which always returns 0.

- [ ] **Step 1: Write the failing test**, directly after the one from Task 4

```sh
gc add -A && gc commit -qm "docs: records"
out=$( (cd "$R" && sh "$Z" check HEAD..HEAD 2>"$TMP/rows.err") ); rc=$?
assert_eq "check: prints the same rows as warnings and passes" "$(printf '%s\n' "$rows" | sed 's/^/warn-/') rc=0" \
    "$(printf '%s\n' "$out" | grep -E '^warn-(dead|unm|skip)' | LC_ALL=C sort) rc=$rc"
assert_eq "check: says how many" "zavet check: 11 spec(s) cover no tracked file or cannot be read (warning only)." "$(cat "$TMP/rows.err")"
git clone -q --depth 1 "file://$R" "$TMP/audit-shallow"
R="$TMP/audit-shallow"
assert_eq "audit: a shallow clone cannot call a spec dead" "unmatched-paths	.zavet/specs/dead.md	old/**" "$(record_rows_of | grep '/dead\.md')"
assert_eq "audit: and says why" "zavet: shallow clone: an unmatched-paths row may be code that is gone. Fetch the full history to tell." "$(cat "$TMP/rows.err")"
```

- [ ] **Step 2: Run it.** Expected: no warning rows, and nothing on stderr.
- [ ] **Step 3: Implement.** `check_records` prints each row with `warn-` in front, then the count on stderr, in the words of the test. Call it last in `check_tree`, so every exit path of `zavet check` has it. In `record_rows`, print the sentence about the shallow clone on stderr when `git rev-parse --is-shallow-repository` says `true` and at least one row is `unmatched-paths`.
- [ ] **Step 4: Run the suite.** Expected: `all tests passed`.
- [ ] **Step 5: Document it.** Add `warn-dead-spec`, `warn-unmatched-paths` and `warn-skipped-record` to the README's list of output rows, with one sentence: they concern the whole tree, so they never fail a pull request.
- [ ] **Step 6: Commit.** `feat(plugin): warn about specs whose code is gone in zavet check`

### Task 6: `seen:` is a permitted key

**Files:** `templates/decision.md`, `skills/zavet/SKILL.md`, `commands/decide.md`, `README.md`, `AGENTS.md`, `test/run.sh`

No code changes. Both parsers skip keys they do not know, and this test keeps it that way until slice 3 reads the key.

- [ ] **Step 1: Write the test.** It passes at once.

```sh
R="$TMP/seen"
new_repo "$R"
mk_seen() { # $1 = frontmatter lines for seen:
    printf -- '---\nid: D-0001\ntitle: T\nstatus: active\nguards:\n  - src/**\n%schecks:\n  - ok :: true\namends: D-0002\n---\nb\n' "$1" \
        >"$R/.zavet/decisions/D-0001-a.md"
    (cd "$R" && for c in list guards checks links errata lineage; do sh "$Z" "$c"; done) 2>&1
}
plain=$(mk_seen '')
assert_eq "seen: an inline list changes no output" "$plain" "$(mk_seen 'seen: [4f1c2ab, "#212"]
')"
assert_eq "seen: nor does a block list" "$plain" "$(mk_seen 'seen:
  - 4f1c2ab
  - "#212"
')"
```

- [ ] **Step 2: Run the suite.** Expected: `all tests passed`.
- [ ] **Step 3: Document the key.**
  - In `templates/decision.md`, after `corrected-by`:

```yaml
# Only when this decision records a mistake that must not come back: the commits
# or pull requests where it happened. Add an entry when it happens again.
# seen: [4f1c2ab, "#212"]
```

  - In the "Honesty rules" of `SKILL.md`, in `AGENTS.md` and in the README, add to the permitted frontmatter edits: "adding an entry to `seen:`".
  - In step 2 of `commands/decide.md`, add optional `seen` to the frontmatter keys, with its one-line meaning. Say that it is not a correction, because `corrected-by:` already means that a later record fixes a wrong claim.
  - Run `sh scripts/gen-adapters.sh`.
- [ ] **Step 4: Commit.** `feat(plugin): accept seen: on a decision that records a mistake`

### Task 7: show that nothing else changed

**Files:** none. The results go into the body of the second pull request, without repository names.

- [ ] **Step 1: Compare with 1.11.1.** Ask the owner which local repositories to use. They need one with specs that are known to be dead. Nothing in this loop writes to the repository or runs its commands. Expected: only the new rows of `audit` and `check` differ.

```sh
NEW="$PWD/bin/zavet"
git show v1.11.1:bin/zavet >"$TMPDIR/zavet-old"
# in each repository, with sh and not zsh; prints only what differs
for c in list guards checks specs spec-paths spec-checks context "check HEAD~20..HEAD" audit; do
    # shellcheck disable=SC2086 # a command and its argument
    sh "$TMPDIR/zavet-old" $c >"$TMPDIR/a" 2>&1; sh "$NEW" $c >"$TMPDIR/b" 2>&1
    diff "$TMPDIR/a" "$TMPDIR/b" || echo "differs: $c"
done
```

  `index` writes files and `verify` runs the repository's commands. Compare those two in a fresh clone of one repository that the owner agrees to.
- [ ] **Step 2: Check the rows.** `dead-spec` names exactly the specs known to be dead. Open every other `dead-spec` and `unmatched-paths` record and confirm it by hand.
- [ ] **Step 3: Measure.** Five runs each of `match`, `check`, `audit` and the edit hook, old and new, on the largest of them. The hooks and `match` are no slower. `check` and `audit` may take up to 0.3 s more.
- [ ] **Step 4: Run everything that CI runs.** `sh test/run.sh`, `hk check --all`, `sh scripts/gen-adapters.sh --check` and `sh test/sync-check.sh`.
- [ ] **Step 5: Open the second pull request.** Do not merge it.

## What was tried before writing this

A throwaway copy of 1.11.1 with these changes, on macOS with BSD awk, in `sh`, dash and bash. gawk and mawk were not available, so CI is the first run with gawk, and mawk needs a local run on Linux.

- The tests above fail on 1.11.1 and pass on the copy, except those that only keep today's behaviour. The existing suite passes on the copy too.
- On a generated repository with 1,100 commits, 2,900 files and 40 specs, `record_rows` takes 0.1 s, and 0.2 s when a spec is dead. `match` and `spec-paths` did not get slower.
- It was not run on a real repository. That is Task 7.
