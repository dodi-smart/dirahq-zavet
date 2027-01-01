---
name: zavet
description: Use when working in a repository that has a .zavet/ directory — defines when and how to capture decisions (commit trailers vs decision records), how to keep living feature specs current, how guards work, and the honesty rules for recorded knowledge.
allowed-tools: Bash(.zavet/bin/zavet:*) Read Grep Glob
metadata:
  source: "skills/zavet/SKILL.md"
  generated: "true"
---

<!-- GENERATED from skills/zavet/SKILL.md by scripts/gen-adapters.sh — do not edit. -->

Commands below use this repo's vendored CLI at `.zavet/bin/zavet`, written by
`zavet adapters`. If zavet is on your PATH instead, use plain `zavet`.

# Zavet — capturing knowledge as a byproduct of work

This repo records the *reasoning* behind its code in `.zavet/`. Your job while
working here: leave no non-obvious decision unrecorded, keep the living specs
current, and never contradict a recorded decision silently.

## The capture bar

Record something only if a future reader **could not reconstruct it from the
code and diff alone**. Obvious mechanics never get recorded — trailer spam
devalues the record.

## Writing style

Everything recorded here is read cold, months later, by someone deciding
whether to change the code. Write for that reader.

- Plain and direct. Write like you are telling a colleague what happened.
- One idea per sentence. Split anything that makes the reader backtrack.
- Active voice. Name the actor: the loader parses the file, not the file is parsed.
- No em dashes. A period or a comma does the same job.
- Sentence case headings.
- No inline-header bullets. Write the sentence.
- Cut words that sound technical and say nothing: surface, harness, substrate,
  vector, primitive, pivotal, delve, underscore, crucial, leverage, foster, showcase.
- Skip "not just X, but Y". State the point once.
- Plain word over fancy. Use, not leverage. Help, not facilitate.
- A title names the decision (cache invalidation waits for the write), never a
  moral about it.
- Keep Why to the constraint itself. Cut the scene-setting.

## Two capture granularities

**Micro-decisions → commit trailers.** Append to the commit message footer:

```
Why: chose polling over inotify — daemon must stay watcher-free on all platforms
Rejected: notify crate — adds platform-specific failure modes for marginal latency
Constraint: hook must exit 0 in <500ms or it breaks the agent loop
Refs: D-0042
```

Allowed keys: `Why:` `Rejected:` `Constraint:` `Refs:` `Supersedes:` `Spec:`.
One line each (`Spec:` may list several slugs, comma separated); multiple trailers per commit are fine.

**Structural decisions → zavet-decide.** Anything that shapes future changes
(architecture choices, invariants, deliberate non-obvious behavior) becomes an
append-only `<PREFIX>-NNNN` record with `guards:` globs over the code it shapes.

**Ids carry a per-repo prefix** — `CLOUD-00042`, `CLI-00007` — set in
`.zavet/config` and printed by `zavet prefix`. It is what keeps ids
unambiguous when several repos sit under one project. Never invent one: take
what `zavet next-id` hands you. A repo with no config mints plain `D-NNNN`,
which is still correct — the prefix is opt-in per repo, not a global rename.

Ids are **immutable once merged**, because commit trailers already reference
them. If two branches claim one number, `zavet check` fails the PR and prints
`zavet renumber <old> <new>`; run it on the unmerged branch. Never renumber a
record that is already on the base branch — record a correcting decision
instead.

## Living specs — maintained transparently, not on request

`.zavet/specs/<slug>.md` are sectioned living documents describing features.
**Maintaining them is part of implementing, not a separate task the human
asks for.** While working:

- Changing behavior a spec covers (its `paths:` globs)? Update the affected
  sections, bump `date:`, reference new decisions, and stage the spec file
  with your commit.
- Building a substantial new feature with no covering spec? Create one from
  `.zavet/.spec-template.md` with `origin: session` — you just wrote the code,
  so the claims are fresh; `confidence: high` is normal.
- Either way, add a `Spec: <slug>` trailer to the commit. The commit hook
  nudges once per session if staged work touches spec-covered paths without
  the spec staged or the trailer present — satisfy it for real, don't
  trailer-spam your way past it.
- Link decisions from specs, never the reverse: specs are living, decisions
  are append-only. A `decisions: [<ID>]` frontmatter list and inline D-refs
  in the body both auto-link.
- Never flip `verified: true` yourself — that is the human confirming the
  spec matches the code.

Explicit entry points exist for the non-default flows: `zavet-spec design
<feature>` (spec before code) and `zavet-spec backfill <feature>`
(reconstruct from existing code, honesty rules apply).

## Spec sources (OpenSpec, Spec Kit, BMAD, superpowers)

If `.zavet/config` has `spec-source:` lines, units from those frameworks count
as specs you cite. They are read-only to you here.

- At session start, name the unit you are working under
  (`zavet specs --json` lists them).
- Cite it on commits as `Spec: <kind>:<id>`, for example
  `Spec: openspec:add-csv-import`. A comma list is fine
  (`Spec: capture-pipeline, speckit:007-csv-import`). That trailer is how the
  unit's `paths` grow. Nothing derives them from content.
- Never write into a declared source root except through the framework's own
  commands (`/openspec-*`, `/speckit.*`, `bmad-*`, the superpowers skills).
- Never flip `verified` on a source-backed spec. It is permanently `false`.
- The framework's checkboxes are the framework's claim. Quote them as that.
  Never write compliance percentages or "requirement satisfied" statements.
- Adopt a new framework with zavet-spec-adopt.

A linked framework's standing rules (a Spec Kit constitution, OpenSpec project
context) show up in session context under "Framework rules". Follow them like
any project instruction, but they are the framework's claims: never copy them
into `.zavet/RULES.md`, never edit them except through the framework's own
commands, and if one conflicts with a standing rule or a recorded decision,
stop and ask instead of picking one.

## Honoring guards

- Reading a guarded file names its decisions. Open them before you plan.
- Editing a guarded path surfaces the decision once per session (the edit hook
  denies your first attempt and shows the record — read it, then retry).
- A commit touching guarded paths must carry `Refs: <ID>` (compliance) or
  `Supersedes: <ID>` (intentional replacement, after recording the new
  decision). The commit hook enforces this. Write one line per decision the
  change touches: `zavet check` lists the ones a commit skipped, and only the
  named ones count as honored.
- Never work around a guard by re-wording the change. If the decision is wrong
  or stale, supersede it explicitly — that is a feature, not a failure.
- When several decisions guard one path, the hook shows their **Agent
  directives** rather than the whole records, and names each record path. If
  you need the reasoning behind a directive, open the record it names.

## Checks — saying how a record is verified

- A record's `checks:` bind an invariant to the command that proves it, as
  `label :: command`. An item with no `::` IS the command.
- The command is **opaque and stack-agnostic**: whatever this repo already
  uses to test itself. Read `package.json` / `justfile` / `Makefile` /
  `Cargo.toml` / the CI workflow to find it. Never invent a runner, never
  assume a framework, never parse a command's output — **exit 0 is pass** and
  that is the entire contract.
- Checks run ONLY from `zavet-verify`, which a human invokes. Never wire them
  into a hook or run them because a record happens to mention one.
- When you record an invariant, say how it is verified: a `checks:` entry if it
  is mechanically checkable, or a `## Verification` note saying plainly that it
  is not. **Silence reads as coverage.** And a check that cannot fail is worse
  than no check — it manufactures the confidence it was supposed to earn.
- A FAIL means something recorded as true no longer is. Read the record and say
  which is wrong, the code or the decision. Never edit a check to make it pass.

## Correcting versus superseding

Three different things:

- **Supersede** when a decision is replaced: `status: superseded` +
  `superseded-by: <NEW-ID>` on the old record.
- **Amend** when part of a decision changes and the rest stands. Put
  `amends: <OLD-ID>` on the NEW record and leave the old one alone. Both stay
  `active` and are read together.
- **Correct** when the decision still stands but ONE claim inside it is wrong.
  Add `corrected-by: <NEW-ID>` to the old record; it stays `active` and its body
  is untouched, and every recall path leads with the correction.

Each key takes one id or a list, and a record may be corrected more than once.
`zavet lineage <id>` follows all of it and prints what holds today.

Do not write a correction as prose inside an unrelated later record. That is
the habit this key exists to replace: it leaves the wrong claim standing
unmarked, and the next reader hits it first.

## Honesty rules

- Decision records are **append-only for meaning**. The only permitted
  frontmatter mutations are `status: active → superseded` +
  `superseded-by: <NEW-ID>`, adding `corrected-by: <NEW-ID>`, and adding an entry
  to `seen:`. A body may get a prose-only pass that changes no claim: a title, a typo, a broken link, or
  wording that breaks the writing-style rule above. Say "reword only, no meaning
  change" in the commit so the diff is trusted without a re-read. Never use that
  path to soften, hedge, or add a claim. That is a correction (`corrected-by:`)
  or a new decision.
- Anything reconstructed from existing code is `origin: reverse-engineered`,
  `verified: false`, with an Open Questions section. A wrong recorded "why" is
  worse than none — never invent rationale.
- Cite `verified: false` content only as hypothesis.

## Recall

Before planning a change, run `sh ".zavet/bin/zavet" area <path>`:
it lists the decisions in force there, what they replaced, and the specs.
Answer "why is it like this?" via zavet-why: `zavet search` (add `--path <file>` when
you know the file) or `zavet area` →
`zavet lineage` → ≤3 documents, citing decision ids. With dira installed, `dira zavet why <ID>` adds what the
decision cost in engaged/agent time.

## Guards may not be enforced by your harness

Claude Code and Grok Build deny a guarded edit and show you the record. Every
other harness does not, so the check is yours to make: run `.zavet/bin/zavet match
<path>` before you edit, and read every record it names. A commit still gets
caught by the `commit-msg` hook and by `zavet check` in CI — but by then you
have already written code against a decision you never read.
