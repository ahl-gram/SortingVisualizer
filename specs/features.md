# Features

**What the app does beyond animating a sort.** The core items ruled in
`specs/product-direction.md` come first, then the features that serve the downloads goal, then the
rest. The order of work lives in GitHub issues, not here; each feature names its issue.

## From the core

- **Step (#18). Ruled (2026-12-21), core.** Run one operation (a comparison, a swap or a write),
  play its tone, then hold. Step works while paused. Before a sort starts, Step starts it and holds
  after the first operation, as the original does. It shares the existing button row. The pause and
  resume code already holds a sort between steps, so Step doesn't need recorded playback.
  - **Ruled (2026-12-21):** every tap lands on a comparison, a swap or a write. Marking a bar sorted
    and the final "completed" step are bookkeeping: they go through with the tap around them instead
    of taking a tap of their own.
  - **Ruled (2026-12-21):** stepping onto the end of the sort plays the completion sweep right away
    and finishes, rather than holding before it.
  - **Ruled (2026-12-22):** the button sits between Randomize and Start/Pause.
- **Pause (#37). Ruled (2026-12-21).** The button labeled Stop is renamed Pause, because that is what
  it does: the sort holds, and the button becomes Resume.
- **The original's algorithms (#19). Ruled (2026-12-21), core.** Grow toward the original's set,
  listed in `specs/the-original.md`. Each algorithm is written from its description, never ported
  (`specs/product-direction.md`, Credit and licensing). How to add one is in `CLAUDE.md`.
  - **Ruled (2026-12-22): 1.4.0 adds six**, chosen because each looks and sounds different from what the
    app has: Cocktail Shaker (#75), Gnome (#76), Comb (#77), Odd-Even (#78), Bitonic (#79) and Radix Sort
    (MSD) (#80).
  - **Ruled (2026-12-22, #80):** the older Radix Sort is renamed Radix Sort (LSD), as in the original, so
    the two are easy to tell apart. The About page explains what LSD and MSD mean.
  - **Proposed:** Bozo, Stooge and Slow Sort come later, with a limit on the number of bars, because they
    are too slow at the larger sizes.
- **Changing speed during a sort (#23). Ruled (2026-12-21).** The speed slider stays enabled during
  a sort, and a new speed applies from the next step. The animator already reads the speed before
  every step. The size slider and the distribution toggle stay locked, because each makes a new
  array.

## For downloads

- **A showcase mode (#27). Proposed.** Every algorithm back to back at high speed, like the original's
  videos.
- **Video export (#28). Proposed.** Save or share a run. Sharing is how this kind of app gets found.
- **Race mode (#29). Proposed.** Two to four lanes sort the same input at once. Sound in several lanes is
  open: one lane plays it, or none does.

## Counters (#22)

**Ruled (2026-12-21):** count **comparisons** and **array accesses** as the sort runs, as the
original does. The original counts every access by wrapping its array type. This app sees only the
steps each algorithm reports, so array accesses are estimated from them: a comparison is 2 reads, a
swap 2 reads and 2 writes, and a write 1. The About screen says so.

The counts sit in a thin line in a top corner over the bars, not in the control panel, so the panel
doesn't grow and the counts show in screenshots and recordings. **Ruled (2026-12-21):** the line has a dark backing, which can gray the tip of a tall bar under it. Of the alternatives shown on screen (beside the title, or inverted text with no backing), this was kept. They reset when a sort starts, keep
counting through pause and resume, and stay on screen after the sort finishes.

**Proposed:** the number of inversions and runs, as the original's later versions show.

## Cube Sort

**Ruled (2026-12-22):** Cube Sort is Igor van den Hoven's Cubesort, written from his
[description](https://github.com/scandum/binary_cube). It replaces a sort of 16-bar chunks followed by
merges, which had the name but no cube.

- The cube lies flat at the left of the bars, so each bar is seen moving into its bucket. Kept off
  screen, no bar would move for most of the sort.
- The bars that slide over to make room are only drawing. The counters count the filed bar, not them.
- A bucket or y splits when it holds more than twice as many as x, one of the rules in his description.
  His fixed sizes are too big for this app: at 32 to a bucket, 25 bars would never split.
- With that rule, comparisons grow slightly faster than the published O(n log n). At this app's sizes it
  doesn't show: about 680 at 100 bars, against 664 for n log₂ n.

## Recorded playback (#26)

**Proposed:** run the sort instantly, save every step, then play the steps back. The animator
already draws the bars from steps alone, so this needs no change to the step contract. It makes
possible a timeline scrubber with step back, a progress bar, exact counts before the run starts,
and video export. Two catches: Bogo Sort can run forever, so it needs a step cap or stays live-only,
and pause, resume and cancel move from the sorting task into playback.

## Input

- **Replay the same input (#24). Ruled (2026-12-21).** Picking another algorithm restores the last
  shuffled array instead of shuffling a new one (today `ContentView`'s
  `onChange(of: selectedAlgorithm)` reshuffles), so two algorithms can be compared on the same input.
  After a finished sort, Start replays the same input, and Randomize makes a new one. There is no
  Replay button.
- **More input shapes (#25). Proposed, needs a ruling.** Nearly sorted, reversed, few unique values,
  sawtooth. These show the differences between algorithms (insertion sort wins on nearly sorted
  data), but the original's author saw "not much point in the input types".

## Remembered settings (#94)

**Ruled (2026-12-22):** after the app is fully closed, every setting comes back as it was left: theme, sound,
speed, number of bars, algorithm and Uniform Distribution. The bars are not saved, so each fresh start makes a new
array.

## Learning (#34)

**Proposed:** a pseudocode panel that highlights the current line, with a plain-English line per
step. This needs a new step type, so it changes the step contract. A "guess the algorithm" quiz
plays a sort without naming it.

## Current constraints

`CLAUDE.md` describes the app as iPhone only and landscape only. iPad, Mac and portrait would each change
that, so each needs a ruling first. It also says the app has no persistence, which is true until #94 is built.
