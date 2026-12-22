import Foundation

/// Mixes the tones playing now, sample by sample. Each tone fades in and out, and the more that play
/// the quieter each gets, so together they never pass `AppConstants.Audio.volume` and never click.
struct ToneMixer {
    private struct Tone {
        let radiansPerFrame: Float
        let fadeFrames: Int
        var length: Int
        var frame = 0

        /// 0 at both ends, 1 once faded in. A tone cut short still fades from wherever it is.
        var envelope: Float {
            min(1, Float(min(frame, length - frame)) / Float(fadeFrames))
        }

        var sample: Float {
            envelope * sin(radiansPerFrame * Float(frame))
        }
    }

    private let sampleRate: Double
    private var tones: [Tone] = []

    init(sampleRate: Double) {
        self.sampleRate = sampleRate
        // The audio thread must not wait on memory, so make room for every tone now
        tones.reserveCapacity(AppConstants.Audio.maxTones)
    }

    var toneCount: Int { tones.count }

    /// `duration` in seconds. Dropped if `maxTones` are already playing.
    mutating func start(frequency: Float, duration: Float) {
        let length = Int(Double(duration) * sampleRate)
        guard length > 0, tones.count < AppConstants.Audio.maxTones else { return }
        tones.append(Tone(
            radiansPerFrame: 2 * .pi * frequency / Float(sampleRate),
            fadeFrames: max(1, min(maxFadeFrames, length / 4)),
            length: length
        ))
    }

    /// Ends every tone within the longest fade.
    mutating func fadeOut() {
        for index in tones.indices {
            tones[index].length = min(tones[index].length, tones[index].frame + tones[index].fadeFrames)
        }
    }

    mutating func nextSample() -> Float {
        guard !tones.isEmpty else { return 0 }
        var total: Float = 0
        var playing: Float = 0
        for index in tones.indices {
            total += tones[index].sample
            playing += tones[index].envelope
            tones[index].frame += 1
        }
        tones.removeAll { $0.frame >= $0.length }
        // Counting a tone by its fade makes the volume glide as tones come and go
        return AppConstants.Audio.volume * total / max(1, playing)
    }

    private var maxFadeFrames: Int {
        Int(Double(AppConstants.Audio.maxFadeDuration) * sampleRate)
    }
}
