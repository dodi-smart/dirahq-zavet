---
# The id `zavet next-id` handed out — this repo's prefix plus the next free
# number. Never edit it by hand; use `zavet renumber` if it has to change.
id: PREFIX-0000
title: Short imperative summary of the decision
status: active
# Guard globs: `*` and `**` both cross directory boundaries (so `src/*.rs`
# also matches nested files); a trailing `/` prefix-matches the directory.
# Write folder names with brackets as they are: `app/[id]/page.tsx`.
guards:
  - path/or/glob/of/code/this/decision/shapes/**
# How anyone would know this decision still holds, as `label :: command`.
# The command is opaque — any runner, any stack; exit 0 is pass and nothing
# about its output is read. An item with no `::` IS the command. Quote an
# item whose command contains ` #`. Delete the key if the invariant cannot be
# checked mechanically, and say so under ## Verification instead.
checks:
  - short name for the invariant :: command that exits non-zero when it breaks
# How this record relates to older ones. Each takes one id or a list.
#   supersedes  the old record is replaced: mark it `status: superseded`
#   amends      part of the old record changes, the rest stands: leave it alone
# supersedes: PREFIX-0000
# amends: PREFIX-0000
# Set by a LATER record that corrects one claim here; leave it off until then.
# corrected-by: PREFIX-0000
# Only when this decision records a mistake that must not come back: the commits
# or pull requests where it happened. Add an entry when it happens again.
# seen: [4f1c2ab, "#212"]
origin: recorded
verified: true
---

## Decision

One or two sentences. State what was decided as a fact.

## What changed

Only when this supersedes, amends or corrects an older record. Name the old id,
what it said, and what holds now. Delete the section otherwise.

## Why

The constraint or reasoning a future reader could not reconstruct from the code.

## Rejected

- Alternative. Why it lost, in one clause.

## Agent directives

- One imperative sentence per rule. Do this. Don't do that.

## Verification

How the directives above are enforced. Name the `checks:` entries, or state
plainly that this one is not mechanically checkable and what a human has to
look at instead. An unchecked invariant is fine; an unchecked invariant that
reads as if it were enforced is not.

## Open questions

- What could not be established. Delete the section if there are none;
  mandatory and non-empty when `origin: reverse-engineered`.
