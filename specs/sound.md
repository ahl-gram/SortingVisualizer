# Sound

**What the app sounds like, and why.** The core items this spec serves (pitch follows value,
comparisons make the sound, tones run together at speed) are ruled in `specs/product-direction.md`.
How the code plays a tone, and the tests that pin it, are in `CLAUDE.md`.

## The tone

**Ruled (2026-12-21): a soft sine wave, not the original's triangle wave with an ADSR envelope.**
The owner prefers the softer sound. This is a deliberate departure from the original.

Whatever changes in this spec keeps the click-free tones and the audio session that `CLAUDE.md`'s
Tests section describes (`ToneMixerTests`, `AudioManagerTests`).

## What makes a tone (#16)

**Ruled (2026-12-21), core:** tones come from **comparisons**. Each compared bar plays a tone at its
value's pitch.

**Ruled (2026-12-21), core:** **radix and bucket sort** also play a tone when a bar is distributed,
as in the original, pitched by the bar's value like every other tone, not by its bucket number.

**Provisional (2026-12-22):** Cube Sort also plays a tone when a bar is filed into its bucket. The owner
chose to "keep the tone" with a build to try in the simulator. Not yet heard on an iPhone.

**Ruled (2026-12-21): a written value also plays a tone**, at its own pitch, so merge and radix sort
have no silent stretches. This is a deliberate departure from the original, where only comparisons
sound.

**Ruled (2026-12-21):** swaps and marking a bar sorted play no tone. The completion sweep keeps its
tones.

## Pitch

**Ruled (2026-12-21), core:** pitch follows value, higher for a taller bar.

**Provisional (2026-12-21), #20:** the **Classic** theme keeps a **smooth, continuous pitch**, like the
original. The **enhanced themes snap pitch to a musical scale** (for example pentatonic), so every
run sounds musical.

**Ruled (2026-12-22): tones run from 233 Hz to 1,325 Hz.** That is as wide in Hz as the original's
120–1,212 Hz, but starts higher, because a sine wave has no overtones and low tones may be hard to
hear on an iPhone speaker. Ratified after listening to build 17 on an iPhone: "Sound is good on this
build."

## Tones running together (#17)

**Ruled (2026-12-21), core:** at high speed the tones run together into a dense sound.

**Ruled (2026-12-21):** overlapping tones are **mixed**, and each gets quieter as more play, as in the
original, in place of a one-at-a-time queue. Build it with failing tests first and keep the
click-free contract above.

## Sound Sustain (#21)

**Ruled (2026-12-21):** one control turns sound off or sets how long each tone lasts: **Off, Short,
Medium, Long**, as segments in a single row that replaces the Sound Effects switch. The original has a
slider. Its symbol is in `specs/look-and-feel.md`.

**Ruled (2026-12-21): the app opens on Medium**, so sound is on from the first sort. The silent switch
still silences it.

**Ruled (2026-12-22):** the lengths are about 30, 100 and 300 ms, ratified with the pitch range above.
