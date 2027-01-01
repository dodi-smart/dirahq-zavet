---
name: zavet-spec
description: Maintain living feature specs — document session work (default), design upfront, or backfill from existing code
allowed-tools: Bash(.zavet/bin/zavet:*) Read Grep Glob
metadata:
  source: "commands/spec.md"
  generated: "true"
---

<!-- GENERATED from commands/spec.md by scripts/gen-adapters.sh — do not edit. -->

Commands below use this repo's vendored CLI at `.zavet/bin/zavet`, written by
`zavet adapters`. If zavet is on your PATH instead, use plain `zavet`.

Arguments: `[design <feature> | backfill <feature> | source <kind>:<id> | blank = document this session's work]` — available as $ARGUMENTS.

Maintain the living specs in `.zavet/specs/`. Input: $ARGUMENTS

Specs are normally maintained **transparently** while you work (see the zavet
skill) — this command is the explicit entry point. Pick the flow from the
first word of the input; anything else (including no input) means *document*.

**document** (default — no argument): distill the work completed in this
session into specs.
- Look at what was actually built/changed (the session's diff and commits).
- If a spec in `.zavet/specs/` covers it (list them via
  `sh ".zavet/bin/zavet" specs`, then read the candidates'
  `paths:` frontmatter), update the affected sections and bump `date:`.
- Otherwise create `.zavet/specs/<slug>.md` (kebab-case slug, flat, from
  `.zavet/.spec-template.md` — fall back to
  `.zavet/.spec-template.md` if the repo predates it) with
  `origin: session`. You just wrote the code, so claims are fresh —
  `confidence: high` is normal, but `verified` stays `false` until a human
  confirms.

**design <feature>**: write the specification *before* the code exists.
- Elicit intent from the user/conversation; sections describe intended
  behavior, not current code. `origin: designed`.
- `paths:` name where the code *will* live — staleness only starts once
  commits touch them. Open Questions holds the unresolved design points.

**backfill <feature>**: reverse-engineer an existing feature from real code.
- Honesty rules govern (same as zavet-backfill): index-first exploration,
  every claim traceable to a file you actually opened, `origin:
  reverse-engineered`, `verified: false`, and a **non-empty Open Questions**
  section listing what could not be reconstructed. Never invent behavior.
- `confidence` self-assessed from coverage: `high` only when you read all the
  code the spec describes.

**source <kind>:<id>**: work with a spec that a framework owns (OpenSpec,
Spec Kit, BMAD, superpowers), for example `source openspec:add-csv-import`.
Declared by `spec-source:` lines in `.zavet/config` (see zavet-spec-adopt).
- **Never author or edit the body.** The unit's files belong to the framework.
  Do not create a `.zavet/specs/` stub for it either. Read the row with
  `sh ".zavet/bin/zavet" specs --json` (find the slug) and open
  the files it lists.
- Record what the artifact implies through zavet-decide: a decision it makes
  that code alone will not show (`origin: reverse-engineered`,
  `verified: false`, with open questions, taken from the framework's own
  design/research notes), with `guards:` over paths that were **actually
  touched** under the unit. Never guard paths only a plan named.
- Cite the unit on commits with `Spec: <kind>:<id>`. That trailer is how its
  `paths` grow.
- Report drift as facts (`sh ".zavet/bin/zavet" audit`):
  planned files nothing touched, touched files no task planned, the unit's
  files edited in the implementing change, `paths: none yet`. Never say a
  requirement is satisfied or give a compliance figure. Checkboxes are the
  framework's claim.
- `verified` stays `false`. Nobody flips it in zavet.

All flows:
- Write it plain.

  - Plain and direct. Write like you are telling a colleague what happened.
  - One idea per sentence. Split anything that makes the reader backtrack.
  - Active voice. Name the actor: the loader parses the file, not the file
    is parsed.
  - No em dashes. A period or a comma does the same job.
  - Sentence case headings.
  - No inline-header bullets. Write the sentence.
  - Cut words that sound technical and say nothing: surface, harness,
    substrate, vector, primitive, pivotal, delve, underscore, crucial,
    leverage, foster, showcase.
  - Skip "not just X, but Y". State the point once.
  - Plain word over fancy. Use, not leverage. Help, not facilitate.
  - A title names the decision (cache invalidation waits for the write),
    never a moral about it.
  - Keep Why to the constraint itself. Cut the scene-setting.
- Frontmatter exactly per the template: `title`, `version`, `origin`,
  `verified`, `confidence`, `date` (today), `paths` (path globs, read like
  a decision's guards; folder names with brackets such as `app/[id]/` go in as
  they are; as narrow as honest), optional `decisions:` list.
- Reference the decisions that shaped the feature — `decisions: [<ID>]`
  and/or inline D-refs in the body; both auto-link when dira captures the
  spec. Link from the spec, never by editing decision records.
- Regenerate the index: `sh ".zavet/bin/zavet" index`
  (if `.zavet/INDEX.md` predates the spec layer, first add a `## Specs`
  section containing the `<!-- zavet:specs:start -->` / `<!-- zavet:specs:end -->`
  markers).
- Commit spec + index with a `Spec: <slug>` trailer.
- Remind the user: flipping `verified: true` after they review is a normal,
  welcome commit; with dira installed, `dira zavet wiki` shows the spec with
  staleness and confidence badges.
