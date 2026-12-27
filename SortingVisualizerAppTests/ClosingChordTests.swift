import Foundation
import Testing
@testable import SortingVisualizerApp

/// The chord after the sweep (`specs/sound.md`), measured on samples rendered offline.
struct ClosingChordTests {
    private static let notes: [Float] = [261.63, 329.63, 392, 523.25, 659.26, 1046.5]

    private static func audio(_ instrument: Instrument, sound: SoundSetting = .medium) -> AudioManager {
        let audio = AudioManager.muted()
        audio.setSound(sound)
        audio.setInstrument(instrument)
        return audio
    }

    @Test(arguments: [Instrument.eightBit, .marimba])
    func theChordHasAllSixNotes(_ instrument: Instrument) throws {
        let audio = Self.audio(instrument)
        audio.playClosingChord()
        _ = try audio.renderedSamples(seconds: 0.25)
        let samples = try audio.renderedSamples(seconds: 0.5)

        // A C major chord has no A
        let silence = samples.level(of: 440, sampleRate: audio.sampleRate)
        for note in Self.notes {
            #expect(samples.level(of: note, sampleRate: audio.sampleRate) > 5 * max(silence, 0.001), "\(note) Hz")
        }
    }

    /// In sines, because the marimba's lowest note has an overtone right beside the highest note.
    @Test func theNotesStartOneAfterAnother() throws {
        let audio = Self.audio(.sine)
        audio.playClosingChord()
        let first = try audio.renderedSamples(seconds: 0.034)
        _ = try audio.renderedSamples(seconds: 0.15)
        let all = try audio.renderedSamples(seconds: 0.034)

        #expect(first.level(of: 261.63, sampleRate: audio.sampleRate) > 0.1)
        #expect(first.level(of: 1046.5, sampleRate: audio.sampleRate) < 0.05)
        #expect(all.level(of: 1046.5, sampleRate: audio.sampleRate) > 0.05)
    }

    @Test(arguments: [Instrument.eightBit, .marimba])
    func theChordRingsForAlmostTwoSecondsWithinItsVolume(_ instrument: Instrument) throws {
        let audio = Self.audio(instrument)
        audio.playClosingChord()
        let ringing = try (0..<18).map { _ in try audio.renderedSamples(seconds: 0.1) }
        _ = try audio.renderedSamples(seconds: 0.2)
        let after = try audio.renderedSamples(seconds: 0.05)

        #expect(ringing.allSatisfy { $0.peak > 0 })
        #expect(ringing.allSatisfy { $0.peak <= instrument.volume + 0.001 })
        #expect(ringing[17].peak < ringing[3].peak / 3)
        #expect(after.peak == 0)
    }

    @Test func thereIsNoChordWithSoundOff() throws {
        let audio = Self.audio(.marimba, sound: .off)
        audio.playClosingChord()

        #expect(!audio.audioEngine.isRunning)
    }

    /// Notes that were still waiting to start must not start after that.
    @Test func turningSoundOffSilencesTheWholeChord() throws {
        let audio = Self.audio(.marimba)
        audio.playClosingChord()
        let before = try audio.renderedSamples(seconds: 0.04)

        audio.setSound(.off)
        _ = try audio.renderedSamples(seconds: 0.02)
        let after = try audio.renderedSamples(seconds: 0.3)

        #expect(before.peak > 0)
        #expect(after.peak == 0)
    }
}
