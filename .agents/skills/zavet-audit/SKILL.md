---
name: zavet-audit
description: Report-only knowledge health sweep — code-vs-decision conflicts, stale specs, over-broad guards
allowed-tools: Bash(.zavet/bin/zavet:*) Read Grep Glob
metadata:
  source: "commands/audit.md"
  generated: "true"
---

<!-- GENERATED from commands/audit.md by scripts/gen-adapters.sh — do not edit. -->

Commands below use this repo's vendored CLI at `.zavet/bin/zavet`, written by
`zavet adapters`. If zavet is on your PATH instead, use plain `zavet`.

Arguments: `[optional focus: conflicts | specs | guards]` — available as $ARGUMENTS.

Audit this repo's knowledge health. Focus: $ARGUMENTS

**Report-only: this command modifies nothing** — no spec edits, no status
flips, no verification. It surfaces what a human should look at.

1. If dira is installed (`command -v dira`), start from its correlated view:
   `dira zavet wiki` already carries staleness badges and guard telemetry
   (blocked/complied counts strengthen the pressure signal below).
2. Run the deterministic sweep (works without dira):
   `sh ".zavet/bin/zavet" audit` — type-tagged TSV rows:
   `stale-spec slug n since-sha latest-shas`,
   `stale-decision id n since-sha latest-shas`,
   `guard-pressure id glob matched total`, `uncovered-invariant id file`,
   `long-record id lines`, `style-flag id-or-slug metric count`,
   `dead-spec slug sha`, `unmatched-paths file globs`,
   `skipped-record file reason`, and, for repos
   with spec sources, the drift rows described in step 9 and the rule-source
   rows described in step 10.
3. **Conflicts** (unless focused elsewhere): for each `stale-decision`,
   worst drift first, open the record
   (`sh ".zavet/bin/zavet" decision-path <id>`), read its
   Decision and Agent directives, then inspect the commits it names with
   `git show --stat <sha>` (`latest-shas` holds up to five, newest first, out of
   `n` since `since-sha`) and judge
   whether the code still complies. Honesty rules govern: every claim must
   trace to a file you actually opened (open at most ~3 per finding);
   records with `verified: false` are cited only as *unverified —
   hypothesis*; never invent rationale. Report each conflict as: decision id
   — what it requires — which commit/file appears to diverge — confidence.
4. **Stale specs**: list slug, commit count, and the subjects of a couple of
   commits from `latest-shas`. Suggested action is `zavet-spec` to bring the
   living document current — never edit the spec inside the audit.
   For a `dead-spec`, look at the commit with `git show --stat <sha>` and say
   whether the code was removed or moved. Suggest deleting the spec or
   correcting its `paths`. For `unmatched-paths` and `skipped-record`, name the
   file and the likely cause. If stderr says the clone is shallow, do not call
   an `unmatched-paths` row a typo: fetch the full history first.
5. **Guard pressure**: flag guards whose matched-file count is large in
   absolute terms or relative to the repo. Rationale from zavet-decide:
   guards should be *as narrow as possible — over-broad guards cause alert
   fatigue*. Suggested action: narrow the glob (a frontmatter-only edit),
   or supersede the decision if its scope truly changed.
6. **Unverified invariants**: `uncovered-invariant` rows are records that
   tell an agent what to do but never say how anyone would know it still
   holds. Report the count and name the ones whose directives look
   mechanically checkable. Do NOT treat the count as a defect list — many
   invariants genuinely cannot be checked, and for those the fix is a
   `## Verification` note saying so, not a check. Suggested action:
   `zavet-verify`, which proposes checks and runs the existing ones.
7. **Over-long records**: `long-record` rows are records past 60 lines. The
   capture bar is about what a reader could not reconstruct, not length — but
   a record that grew into a feature spec is one nobody re-reads, and the
   guard hook pays for every line of it on each guarded edit. Suggested
   action: move the narrative into a living spec (`zavet-spec`) and leave
   the decision as the decision.
8. **Style flags**: `style-flag` rows are mechanical signals, not a prose review.
   Report the count per record and name the worst few. A record with several is
   worth a reword pass, which is allowed: fixing wording is not rewriting the
   decision. A single hit inside a quoted error message is not a problem.
9. **Spec-source drift** (only when `.zavet/config` declares `spec-source:`
   lines). Four advisory rows, all mechanical facts that re-derive from git.
   None is a judgement, and none means the work is wrong:
   - `source-spec-edited-in-implementing-change`: a commit or branch touched
     both a unit's framework files and the code carrying its `Spec:` trailer.
     That is the signature of a plan edited to match the code. Sometimes it is
     a fair correction. Report the unit and commits and let a human decide.
   - `planned-not-touched`: files the framework's tasks planned that no commit
     under the unit touched. They may be unfinished, renamed, or moved.
   - `touched-not-planned`: files commits under the unit touched that no task
     planned. They may be unplanned work or a plan that was never updated.
   - `paths-none-yet`: the unit has no `paths` yet (no `Spec:` trailer has
     landed under it, and none were declared). It is uncovered, not clean.
   Report the counts and a few examples per class. Do not turn them into a
   score, a percentage, or a statement about compliance. The framework's task
   checkboxes are its own claim.
10. **Framework rules** (only when linked frameworks bring rule files: a Spec
   Kit constitution, OpenSpec project context, BMAD project context). Four
   advisory rows, all facts:
   - `rule-source-unresolved kind path reason`: zavet could not read the file.
   - `rule-source-unratified kind path`: placeholder tokens, a `TODO(`, or a
     Spec Kit Sync Impact Report comment is still committed.
   - `rule-source-legacy kind path replacement`: the framework has deprecated
     this file. Name what replaces it.
   - `rule-source-newer-than-rules kind path sha`: the rule file changed after
     the last change to `.zavet/RULES.md`. A human should re-read both.
   Optionally, read each enabled rule file next to `.zavet/RULES.md` and name
   places where they seem to overlap or contradict. Label every one as your
   reading, not a zavet finding, and quote both lines. Edit neither file, and
   never propose copying framework rules into `RULES.md`.
11. Follow the writing-style rule in the zavet skill: plain, active voice, one idea
   per sentence, no em dashes, no jargon nouns, sentence case.
   Compose the report in that order. Conflicts, Stale specs, Guard pressure,
   Unverified invariants, Over-long records, Style flags, Spec-source drift,
   Framework rules. Give each one
   concrete next steps (`zavet-decide` to supersede or correct, `zavet-spec` to
   refresh, `zavet-verify` to check, glob narrowing). End with the one-line
   health summary: N decisions (M stale, U unchecked), K specs (J stale),
   widest guard.
