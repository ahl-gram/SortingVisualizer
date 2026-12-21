# Features

**What the app does beyond animating a sort.** The core items ruled in
`specs/product-direction.md` come first, then the features that serve the downloads goal, then the
rest. The order of work lives in GitHub issues, not here; each feature names its issue.

## From the core

- **Step (#18). Ruled (2026-12-21), core.** Run one operation, then hold. The pause and resume code
  already holds a sort between steps, so Step doesn't need recorded playback.
- **The original's algorithms (#19). Ruled (2026-12-21), core.** Grow toward the original's set: confirm
  its full list from its source repository (`specs/the-original.md`). Each algorithm is written from
  its description, never ported (`specs/product-direction.md`, Credit and licensing). How to add one
  is in `CLAUDE.md`.
- **Changing speed during a sort (#23). Proposed.** The speed slider is disabled while sorting, but the
  animator already reads the speed before every step.

## For downloads

- **A showcase mode (#27). Proposed.** Every algorithm back to back at high speed, like the original's
  videos.
- **Video export (#28). Proposed.** Save or share a run. Sharing is how this kind of app gets found.
- **Race mode (#29). Proposed.** Two to four lanes sort the same input at once. Sound in several lanes is
  open: one lane plays it, or none does.

## Counters (#22)

**Proposed:** show comparisons and array accesses as the sort runs, as the original does, and later
the number of inversions and runs. The original counts every access by wrapping its array type. This
app sees only the steps each algorithm reports, so its access count is an estimate from those
steps.

## Recorded playback (#26)

**Proposed:** run the sort instantly, save every step, then play the steps back. The animator
already draws the bars from steps alone, so this needs no change to the step contract. It makes
possible a timeline scrubber with step back, a progress bar, exact counts before the run starts,
and video export. Two catches: Bogo Sort can run forever, so it needs a step cap or stays live-only,
and pause, resume and cancel move from the sorting task into playback.

## Input

- **Replay the same input (#24). Proposed.** Today, picking an algorithm reshuffles the array
  (`ContentView`'s `onChange(of: selectedAlgorithm)`), so two algorithms can't be compared on the
  same input. Stop reshuffling there, and add a button to replay the last input.
- **More input shapes (#25). Proposed, needs a ruling.** Nearly sorted, reversed, few unique values,
  sawtooth. These show the differences between algorithms (insertion sort wins on nearly sorted
  data), but the original's author saw "not much point in the input types".

## Learning (#34)

**Proposed:** a pseudocode panel that highlights the current line, with a plain-English line per
step. This needs a new step type, so it changes the step contract. A "guess the algorithm" quiz
plays a sort without naming it.

## Current constraints

`CLAUDE.md` describes the app as iPhone only, landscape only, with no persistence. iPad, Mac,
portrait and saved settings would each change that, so each needs a ruling first.
