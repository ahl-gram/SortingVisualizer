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

## Bar heights

**Ruled (2026-12-23): a bar's height shows its own value and nothing else.** The tallest bar in the array a sort
starts from reaches the top, and the others are drawn to its scale. A bar changes height only when its own value
changes, so while a sort has written over its tallest bar and not yet written it back, the other bars stay as they
are.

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

**Provisional (2026-12-22): Rainbow and Neon light a bar at once** when it is compared or written, as in the Rainbow
mock-up. At the opening speed a step is over in 42 ms, so a color that fades in never gets there: neon green came out
tan. In Rainbow the flash then fades back into the bar's color. In Neon it goes out at once, because halfway from
green to pink is tan. Classic keeps the fades it has always had.

**Provisional (2026-12-22): the app opens in Rainbow** until someone picks another theme, so a newcomer gets the
flair right away, and fans pick Classic. This includes people who update from an older version.

**Ruled (2026-12-22): the theme button is in the top right corner**, across from the info button. It shows
`paintpalette` and opens a list of the three themes. While a sort runs it moves to the strip under the bars
(#31, below), and still works.

## The completion moment (#30)

**Ruled (2026-12-23): the sweep always plays at top speed**, whatever speed the sort ran at. In the
owner's words: "we always want that to play at top speed, regardless of what the speed was during the
sort." Ratified after build 19 on an iPhone.

**Provisional (2026-12-22): Rainbow and Neon finish with fireworks.** Sparks fly off the top of each bar as the
sweep passes. Then a closing chord plays (`specs/sound.md`) and fireworks burst in the empty space a finished sort
leaves above the short bars. They are gone a little over 2 seconds after the sweep. Picked from drawn mock-ups of
Rainbow, over a wave of hopping bars and a single glow. To check on a device: that it runs smoothly with 100
bars, and how it looks and sounds in Neon.

- Each burst's place depends on the free space above the bar beneath it, so none lands on a bar or off the screen.
- Pause ends the fireworks too, because there is nothing left to pause.

**Ruled (2026-12-22): Classic keeps the red sweep it has today**, and nothing more. The original also ends with one
sweep (`specs/the-original.md`).

**Ruled (2026-12-22): a tap ends the fireworks early**, so nobody has to wait to start the next sort.

**Ruled (2026-12-22): with Reduce Motion on, there are no sparks or fireworks.** The sweep and the chord still play.

**Provisional (2026-12-22):** the sweep is white in Rainbow, as in the mock-up, and in Neon too. The owner hasn't seen
Neon's yet.

## Room for the bars (#31)

**Ruled (2026-12-22): 2.0 gives the bars more of the screen by tucking the controls away while a sort
runs.** The bars are the product. In landscape, the title row and the control panel take more than half the
height.

**Ruled (2026-12-22): a slim strip takes their place**, one thin row under the bars with Pause, the speed slider
(#23) and the theme button. In the mock-up the bars went from 129 to 332 points high on a screen of 402. Two
others were turned down: controls floating over the bars, which hide the tallest bars at every finish, and
controls hidden until a tap.

- The full controls come back on Pause, and when the finish is over.
- While the strip shows, the sort's name stands in front of the counts, because the algorithm menu is hidden.

## Accessibility (#32)

**Proposed:** never show a bar's state by color alone, so colorblind users can follow it. Use
brightness, shape or a colorblind-safe palette as well. For VoiceOver, give a summary of the sort
(for example "Comparing positions 4 and 9, 37% sorted") instead of a label for every bar.

## Details

**Proposed (#38):** the algorithm description moves into a popover instead of a small scrolling
box.
