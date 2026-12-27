import Foundation
import Testing
@testable import SortingVisualizerApp

/// What each theme's tones sound like, measured on mixed samples (`specs/sound.md`).
struct InstrumentTests {
    private static let sampleRate: Float = 48_000
    private static let settings: [SoundSetting] = [.short, .medium, .long]

    @Test func theSineIsAPureTone() {
        let samples = Self.oneTone(.sine, frequency: 480, seconds: 0.1)

        #expect(Self.harmonicLevels(of: samples, frequency: 480, upTo: 5).dropFirst().allSatisfy { $0 < 0.01 })
    }

    @Test func eightBitIsASquareWave() {
        let samples = Self.oneTone(.eightBit, frequency: 480, seconds: 0.1)

        // A square wave has only the odd harmonics, each as strong as one over its number
        let levels = Self.harmonicLevels(of: samples, frequency: 480, upTo: 7)
        for (index, level) in levels.enumerated() {
            let harmonic = index + 1
            let expected = harmonic.isMultiple(of: 2) ? 0 : 1 / Float(harmonic)
            #expect(abs(level - expected) < 0.02, "harmonic \(harmonic)")
        }
    }

    /// Harmonics past half the sample rate would fold back as notes that were never played.
    @Test(arguments: [240, 480, 1200] as [Float])
    func eightBitStaysClearOfTheHighestFrequencies(frequency: Float) {
        let samples = Self.oneTone(.eightBit, frequency: frequency, seconds: 0.1)

        for high in stride(from: Float(15_000), to: 24_000, by: 240) {
            #expect(samples.level(of: high, sampleRate: Double(Self.sampleRate)) < 0.002, "\(high) Hz")
        }
    }

    @Test func theMarimbaIsStruckAndDiesAway() throws {
        let samples = Self.oneTone(.marimba, frequency: 480, seconds: 0.35)

        let start = samples.prefix(1440).map(abs).max() ?? 0
        let middle = samples[7200..<8640].map(abs).max() ?? 0
        let end = samples[12_000..<13_440].map(abs).max() ?? 0
        #expect(start > 2.5 * middle)
        #expect(middle > 2 * end)
        #expect(end > 0)
        let loudest = try #require(samples.indices.max { abs(samples[$0]) < abs(samples[$1]) })
        #expect(loudest < 480, "a struck note is loudest within its first hundredth of a second")
    }

    /// 60 tones of many pitches, about as fast as the app plays them.
    @Test func theInstrumentsAreEquallyLoud() {
        let loudness = Instrument.allCases.map { Self.loudness(of: Self.manyTones($0, setting: .medium, count: 60, gap: 0.04)) }

        for (instrument, level) in zip(Instrument.allCases, loudness) {
            #expect(abs(level - loudness[0]) < 1, "\(instrument): \(level) against \(loudness[0])")
        }
    }

    @Test func theSineKeepsTheVolumeItWasApprovedAt() {
        #expect(Instrument.sine.volume == 0.5)
    }

    @Test(arguments: Instrument.allCases, [1, 5, 24, 60])
    func howeverManyTonesPlayTheTotalStaysWithinTheInstrumentsVolume(_ instrument: Instrument, tonesPerSecond: Int) {
        let samples = Self.manyTones(instrument, setting: .long, count: 60, gap: 1 / Float(tonesPerSecond), limit: 2)

        #expect(instrument.volume < 1)
        #expect(samples.peak <= instrument.volume + 0.001)
        #expect(samples.peak > instrument.volume / 2)
    }

    @Test(arguments: Instrument.allCases, settings)
    func aToneStartsAndEndsSilent(_ instrument: Instrument, setting: SoundSetting) throws {
        var mixer = ToneMixer(sampleRate: Double(Self.sampleRate))
        let shape = instrument.shape(for: setting)
        mixer.start(frequency: 1325, instrument: instrument, shape: shape)

        let samples = mixer.render(seconds: shape.length)

        #expect(try #require(samples.first) == 0)
        #expect(abs(try #require(samples.last)) < 0.005)
        #expect(mixer.toneCount == 0)
    }

    /// A tone's own wave sets how far neighboring samples may move. A square wave's edges are too steep
    /// to tell from a click, so 8-bit is held to its silent start and end instead.
    @Test(arguments: [Instrument.sine, .marimba], [5, 24, 60])
    func tonesPilingUpNeverClick(_ instrument: Instrument, tonesPerSecond: Int) {
        let samples = Self.manyTones(instrument, setting: .long, count: 60, gap: 1 / Float(tonesPerSecond), limit: 2)

        let wave = 2 * Float.pi * AppConstants.Audio.maxFrequency / Self.sampleRate
        let steepestOvertones: Float = instrument == .marimba ? 2.7 : 1
        #expect(samples.largestJump <= 1.1 * instrument.volume * wave * steepestOvertones)
    }

    @Test(arguments: Instrument.allCases, [0.001, 0.02, 0.1] as [Float])
    func turningSoundOffFadesAnyInstrumentOutSmoothly(_ instrument: Instrument, after seconds: Float) {
        var mixer = ToneMixer(sampleRate: Double(Self.sampleRate))
        // Slow enough that even a square wave holds level while the fade is measured
        mixer.start(frequency: 5, instrument: instrument, shape: instrument.shape(for: .long))
        let before = mixer.render(seconds: seconds)

        mixer.fadeOut()
        let after = mixer.render(seconds: AppConstants.Audio.maxFadeDuration)

        #expect(mixer.toneCount == 0)
        #expect(([before.last ?? 0] + after + [0]).largestJump <= 0.02)
    }

    @Test(arguments: Instrument.allCases)
    func aLongerSettingRingsLonger(_ instrument: Instrument) {
        let lengths = Self.settings.map { instrument.shape(for: $0).length }

        #expect(lengths[0] < lengths[1])
        #expect(lengths[1] < lengths[2])
    }

    /// The clip the owner chose the marimba from.
    @Test func theMarimbasMediumIsTheOneThatWasChosen() {
        let shape = Instrument.marimba.shape(for: .medium)

        #expect(shape.length == 0.35)
        #expect(shape.decay == 0.09)
    }

    /// At top speed a comparison plays a tone every 12.5 ms.
    @Test(arguments: Instrument.allCases)
    func noTonesAreDroppedAtTopSpeed(_ instrument: Instrument) {
        let gap = AppConstants.Animation.baseDelay / UInt64(AppConstants.Animation.maxAnimationSpeed) / 2
        let tonesAtOnce = instrument.shape(for: .long).length / (Float(gap) / 1_000_000_000)

        #expect(tonesAtOnce < Float(AppConstants.Audio.maxTones))
    }

    // MARK: - Rendering

    private static func oneTone(_ instrument: Instrument, frequency: Float, seconds: Float) -> [Float] {
        var mixer = ToneMixer(sampleRate: Double(sampleRate))
        mixer.start(frequency: frequency, instrument: instrument, shape: instrument.shape(for: .medium))
        return mixer.render(seconds: seconds)
    }

    private static func manyTones(_ instrument: Instrument, setting: SoundSetting, count: Int, gap: Float, limit: Float = 10) -> [Float] {
        var mixer = ToneMixer(sampleRate: Double(sampleRate))
        let tones = min(count, Int(limit / gap))
        return (0..<tones).flatMap { index in
            mixer.start(frequency: 233 + Float(index * 397 % 1092), instrument: instrument, shape: instrument.shape(for: setting))
            return mixer.render(seconds: gap)
        }
    }

    /// Each harmonic's level against the first.
    private static func harmonicLevels(of samples: [Float], frequency: Float, upTo count: Int) -> [Float] {
        let levels = (1...count).map { samples.level(of: Float($0) * frequency, sampleRate: Double(sampleRate)) }
        return levels.map { $0 / levels[0] }
    }

    /// In LUFS, as broadcasters measure it: two filters that hear as the ear does, then the average power (ITU-R BS.1770, at 48 kHz).
    private static func loudness(of samples: [Float]) -> Double {
        let shelved = filtered(samples.map(Double.init), b: [1.53512485958697, -2.69169618940638, 1.19839281085285], a: [-1.69065929318241, 0.73248077421585])
        let weighted = filtered(shelved, b: [1, -2, 1], a: [-1.99004745483398, 0.99007225036621])
        return -0.691 + 10 * log10(weighted.map { $0 * $0 }.reduce(0, +) / Double(weighted.count))
    }

    private static func filtered(_ input: [Double], b: [Double], a: [Double]) -> [Double] {
        var (x1, x2, y1, y2) = (0.0, 0.0, 0.0, 0.0)
        return input.map { x in
            let y = b[0] * x + b[1] * x1 + b[2] * x2 - a[0] * y1 - a[1] * y2
            (x2, x1, y2, y1) = (x1, x, y1, y)
            return y
        }
    }
}
