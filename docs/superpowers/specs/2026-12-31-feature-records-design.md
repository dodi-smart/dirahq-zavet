# Feature records: a map of what the app does, kept beside the code

Status: approved, 2027-01-01. Built so far: the bracket fix (1.11.1) and slice 0 (1.11.3 and 1.12.0). The record format
passed its trial by hand on the same day, which added the four rules in "Four rules from the trial". The answers to the
open questions are in "Settled questions" at the end.

Related specs: `dirahq-cli` has one for capture and sync, in a file with this name under `docs/superpowers/specs/`. The
DiraHQ cloud has its own for screens and proof. This one owns the record format.

## The problem

zavet records why the code is the way it is (decisions) and how a part of it behaves (specs). It does not
record what a user can do, how they get there, or what shows that it works.

An agent asked to test a change has to work that out every time. It guesses which screens the change touches,
how to start the app, how to sign in and what counts as success. Two agents guess differently.

Existing records also lack a common thread. We measured 12 repositories that use zavet, 131 specs in all:

- Three specs are marked `verified: true`.
- In the largest repository, 735 of the 1,700 files covered by specs are covered by two or more.
- In the same repository, 8 of 39 specs point only at files that no longer exist. Two more have no
  frontmatter, so zavet skips them without a word.

## Goals

- One short record per feature a person would recognise, in the repository, in plain markdown.
- Given a list of changed files, a script says which features they touch and which files belong to no feature.
- A new screen cannot be merged without someone saying which feature it belongs to, in repositories that ask for it.
- One command shows a feature with its spec, the decisions that hold for it, and the mistakes already made in it.
- Specs and features that describe code that is gone are reported.
- Every agent gets this from a clone, whatever tool it runs in.

## Not goals

- Running the app or judging a result. zavet stores the map. A testing tool drives the app.
- Storing test results. A result belongs to one commit, and the record would change on every run.
- Replacing specs. A spec explains how something works inside. A feature says what a person can do with it.
- A new commit trailer.

## What would make this a failure

- People have to keep links between records up to date by hand.
- Records grow until nobody reads them.
- A wrong record is trusted more than the app itself.
- A change to shared code looks safe because no feature claims the file.

## Approaches

| Approach | For | Against |
|---|---|---|
| **A. A new record type in zavet (chosen)** | Path matching, staleness, checks, search and delivery to every agent already exist here | One more record type, and a public format that is hard to change later |
| B. More sections in specs | No new type | Specs follow parts of the code. One spec can cover several features, and some, such as theming, cover none |
| C. A skill folder per repository | No zavet release needed | Rebuilds matching, staleness and CI checks, and splits the knowledge over two systems |

## The record

One file per feature: `.zavet/features/<slug>.md`. The folder is flat, the slug is the file name, and dot-files
are templates, exactly as for specs.

```markdown
---
title: Send an invoice
verified: false
date: 2026-12-31
paths:
  - src/app/invoices/**
  - src/server/invoices/send.ts
who: [owner, accountant]
apps: [web]
spec: invoicing
checks:
  - sending twice makes one invoice :: npx playwright test invoices/send.spec.ts
---

One sentence: what a person gets from this.

## Reach

- The owner or the accountant opens Invoices, picks a draft, presses "Send" and confirms. Direct: `/invoices/<id>`.

## Proof

- The draft gets a number, and the list shows it as "Sent".
- A viewer does not see "Send", and `POST /api/invoices/<id>/send` answers 403 if they try it directly.

## Traps

- Sending is final. Each run uses up one draft, so make one for the test.
```

| Key | Required | Meaning |
|---|---|---|
| `title` | yes | What a person would call it. Starts with a verb where that reads naturally. |
| `paths` | yes | Same globs as a spec's `paths`. As narrow as is honest. Written as a block list, one per line: an inline list splits at the comma in a folder such as `(home,search)`. |
| `verified` | no, default `false` | `true` only after a person confirmed the record against the running app. An agent that rewrites Reach or Proof sets it back to `false`. |
| `date` | when `verified: true` | The day a person or an agent last tested the record in the running app. Left out until then, so a draft from code never claims a test. |
| `who` | no | The roles that can use it, in the app's own words. Each is a name that `### Sign in` in `APP.md` gives an account for. Left out when everyone can. |
| `apps` | only when `APP.md` lists more than one app | Which apps have it. An entry is `<app>` or `<app>/<flavour>`, see below. |
| `spec` | no | One spec slug, native or source-backed (`openspec:add-csv-import`). The main one to read. |
| `checks` | no | Same grammar and same trust rule as everywhere else: only `zavet verify` runs them. |

The body has three headings, and only these. `## Reach` and `## Proof` are required.

- **Reach** says how to get there and complete it, in one to three bullets. It is not a script of every click: a script
  goes out of date with each screen change, and a tester follows it instead of looking at the app.
- **Proof** has one bullet per outcome a tester can observe, including the refusals that matter. A bullet that a test
  system cannot show starts with what it needs ("Needs a mail key: one email arrives"). A tester without it reports
  that bullet as not tested, never as passed.
- **Traps** is for what surprises a tester: a button that waits, a setting without which the feature is absent.

`zavet audit` reports a record over 60 lines, the limit decisions already have.

There is no `status` key. A feature exists while its file exists. When it is removed, delete the file in the
same change. Git keeps the history, and there is only one way to be gone.

#### Four rules from the trial

These are rules for writers, in the template and the skill. No command checks them, and they add no heading and no key.

1. **Proof says what to look at.** Each bullet names the text on the screen, the request or the cookie that shows the
   outcome. When two roles see different things, it says what each one sees. Without this a tester has to judge what
   counts as "an error", and may report an expected 500 as a crash.
2. **Reach uses the real names of the buttons, and says which role does each step.** It stays one to three bullets and
   does not list every click. Only names a tester needs to find the way belong here.
3. **`who` uses the names in `APP.md`.** A word such as "staff" that no account there answers to leaves the tester to
   pick a person.
4. **A record says what a test leaves behind.** Traps names what blocks a second run, and the order to test in when one
   outcome closes the way to another.

### Several apps, several flavours

One repository can hold several apps, and one app can ship in several flavours, such as one per brand or a light
edition. A feature still has **one record**, shared by every app that has it. Separate files for the same feature would
drift apart, and a missing file could mean "not in this app" or "nobody wrote it".

```yaml
apps: [android, ios]                      # both apps, in all their flavours
apps: [viewer/acme, viewer/globex]        # one app, but not its light flavour
```

- `<app>` means all flavours of that app. When some flavour lacks the feature, list the ones that have it.
- A bullet that holds for only one app or flavour starts with its name: `ios: the first save asks for permission`.
- `verified: true` means a person checked the feature in one flavour of every listed app, and each bullet that names a
  flavour in that flavour. Checking every feature in every brand would not get done.
- A flavour that only picks a backend (local, staging, production) is not listed. The features are the same, so it
  belongs under `### Start` in `APP.md`.

When `APP.md` lists one app, `apps` is left out.

### When a record goes out of date

A change to the code leaves `verified: true` in place. The card shows both facts: it was tested on that date, and this
many commits have touched its paths since. No command changes `verified`.

The count starts at the commit that last changed the `date:` line, and not at the last commit to the record, which is
where the stale rows for specs start. Otherwise fixing a typo in a record would make it look freshly tested. For the
same reason nobody moves `date` for an edit, only after a test. A record without a `date` shows "never tested".

A change to the record is different. An agent that rewrites Reach or Proof sets `verified` back to `false` in the same
change, because no person has confirmed the new text. Only a person's confirmation makes it `true` again.

- It applies when a tester would now do or expect something else. Fixing a typo or editing Traps does not count. When
  in doubt, set it to `false`.
- Adding an app or a flavour to `apps` counts too, because nobody has checked the feature there.
- `date` stays as it is. It is still the day of the last test.
- This is a rule for agents in the skill. No command checks it, so a reviewer should look for it in the diff.

### Where a check belongs

Three records can now hold `checks:`. The rule for writers:

- an invariant that must never break again goes on the **decision** that set it;
- a scenario a user goes through goes on the **feature**;
- a scenario inside the system, with no user in sight, stays on the **spec**.

Existing spec checks stay valid and are not moved.

### `.zavet/APP.md`

One file says how to run the app for a test. It has one `## <app>` section per app (`web`, `ios`, `android`). An app
with flavours that users can tell apart names them in one line right under that heading: `Flavours: acme, globex, lite`.
Names use letters, digits, `-` and `_`. Each section has these headings:

| Heading | Says |
|---|---|
| `### Start` | The command, and how to tell that the app is ready |
| `### Sign in` | How to get a session for each role, on a local or test system. It gives a test account for every name that a `who` uses |
| `### Data` | How to create the test data, and what a run may not touch |
| `### Clean up` | The exact command that stops the app, and how to remove everything the run made, files included |

It names environment variables and never holds a secret. When another file already explains a step, link to it. A script
it names is committed in the same repository, or a fresh clone cannot follow it.
It is a file of its own, and not a part of `AGENTS.md`, because every session loads `AGENTS.md` and few of them run the
app. The block that zavet writes in `AGENTS.md` gets one line that points to it.
zavet never runs anything from this file. The agent that reads it decides, under its own permissions.

## Links go one way

The only link a person writes is `spec:`. Everything else is worked out when asked:

| Question | Answered from |
|---|---|
| Which decisions hold for this feature? | Active decisions whose `guards` match a tracked file that the feature's `paths` also match |
| Which features touch this file? | The features' `paths` |
| Which features use this spec? | The features' `spec:` keys |
| Which mistakes were made here? | Those same decisions, the ones with a `seen:` key (below) |

Some features have many decisions, so the card lists the **8 narrowest** with their titles. The rest follow on one line
by id: "and 2 broader: ACME-0002, ACME-0009". Nothing is hidden, and `--all` gives every title. The narrowest decision is
the one whose guards match the fewest tracked files, because it is usually the most specific. Equal ones go by id.

A limit by share of files ("leave out what covers over half of the repository") was the first idea. We measured it on
121 specs in 12 repositories, with each spec standing in for a feature:

- The two longest lists have 49 and 37 decisions, nearly all of them narrow. Leaving out everything over 10% of the
  files only cuts them to 48 and 35.
- In one repository the same 10% cuts the usual list from 7 decisions to none or one.
- 93 of the 121 have 8 decisions or fewer, so most cards show everything.

### Mistakes that must not come back

A correction is a decision: a rule, the reason and a check that stops the mistake. It needs one extra key to be
found later:

```yaml
seen: [4f1c2ab, "#212"]   # commits or pull requests where the mistake happened
```

The key is accepted and may be extended from slice 0 on, so lessons can be recorded before anything displays them.
Parsers ignore it until slice 3.

`seen:` is optional. Its presence is what makes a decision a lesson, and its length says how often it happened.
It is not called a correction, because `corrected-by:` already means that a later record fixes a wrong claim.
Append-only holds for meaning; adding another entry to `seen:` joins the list of permitted frontmatter edits.

## Commands

| Command | Does |
|---|---|
| `zavet features [--json [--with-text]]` | Plain output is `slug<TAB>title<TAB>verified<TAB>date<TAB>spec<TAB>path`, one line each, where `path` is the record file. `--json` prints JSON Lines, announced by `"features_json":1` in `zavet version --json`. Fields below. |
| `zavet feature <slug> [--all]` | Prints the card: the record, its spec, its 8 narrowest decisions (`--all`: every one), its lessons, and whether it is stale |
| `zavet feature-paths` | `slug<TAB>glob`, like `spec-paths` |
| `zavet feature-checks` | `slug<TAB>label<TAB>command`, like `spec-checks` |
| `zavet feature-match [--rest]` | Paths on stdin, slugs on stdout. `--rest` prints the paths that no feature covers |
| `zavet verify --feature <slug>` | Runs the checks of the feature, of its spec and of all its decisions, not only the 8 on the card |

Existing commands learn about features: `area` gains a Features part, `search` ranks them, `index` writes a
block between new markers, `renumber` rewrites decision ids in them, `init` creates the folder and the
template. `verify --paths` also selects features.

A JSON row holds `v` (1), `slug`, `path`, `title`, `verified`, `date`, `spec`, `who`, `apps`, `paths` and `checks` (labels
only), all as written in the record. `--with-text` adds `body`, one string, and the command of each check. Staleness and
decisions are not in it, because a reader works them out.

`zavet verify` with no arguments runs feature checks like all others. So a feature gets a check only if that check can
run wherever the repository runs `zavet verify`. The template says so.

A feature and a spec may share a slug. In what `verify` prints, a feature check has the subject `feature:<slug>`. Lines
for specs and decisions do not change.

`--rest` matters most. A change to a shared button may break ten features while no record claims the file. The
caller must see "3 files belong to no feature" and not read silence as "nothing to test".

It must also not cry wolf. `--rest` leaves out `.zavet/` itself and whatever the repository names in
`feature-ignore` (below): lockfiles, tests, docs. Otherwise nearly every change has a rest and people stop reading it.

The card, for the example above:

```
send-an-invoice: Send an invoice            .zavet/features/send-an-invoice.md
  not verified, tested 2026-12-31, 4 commits since
  who        owner, accountant
  spec       invoicing
  decisions  ACME-0012 Invoice numbers have no gaps
             ACME-0031 Sending is final
             and 2 broader: ACME-0002, ACME-0009
  lessons    ACME-0044 A double click sent two invoices (seen 2 times)
```

The body follows in full: the sentence, Reach, Proof and Traps. An agent that tests a feature needs nothing else than
this command and `APP.md`. With more than one app, an `apps` line follows `who`. A lesson is always listed under `lessons`, and does not count
towards the 8.

The card does not show the last test run. zavet has no network and stores no results. The DiraHQ cloud can show that.

## Checks on the map

### Records about code that is gone

Apart from the rows about features, this part needs no feature records and ships first.

| `zavet audit` row | When |
|---|---|
| `dead-spec`, `dead-feature` | It has `paths`, none matches a tracked file, and git shows a commit that once touched them |
| `unmatched-paths` | None matches and history shows no such commit. Not reported for `origin: designed`, where the code may not exist yet |
| `unknown-app` | A feature names an app or flavour that `APP.md` does not list, or has no `apps` while `APP.md` lists several. Comes with slice 1 |
| `invalid-feature` | The frontmatter is readable, but `title`, `paths`, Reach or Proof is missing, a heading is unknown, or `verified: true` has no `date`. The row names the reason. The feature still appears in lists |
| `skipped-record` | A file in `specs/` or `features/` that yields no row, because its frontmatter is missing or never closed |

Matching uses the dialect of `zavet match`, not git's own, so a path that a guard matches is never called dead.
In a shallow clone the history is not there. The row is then `unmatched-paths`, and stderr says why.

`zavet check` prints the same findings as warnings and still exits 0. They concern the whole tree, so a pull
request must not fail for a spec it never touched.

### Screens without a feature

A repository opts in with lines in `.zavet/config`, flat and repeatable like `spec-source:`:

```
feature-screens: src/app/**page.tsx
feature-ignore: src/app/dev/** :: internal test pages, never shipped
feature-ignore: bun.lock :: dependencies, covered by CI
```

- `zavet check <range>` **fails** when a file added in the range matches `feature-screens`, still exists and
  belongs to no feature. A renamed file is not an added one.
- `zavet audit` lists every older screen with no feature, plus one `feature-coverage` row: screens with and without a
  feature, and how many features and specs are verified.
- `feature-ignore` needs a reason. A line without one is reported and has no effect.
Without a `feature-screens` line, nothing about screens is checked.

One more check needs no opt-in and comes with slice 1. `zavet check` fails when a change in the range breaks a link to a
spec: a feature it adds or edits names a spec that does not exist, or it deletes a spec that a feature names. A link that
was already broken is only a row in `zavet audit`.

### Rules that need the real range

The screen rule and the link rule look at what the range changed. `zavet check` has two ways past them today, and both
would pass without a word:

- It stops early when the range is empty, or when the repository has no guards and no spec paths. A repository that has
  only features must still get the two rules.
- A CI job with its own rules for commit trailers runs `zavet check HEAD..HEAD` to get the tree checks alone. That range
  has no added files.

So `zavet check --no-trailers <range>` runs everything except the rows about single commits (`violation`, `warn-refs`,
`warn-spec`, `skip-release`), which then change neither the output nor the exit code. `zavet help` lists it, so a caller
can tell an older vendored copy apart and fall back. It ships in slice 1, with the link rule.

`src/app/**page.tsx` is on purpose. In zavet's dialect `**` is one `*` that crosses `/`, so `src/app/**/page.tsx`
needs a folder in between and misses `src/app/page.tsx`. The docs must show the form that works, and `zavet check` warns
about a `feature-screens` pattern that holds `/**/`.

A repository can have several `feature-screens` lines, for example one per app folder. `feature-ignore` wins over all of
them. Text after `::` on a `feature-screens` line is reserved: it is reported today, so it can get a meaning later.

A CI job that runs `zavet verify` or `zavet match-batch` but never `zavet check` gets none of this. The README
must say so where it describes the check, because the failure is silence.

### Paths with brackets

Some web frameworks name route folders `[id]`. zavet 1.11.0 reads that as "one of the letters i or d", so a guard on
`src/app/invoices/[id]/page.tsx` misses that file and matches `src/app/invoices/i/page.tsx`.

The rule: **`[` is an ordinary character in every guard and path**, and nobody has to escape it. An escaped `\[` keeps
working. We searched the guards and paths of our own repositories and found no character class. A repository elsewhere
that uses one has to write its patterns out, so the README must say so.

The staleness queries follow the same rule. Up to 1.11.0 they hand patterns to git, and git reads some of them
differently: for `src/app/**page.tsx` it finds only the file at the root. With zavet's own matching, two more things
change in the stale rows. A directory written without its trailing `/` covers nothing inside it, as in `zavet match`. A
merge commit counts only for files that differ from all of its parents, such as a conflict resolved in one of them.
Features count their commits the same way.

The root of a `spec-source:` line still may not hold a `[`. Guards, `paths` and the globs of a source may.

This was fixed separately, in #45, and shipped in 1.11.1, because guards need it with or without features. The shared fixtures cover parsing and
not matching, so they do not change. The other readers of these patterns, the dira CLI and the
DiraHQ cloud, follow separately.

## How agents get it

- **Session context.** Slug and title of each feature, in the specs part, within the limit that part already
  has. The index says what exists. `zavet feature <slug>` gives the rest.
- **`AGENTS.md` and Grok project rules.** The same list, rendered by the existing adapters. A cloud agent that
  runs no session-start hook, or throws its output away, still reads `AGENTS.md`.
- **The ambient skill** gains three rules: update the record when you change how a user reaches or completes a
  feature, delete it when you remove the feature, and set `verified` to `false` when you rewrite Reach or Proof. An
  agent never sets it to `true` unless a person has just confirmed the record.
- **`/zavet:feature`** is the explicit command. With no argument it drafts records for screens that have none,
  from the code, all `verified: false`. With a slug it compares one record with the code and proposes edits, under the
  same rule for `verified`.
- **No commit nudge.** Specs already have one. The stale row in `audit` covers features.

## Rules that stay as they are

- Hooks fail open and never run a command from a record.
- `zavet verify` is the only command that runs repository content.
- An older vendored `zavet` ignores `.zavet/features/` and the new config lines.
- A Grok, Claude or Cursor user sees the same records.

## Order of work

| Slice | Contains | Useful alone? |
|---|---|---|
| 0 | Issues #39, #40 and #41, `dead-spec`, `unmatched-paths` and `skipped-record`, and `seen:` as a permitted key | Yes, with no new record type |
| 1 | The record, `APP.md`, the commands, `zavet check --no-trailers` and the link rule, `feature-ignore` (which `--rest` needs), the context list, the template, `/zavet:feature` | Yes |
| 2 | `feature-screens` and the failing check | Yes, per repository |
| 3 | Lessons in `search`, in the JSON output and on the card | Yes |

**Before slice 1**, the format was tried by hand on two real apps, one small and one with roles and sign-in. An agent
that had never seen the app tested each feature from its record alone. Whatever it had to guess was missing from the
record or from the format. The trial passes when the agent finishes every record without reading the app's source code.

It passed on 2027-01-01:

| App | Records | Bullets passed | Failed | Not tested |
|---|---|---|---|---|
| Small, no sign-in | 2 | 5 | 0 | 1, needs a mail key |
| Roles and sign-in | 3 | 16 | 0 | 1, needs an outside workflow |

- Neither agent opened a source file. Both had the repository's agent instructions in context, as any agent would, so
  they were not fully blind.
- Writing the first drafts gave the format two things: the Proof bullet that names what it needs, and the Trap for a
  setting without which the feature is absent. The runs gave it the four rules above.
- The headings, the keys and the settled answers below stand.
- The records were corrected afterwards. The corrected text has not been through a second run.

Slice 1 can be planned now.

**The shared test files need care.** `dirahq-cli` parses the same frontmatter in Rust, and CI here compares the
manifest of `test/fixtures/dialect/` with the one on the CLI's `develop` branch. The CLI's work happens on its `v1`
branch. So before slice 1 or slice 3 can merge here, either this check compares with `v1` while that branch is open (the
default), or the new fixtures also land on the CLI's `develop`.

A new workflow also needs its entry in `scripts/gen-adapters.sh` and in the `skills` array of
`.claude-plugin/marketplace.json`.

## How we know it works

- Fixture tests in `test/run.sh` for each command and row, under dash with gawk or mawk and on macOS.
- Cases that must be covered: a dangling file, no `paths`, two features claiming one file, a file no feature
  claims, a renamed screen, a shallow clone, a slug holding a pattern character, a guard over everything,
  a path with brackets, a screen at the root of the glob, exactly 8 and 9 decisions, two equally narrow decisions,
  an app with flavours, an unknown flavour, an edit that leaves `date` alone, a feature and a spec with one slug.
- The dead-record rows on a repository with known dead specs name exactly those.
- On a repository without features, the output of `context`, `index`, `check` and `verify` does not change by a
  byte, except for the new rows of slice 0.
- On real repositories, every existing pattern matches the same files before and after, apart from the fixes listed here.
- `match`, `check`, `audit` and the hooks are no slower than before on the largest repository we have, when it has no
  features.
- `check --no-trailers` on a range with an unmapped new screen fails, also in a repository without guards or specs.

## Settled questions

| Question | Answer |
|---|---|
| Are `Reach`, `Proof` and `Traps` the right headings? | Yes. No fourth heading for steps. Reach covers getting there and completing it |
| One record per app, or one shared? | One shared record. `apps` takes an app or an app and a flavour |
| How are brackets in a path read? | `[` is an ordinary character. Fixed separately |
| What is a repo-wide decision? | The term is gone. The card lists the 8 narrowest decisions and gives the rest by id |
| Where does `APP.md` live? | In `.zavet/`, with a line in `AGENTS.md` that points to it |
| Is `who` checked against a list of roles? | No. It is free text, in the app's own words. The writer uses the names `APP.md` gives accounts for |
| Did the trial change the format? | It added four rules for writers, and no heading or key |
| Does a stale feature lose `verified: true`? | No. The card shows both facts |
| Does it lose it when an agent rewrites Reach or Proof? | Yes. Only a person's confirmation sets it back to `true` |
