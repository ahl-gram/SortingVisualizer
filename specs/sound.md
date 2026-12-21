# Sound

**What the app sounds like, and why.** The core items this spec serves (pitch follows value,
comparisons make the sound, tones run together at speed) are ruled in `specs/product-direction.md`.
How the code plays a tone, and the tests that pin it, are in `CLAUDE.md`.

## The tone

**Ruled (2026-12-21): a soft sine wave, not the original's triangle wave with an ADSR envelope.**
The owner prefers the softer sound. This is a deliberate departure from the original.

Whatever changes in this spec keeps the click-free tones and the audio session that `CLAUDE.md`'s
Tests section describes (`ToneLengthTests`, `ToneQueueTests`, `AudioManagerTests`).

## What makes a tone (#16)

**Ruled (2026-12-21), core:** tones come from **comparisons**. Each compared bar plays a tone at its
value's pitch.

**Ruled (2026-12-21), core:** **radix and bucket sort** also play a tone when a bar is distributed,
as in the original. **Proposed:** pitch that tone by the bar's value, like every other tone. Today
it's pitched by bucket number.

**Proposed:** swaps, merge writes and marking a bar sorted play no tone during the sort. This
follows from the core rule, but it changes what current users hear, so confirm it on a device before
building it.

## Pitch

**Ruled (2026-12-21), core:** pitch follows value, higher for a taller bar.

**Provisional (2026-12-21), #20:** the **Classic** theme keeps a **smooth, continuous pitch**, like the
original. The **enhanced themes snap pitch to a musical scale** (for example pentatonic), so every
run sounds musical.

**Proposed: tune the pitch range by ear on a device.** The original uses
120–1,212 Hz. Today the app uses 233–932 Hz. A sine wave has no overtones, so low tones may be hard
to hear on an iPhone speaker. Widen the range toward the original's only as far as it still sounds
good on the phone.

## Tones running together (#17)

**Ruled (2026-12-21), core:** at high speed the tones run together into a dense sound.

**Proposed:** mix tones that overlap and scale the volume by how many are playing, as the original
does, in place of today's one-at-a-time queue. This reopens the click-free tone work, so build it
with failing tests first and keep the click-free contract above.

## Sound Sustain (#21)

**Ruled (2026-12-21):** the app gets a Sound Sustain control for how long each tone lasts, as the
original has. Its range, its default and where it sits on screen are not ruled yet.
