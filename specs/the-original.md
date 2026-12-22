# The original: The Sound of Sorting

**What the app's inspiration does, as its page describes it.** This is reference material, not a
ruling. What the app takes from it, and what it changes, is decided in
`specs/product-direction.md`.

Source: <https://panthema.net/2013/sound-of-sorting/>, by Timo Bingmann, posted 2013-05-22 and last
updated 2014-05-15 (version 0.6.5). Read 2026-12-21. The page says it was written for an algorithms
course at Karlsruhe in 2013, and calls it "primarily an educational tool".

## What the page says

- **Bars.** "mostly white bars representing the value of the array position." A bar read or
  written "runs red for one algorithmic step". A swap shows "two bars turning red and their values
  being exchanged". Some algorithms color bars that act as "indexes, pointers or other
  information about the internal mechanisms". The page doesn't say which colors those are.
- **Sound.** "Only comparisons yield sound output (except for in radix/bucket sort)!" The pitch
  comes from the compared values, scaled to **120 Hz–1,212 Hz**. The wave is "triangular and
  modulated with an ADSR envelope", which gives the "8-bit game tune" feeling. Tones that overlap are
  mixed, and the "output volume is scaled automatically depending on the number of oscillators
  active".
- **Counters.** "Both value comparisons and array accesses are counted and shown in real time."
  Version 0.6.5 added the number of inversions and runs in the array.
- **Controls.** Run, **Step** (stop after one operation), Reset (a new random input), Sound, a
  Speed slider (a delay added to each array access), and a **Sound Sustain** slider (how long each
  comparison's tone lasts).
- **Algorithms** named on the page: TimSort, StoogeSort, Slowsort, Binary-Search Insertion Sort, Block
  Merge Sort (WikiSort), Cycle Sort, Dual-Pivot Quick Sort, LSD and MSD radix sort, and Quick Sort
  with a choice of pivot rule. The page has no full list: see below.
- **Input types.** None are listed. When a user asked for more, the author replied: "I don't see
  much point in the input types".
- **Why it exists.** The demo before it, a YouTube video, had a drawback: "Most importantly, it
  cannot be slowed down!" Timing analysis is "outside the scope" of the program.
- **How it spread.** Through YouTube videos, which the page says are published under a Creative
  Commons Attribution license.

## Its full list of algorithms

From the names in its source repository (`src/SortAlgo.cpp` at commit 5cfcaf7, read 2026-12-22): **32
entries**.

- **In this app (16):** Selection, Insertion, Merge, Quick (one of its five versions), Bubble, Cocktail
  Shaker, Gnome, Comb, Odd-Even, Shell, Heap, Bitonic, Radix (LSD and MSD), Tim and Bogo
  Sort.
- **Not in this app (16):**
  - Batcher's Odd-Even Merge Sort, a sorting network like Bitonic Sort.
  - Smooth Sort, Cycle Sort and Block Merge Sort (WikiSort).
  - Other versions of sorts the app has: Binary Insertion Sort, iterative Merge Sort, and four Quick Sorts
    (the original has LR pointers, LL pointers, ternary with each, and dual pivot).
  - The C++ library's `std::sort`, `std::stable_sort` and `std::sort_heap`.
  - Slow on purpose: Bozo, Stooge and Slow Sort.

Bucket Sort and Cube Sort are this app's own: the original has neither.

## How a sort ends

From its source repository (`CheckSorted` in `src/SortArray.cpp` at commit 5cfcaf7, read 2026-12-22): once a sort is
done, the program checks the result by comparing each bar with the one before it, from left to right. Each bar turns
green as it is checked, and the comparisons play their tones. Then the green clears. There is no other
celebration.

## What the page doesn't say

The page does not describe the end-of-sort sweep (see above), the input types, or any color other than red.
**Confirm those from the source repository** (<https://github.com/bingmann/sound-of-sorting>) before
treating them as facts about the original. Read the source to learn how it behaves, and never copy it
(see `specs/product-direction.md`, Credit and licensing).
