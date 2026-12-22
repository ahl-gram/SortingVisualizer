import Foundation

/// Mixes the tones playing now, sample by sample. Each tone fades in and out, and the more that play
/// the quieter each gets, so together they never pass their instrument's volume and never click.
struct ToneMixer {
    private struct Tone {
        let instrument: Instrument
        let wave: Waveform
        let cyclesPerFrame: Double
        let secondsPerFrame: Float
        let attackFrames: Float
        let releaseFrames: Float
        /// How many frames a ringing tone takes to fall to about a third of its loudness.
        let decayFrames: Float?
        let length: Int
        /// Below 0 until the tone starts
        var frame: Int
        /// Set once the tone has been told to stop early.
        var cut: (start: Int, frames: Int)?

        var isWaiting: Bool { frame < 0 }

        var isOver: Bool {
            frame >= length || cut.map { frame >= $0.start + $0.frames } ?? false
        }

        /// 0 at both ends. A tone cut short still fades from wherever it is.
        var envelope: Float {
            guard !isWaiting else { return 0 }
            var level = min(1, Float(frame) / attackFrames, Float(length - frame) / releaseFrames)
            if let decayFrames { level *= exp(-Float(frame) / decayFrames) }
            if let cut { level *= max(0, 1 - Float(frame - cut.start) / Float(cut.frames)) }
            return level
        }

        var sample: Float {
            wave.sample(cycles: cyclesPerFrame * Double(frame), seconds: secondsPerFrame * Float(frame))
        }
    }

    private let sampleRate: Double
    private var tones: [Tone] = []

    init(sampleRate: Double) {
        self.sampleRate = sampleRate
        // The audio thread must not wait on memory or long sums, so make room for every tone and work out the waves now
        tones.reserveCapacity(AppConstants.Audio.maxTones)
        SquareWave.prepare()
    }

    var toneCount: Int { tones.count }

    /// Starts after `delay` seconds. Dropped if `maxTones` are already playing.
    mutating func start(frequency: Float, instrument: Instrument = .sine, shape: ToneShape, delay: Float = 0) {
        let length = frames(shape.length)
        guard length > 0, tones.count < AppConstants.Audio.maxTones else { return }
        tones.append(Tone(
            instrument: instrument,
            wave: instrument.waveform(frequency: frequency),
            cyclesPerFrame: Double(frequency) / sampleRate,
            secondsPerFrame: Float(1 / sampleRate),
            attackFrames: Float(max(1, frames(shape.attack))),
            releaseFrames: Float(max(1, frames(shape.release))),
            decayFrames: shape.decay.map { Float(max(1, frames($0))) },
            length: length,
            frame: -frames(delay)
        ))
    }

    /// Ends every tone within the longest fade, and drops those that haven't started.
    mutating func fadeOut() {
        tones.removeAll(where: \.isWaiting)
        let fade = frames(AppConstants.Audio.maxFadeDuration)
        for index in tones.indices where tones[index].cut == nil {
            tones[index].cut = (tones[index].frame, fade)
        }
    }

    mutating func nextSample() -> Float {
        guard !tones.isEmpty else { return 0 }
        var total: Float = 0
        var playing: Float = 0
        for index in tones.indices {
            let envelope = tones[index].envelope
            total += tones[index].instrument.volume * envelope * tones[index].sample
            playing += envelope
            tones[index].frame += 1
        }
        tones.removeAll(where: \.isOver)
        // Counting a tone by its fade makes the volume glide as tones come and go
        return total / max(1, playing)
    }

    private func frames(_ seconds: Float) -> Int {
        Int(Double(seconds) * sampleRate)
    }
}
