import AVFoundation
import Testing
@testable import SortingVisualizerApp

@MainActor
@Suite(.serialized)
struct AudioManagerTests {
    @Test func usesTheAmbientCategorySoOtherAppsKeepPlaying() {
        _ = AudioManager()

        #expect(AVAudioSession.sharedInstance().category == .ambient)
    }

    @Test func asksForShortBuffersSoQuickTonesKeepTheirRhythm() {
        _ = AudioManager()

        #expect(AVAudioSession.sharedInstance().preferredIOBufferDuration == AppConstants.Audio.bufferDuration)
    }

    @Test func aNewManagerLeavesTheAudioHardwareAloneUntilItPlaysATone() {
        let audio = AudioManager()

        #expect(!audio.audioEngine.isRunning)
    }

    @Test func playingAToneRestartsAnEngineTheSystemStopped() {
        let audio = AudioManager.muted()
        audio.setAudioEnabled(true)
        audio.audioEngine.stop()

        audio.playTone(forValue: AppConstants.BarGeneration.minHeight)

        #expect(audio.audioEngine.isRunning)
    }

    @Test func aMutedManagerStillPlaysItsTones() {
        let audio = AudioManager.muted()
        audio.setAudioEnabled(true)

        audio.playTone(forValue: AppConstants.BarGeneration.minHeight)

        #expect(audio.audioEngine.isInManualRenderingMode)
        #expect(audio.audioEngine.isRunning)
    }

    @Test func tonesPlayedCloseTogetherSoundTogether() throws {
        let audio = AudioManager.muted()
        audio.setAudioEnabled(true)

        audio.playTone(forValue: AppConstants.BarGeneration.minHeight)
        audio.playTone(forValue: AppConstants.BarGeneration.maxHeight)
        _ = try audio.renderedSamples(seconds: 0.02)
        let samples = try audio.renderedSamples(seconds: 0.06)

        let half = AppConstants.Audio.volume / 2
        #expect(abs(samples.level(of: AppConstants.Audio.baseFrequency, sampleRate: audio.sampleRate) - half) < 0.05)
        #expect(abs(samples.level(of: AppConstants.Audio.maxFrequency, sampleRate: audio.sampleRate) - half) < 0.05)
    }

    @Test func turningSoundOffFadesOutTheToneThatIsPlaying() throws {
        let audio = AudioManager.muted()
        audio.setAudioEnabled(true)
        audio.playTone(forValue: AppConstants.BarGeneration.maxHeight)
        let before = try audio.renderedSamples(seconds: 0.03)

        audio.setAudioEnabled(false)
        let fade = try audio.renderedSamples(seconds: AppConstants.Audio.maxFadeDuration)
        let after = try audio.renderedSamples(seconds: 0.03)

        #expect((before + fade).largestJump <= AppConstants.Audio.volume * 0.2)
        #expect(fade.peak > 0)
        #expect(after.peak == 0)
    }
}
