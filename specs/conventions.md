# How decisions are made and written down

**This file holds the house rules for the specs, not the rules of the product.** Read it before
adding, changing or moving a design decision.

## The specs are normative

`specs/` holds the app's design decisions. Where a spec and `CLAUDE.md`, the README, a code comment
or the auto-memory disagree, **the spec is right**, and the other copy is the defect to fix. Where a
spec names a value that a test pins, **the test is right**: the spec names the rule, and the test
holds the number.

**Each rule lives in exactly one spec.** Any other place points at it by name instead of restating it,
because two copies become two different rules the first time one of them is edited.

## The status of a decision

Every decision in a spec carries one of four markers:

- **Ruled (date):** the owner decided it. Where the owner answered in their own sentence rather than
  picking an option, the spec quotes that sentence, because it is the ruling.
- **Provisional (date):** ruled, but about how something *feels*, and not yet built or used. A
  feel ruling is a hypothesis until it has been tried on a device. After use it is ratified,
  amended or reversed, and a reversal after use is the process working, not churn.
- **Proposed:** suggested but not yet ruled. Do not build on it without asking.
- **Required:** not a choice, because a license or platform rule forces it. The spec states the
  reason.

Contract decisions (architecture, the step contract in `CLAUDE.md`, licensing) are ruled once and
guarded by tests. Feel decisions (color, motion, sound character) stay provisional until used.

**Never write a provisional or proposed decision in the same voice as a ruled one.** A pull request
that builds a provisional ruling says so, so it gets reviewed after use rather than discovered later.

## Changing a decision

A changed decision **edits the spec that owns it**, in a branch and a pull request, with the new
date on its marker. A corrected fact is handled the same way. A superseded ruling is replaced, not
kept beside the new one: git keeps the history.

## Where things live

| What | Where |
|---|---|
| Design decisions: direction, look, sound, features | `specs/` |
| How the code works: the pipeline, the step contract, build, test and release | `CLAUDE.md` and `docs/RELEASING.md` |
| Exact values and behaviors | the tests that pin them |
| How versions and builds are numbered and tagged | `specs/versioning.md` |
| What is planned and in what order | GitHub issues: `core` for a gap to the recognizable core, `needs ruling` for a proposal |
| Private facts (devices, accounts) | the auto-memory, which otherwise holds only pointers into the repo |

**The specs are public**, like the rest of the repo. Keep private details out of them.
