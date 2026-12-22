# Look and feel

**What the app looks like and how it moves.** The core item this spec serves (bars on a dark
background) and the rule that flair never hides the algorithm are in `specs/product-direction.md`.
How a theme sounds is in `specs/sound.md`.

## A polished iOS app

**Ruled (2026-12-21):** the app keeps the look and feel of a polished, modern iOS app: Liquid Glass
controls, smooth motion, haptics. Being faithful to the original never means making it look like
2013 desktop software.

## Icons: SF Symbols

**Ruled (2026-12-21): SF Symbols are the app's icon system.** Every icon in the interface is an SF
Symbol, not an emoji or a custom image, so icons match the system's weight, scale with Dynamic Type
and fit Liquid Glass. The app icon itself is outside this rule.

**Ruled (2026-12-21), #33:** the slider labels are `chart.bar.fill` for array size and `hare.fill`
for speed, one symbol per slider.

**Ruled (2026-12-21), #21:** the sound control's label is `speaker.wave.2.fill`.

## Bar colors

**Ruled (2026-12-22): a blue bar is in its final place, in every sort.** A sort that can't tell a bar
is final until the end, such as Insertion Sort, shows no blue until then.

**Ruled (2026-12-22): About explains the bar colors.** In the owner's words: "We should add a section
in About explaining what the different colors of the bars mean."

## Themes (#20)

**Ruled (2026-12-21): there is a Classic theme and there are enhanced themes.** This is how the app
serves both audiences.

- **Classic** is a clean nod to the original: white bars on a dark background, smooth pitch, and
  minimal effects. **Proposed:** a bar turns red for the step it is read or written, as in the
  original, softened into a glow so it fits the Liquid Glass look.
- **Enhanced themes** add color, glow and motion, and their sound snaps to a musical scale.
  **Proposed examples:** a neon theme, and a rainbow theme where each bar's color comes from its
  value, so the rainbow comes together as the array sorts.

**Proposed:** an enhanced theme is the default, so a newcomer gets the flair right away, and fans
pick Classic.

## The completion moment (#30)

**Provisional (2026-12-22): the sweep always plays at top speed**, whatever speed the sort ran at. In the
owner's words: "we always want that to play at top speed, regardless of what the speed was during the
sort."

**Proposed:** the end of a sort is where the app goes all out: the sweep, a burst of color, a
closing chord. Whether and how the original does a final sweep is not on its page; see
`specs/the-original.md`.

## Room for the bars (#31)

**Proposed:** the bars are the product, so they get most of the screen. Today the title row and
the control panel take more than half the height in landscape. The controls could collapse into a
drawer while a sort runs, and come back with a tap.

## Accessibility (#32)

**Proposed:** never show a bar's state by color alone, so colorblind users can follow it. Use
brightness, shape or a colorblind-safe palette as well. For VoiceOver, give a summary of the sort
(for example "Comparing positions 4 and 9, 37% sorted") instead of a label for every bar.

## Details

**Proposed (#38):** the algorithm description moves into a popover instead of a small scrolling
box.
