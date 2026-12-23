# Sound

**What the app sounds like, and why.** The core items this spec serves (pitch follows value,
comparisons make the sound, tones run together at speed) are ruled in `specs/product-direction.md`.
How the code plays a tone, and the tests that pin it, are in `CLAUDE.md`.

## The tone

**Ruled (2026-12-22): Classic plays a soft sine wave, not the original's triangle wave with an ADSR
envelope.** The owner prefers the softer sound. This is a deliberate departure from the original.

**Provisional (2026-12-22), #20: each theme has its own instrument.** Neon sounds like an old 8-bit game, and
Rainbow like a marimba. In the owner's words: "Instead of playing with the pitch, could we use a different
waveform? Classic stays with sine. Could we have Neon sound like an old 8-bit? And Rainbow could sound like a
piano?" Both were chosen from sample clips. Neither has been heard in the app or on an iPhone.

- **Marimba instead of piano:** a generated piano was turned down ("the piano doesn't [sound] very authentic"). Marimba was
  then picked over recorded piano notes and a music box. Its notes are naturally short, which suits fast sorting,
  and the app can generate them.
- **The instruments are equally loud.** The clips were matched for loudness, so the choice was about the sound
  alone.

Whatever changes in this spec keeps the click-free tones and the audio session that `CLAUDE.md`'s
Tests section describes (`ToneMixerTests`, `InstrumentTests`, `AudioManagerTests`).

## What makes a tone (#16)

**Ruled (2026-12-21), core:** tones come from **comparisons**. Each compared bar plays a tone at its
value's pitch.

**Ruled (2026-12-21), core:** **radix and bucket sort** also play a tone when a bar is distributed,
as in the original, pitched by the bar's value like every other tone, not by its bucket number.

**Ruled (2026-12-23):** Cube Sort also plays a tone when a bar is filed into its bucket. The owner
chose to "keep the tone" with a build to try in the simulator. Ratified after build 19 on an iPhone.

**Ruled (2026-12-21): a written value also plays a tone**, at its own pitch, so merge and radix sort
have no silent stretches. This is a deliberate departure from the original, where only comparisons
sound.

**Ruled (2026-12-21):** swaps and marking a bar sorted play no tone. The completion sweep keeps its
tones.

**Provisional (2026-12-22), #30:** in Rainbow and Neon, a chord in the theme's own instrument follows the sweep. In the
mock-up it was C major, its six notes started one after another, and it rang for almost 2 seconds. Classic plays
no chord. The chord rings for as long at Short, Medium and Long, and in Neon the 8-bit notes die away too. The owner hasn't
heard Neon's yet.

## Pitch

**Ruled (2026-12-21), core:** pitch follows value, higher for a taller bar.

**Ruled (2026-12-22), #20: the pitch is smooth and continuous in every theme**, like the original. The owner
chose instruments over snapping the pitch to a musical scale.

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

**Ruled (2026-12-22): the app opens on Medium**, so sound is on from the first sort. The silent switch
still silences it. Once settings are remembered (#94), this applies only until someone changes it.

**Ruled (2026-12-22):** the lengths are about 30, 100 and 300 ms, ratified with the pitch range above.

**Provisional (2026-12-22), #20: the marimba rings longer than its setting's plain tone**, because a struck note is
quiet for most of its length: about 120, 350 and 700 ms. Medium is the clip the owner chose. Short and Long are
worked out from it and haven't been heard by the owner.
