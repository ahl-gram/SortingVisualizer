# Product direction

**What the app is for, who it is for, and how it relates to the original.** Every other spec
works within this one. What the original does is recorded in `specs/the-original.md`.

## Goal

**Ruled (2026-12-21): the main goal is more downloads.** The original spread through videos people
shared, so features that get runs seen and shared count for the most (`specs/features.md`).

## Faithful in spirit, built upon

**Ruled (2026-12-21): the Sound of Sorting is the inspiration, not a template.** In the owner's
words: "we want to build upon it so we're faithful to it but still adding surprise and delight to
the app."

**Ruled (2026-12-21): two audiences.** Again in the owner's words, the app should "appeal to both
types of target audience: people who have seen the youtube videos of the original and people who
have never seen them and need extra color, sound, or pizzazz to want to stay and watch bars being
sorted."

Themes keep both audiences happy (`specs/look-and-feel.md`). A **Classic** theme is a clean nod to
the original. Rainbow and Neon add the color, motion and sounds of their own that newcomers need to
stay and watch.

## The recognizable core

**Ruled (2026-12-21).** These are what someone who knows the original videos recognizes. Do not
change them without a new ruling. Everything outside this list is open to improvement.

1. **Pitch follows value.** A taller bar plays a higher tone.
2. **Comparisons make the sound**, which gives the chirping texture. Radix and bucket sort are an
   exception, as in the original. So are written values and Cube Sort filing a bar into its bucket,
   which are our own (`specs/sound.md`).
3. **At high speed the tones run together** into the dense sound the videos are known for.
4. **Bars on a dark background**, so the shape of the algorithm reads at a glance.
5. **Slow down, speed up, and Step** one operation at a time.
6. **The original's set of algorithms**, which the app grows toward (`specs/features.md`).

**Open to improvement:** color, glow, motion, the waveform (already changed, see `specs/sound.md`),
effects, the completion moment, themes, and anything new.

## Flair never hides the algorithm

**Proposed:** flair may celebrate and decorate, but it never hides a comparison or a swap. The
original is "primarily an educational tool", and seeing which bars are being compared is what
people come for. During a sort, effects stay ambient. The completion moment is where the app can go
all out.

## Where the app is not yet at the core

Each gap between the app and this core is a GitHub issue labeled `core`: #16 (comparisons make the
sound), #17 (tones run together), #18 (Step) and #19 (the original's algorithms).

## Credit and licensing

**Ruled (2026-12-21): credit the original and its algorithms.** The About screen credits Timo
Bingmann and links the page, and so does the README. The App Store description credits it too, from
1.3.0 (#35).

**Required:** the original is GPLv3, and some of its algorithms are by other authors under their own
licenses. This app is MIT-licensed and sold on the App Store. **Write every algorithm from its
description, and never port code from the original's source**, including `SortAlgo.cpp`. Re-creating
how the original looks and sounds is fine. Copying its code is not.

**Ruled (2026-12-21):** do not use "Sound of Sorting" as the app's name. Before mentioning it in store
metadata (keywords, subtitle), check Apple's App Store Review Guidelines on using third-party
names (#35).
