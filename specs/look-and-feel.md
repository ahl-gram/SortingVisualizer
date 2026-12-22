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

**Ruled (2026-12-22): a bar is marked finished only in its final place, in every sort and every theme.** A
sort that can't tell a bar is final until the end, such as Insertion Sort, marks none until then. The mark is
blue in Classic and Neon, and a glow in Rainbow (Themes, below).

**Ruled (2026-12-22): About explains the bar colors.** In the owner's words: "We should add a section
in About explaining what the different colors of the bars mean." The colors differ by theme, so it explains
the theme in use.

## Themes (#20)

**Ruled (2026-12-22): three themes, Classic, Rainbow and Neon.** Classic is the nod to the original, and the
other two add color, glow and motion. This is how the app serves both audiences. How each one sounds is in
`specs/sound.md`.

| | waiting | compared | given a new value | in its final place |
|---|---|---|---|---|
| **Classic** | white | green | purple | blue |
| **Rainbow** | a color from its height | white flash | white flash | a soft, steady glow in its own color |
| **Neon** | hot pink, glowing | neon green | neon purple | electric blue |

- **Classic. Ruled (2026-12-22):** it keeps the colors the app already has, with minimal effects. The original's
  red for every bar touched was offered and turned down. Green and purple tell a comparison from a write.
- **Rainbow. Provisional (2026-12-22):** the rainbow comes together as the array sorts. Green, purple and blue
  are part of the rainbow, so what is happening to a bar shows as brightness instead. To check on a device:
  whether the glow can be seen on 100 thin bars.
- **Neon. Provisional (2026-12-22):** the colors mean what they mean in Classic. To check on a device: whether
  purple stands out against pink.

**Provisional (2026-12-22): the app opens in Rainbow** until someone picks another theme, so a newcomer gets the
flair right away, and fans pick Classic. This includes people who update from an older version.

**Ruled (2026-12-22): the theme button is in the top right corner**, across from the info button. It shows
`paintpalette` and opens a list of the three themes. It works while a sort runs.

## The completion moment (#30)

**Provisional (2026-12-22): the sweep always plays at top speed**, whatever speed the sort ran at. In the
owner's words: "we always want that to play at top speed, regardless of what the speed was during the
sort."

**Ruled (2026-12-22): 2.0 brings a bigger finish**, in each theme's own colors and sound.

**Proposed:** what it looks and sounds like, for example the sweep, a burst of color and a closing chord. The
owner picks from mock-ups. Whether and how the original does a final sweep is not on its page; see
`specs/the-original.md`.

## Room for the bars (#31)

**Ruled (2026-12-22): 2.0 gives the bars more of the screen by tucking the controls away while a sort
runs.** The bars are the product. Today the title row and the control panel take more than half the height in
landscape.

**Proposed:** what stays on screen, and how the controls come back, for example with a tap. The owner picks from
mock-ups. Pause, the speed slider (#23) and the theme button all work during a sort, so each must stay within
reach.

## Accessibility (#32)

**Proposed:** never show a bar's state by color alone, so colorblind users can follow it. Use
brightness, shape or a colorblind-safe palette as well. For VoiceOver, give a summary of the sort
(for example "Comparing positions 4 and 9, 37% sorted") instead of a label for every bar.

## Details

**Proposed (#38):** the algorithm description moves into a popover instead of a small scrolling
box.
