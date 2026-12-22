import Foundation
import Testing
@testable import SortingVisualizerApp

struct ToneMixerTests {
    private static let sampleRate = 48_000.0
    private static let duration: Float = 0.1
    private static let volume = AppConstants.Audio.volume
    private static let frequencies: [Float] = [240, 480, 720, 1200]
    /// The steepest a full-volume tone at the highest pitch moves between samples, with a little room for the fades.
    private static let steepestStep = 1.1 * volume * 2 * .pi * AppConstants.Audio.maxFrequency / Float(sampleRate)

    @Test func aToneAlonePlaysAtFullVolume() {
        var mixer = ToneMixer(sampleRate: Self.sampleRate)
        mixer.start(frequency: 440, duration: Self.duration)

        let peak = mixer.render(seconds: Self.duration).peak

        #expect(abs(peak - Self.volume) < 0.01)
    }

    @Test func overlappingTonesAllSoundEachAtItsShareOfTheVolume() {
        var mixer = ToneMixer(sampleRate: Self.sampleRate)
        for frequency in Self.frequencies {
            mixer.start(frequency: frequency, duration: Self.duration)
        }
        _ = mixer.render(seconds: 0.025)

        let samples = mixer.render(seconds: 0.05)

        for frequency in Self.frequencies {
            let level = samples.level(of: frequency, sampleRate: Self.sampleRate)
            #expect(abs(level - Self.volume / Float(Self.frequencies.count)) < 0.01, "\(frequency) Hz")
        }
    }

    @Test(arguments: [1, 2, 5, 12, 24, 60])
    func howeverManyTonesPlayTheTotalStaysWithinTheVolumeAndNeverClicks(tonesPerDuration: Int) {
        var mixer = ToneMixer(sampleRate: Self.sampleRate)
        let gap = Self.duration / Float(tonesPerDuration)
        let samples = (0..<200).flatMap { index in
            mixer.start(frequency: 233 + Float(index * 397 % 1092), duration: Self.duration)
            return mixer.render(seconds: gap)
        } + mixer.render(seconds: Self.duration)

        #expect(samples.peak <= Self.volume + 0.001)
        #expect(samples.largestJump <= Self.steepestStep)
        #expect(mixer.toneCount == 0)
        #expect(mixer.nextSample() == 0)
    }

    @Test(arguments: [0.004, 0.01, 0.03, 0.3] as [Float])
    func aToneOfAnyLengthStartsAndEndsSilent(duration: Float) throws {
        var mixer = ToneMixer(sampleRate: Self.sampleRate)
        mixer.start(frequency: 440, duration: duration)

        let samples = mixer.render(seconds: duration)

        let fadeFrames = min(AppConstants.Audio.maxFadeDuration, duration / 4) * Float(Self.sampleRate)
        let oneFadeStep = Self.volume / fadeFrames + 0.0001
        #expect(abs(try #require(samples.first)) <= oneFadeStep)
        #expect(abs(try #require(samples.last)) <= oneFadeStep)
        #expect(samples.largestJump <= Self.steepestStep)
        #expect(mixer.toneCount == 0)
    }

    @Test func aToneTooManyIsDroppedRatherThanCuttingAnotherOff() {
        var mixer = ToneMixer(sampleRate: Self.sampleRate)
        for _ in 0...AppConstants.Audio.maxTones {
            mixer.start(frequency: 440, duration: Self.duration)
        }

        #expect(mixer.toneCount == AppConstants.Audio.maxTones)
    }

    /// 0.004 s in, the tones are still fading in.
    @Test(arguments: [0.004, 0.05, 0.095] as [Float])
    func turningSoundOffFadesEveryToneOutWithoutAClick(after seconds: Float) {
        var mixer = ToneMixer(sampleRate: Self.sampleRate)
        for frequency in Self.frequencies {
            mixer.start(frequency: frequency, duration: Self.duration)
        }
        let before = mixer.render(seconds: seconds)

        mixer.fadeOut()
        let after = mixer.render(seconds: AppConstants.Audio.maxFadeDuration)

        #expect(mixer.toneCount == 0)
        #expect((before + after + [0]).largestJump <= Self.steepestStep)
    }
}

private extension ToneMixer {
    mutating func render(seconds: Float) -> [Float] {
        (0..<Int((seconds * 48_000).rounded())).map { _ in nextSample() }
    }
}
