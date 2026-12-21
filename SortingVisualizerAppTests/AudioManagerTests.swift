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

    @Test func aNewManagerLeavesTheAudioHardwareAloneUntilItPlaysATone() {
        let audio = AudioManager()

        #expect(!audio.audioEngine.isRunning)
    }

    @Test func playingAToneRestartsAnEngineTheSystemStopped() {
        let audio = AudioManager.muted()
        audio.setAudioEnabled(true)
        audio.audioEngine.stop()

        audio.playTone(forValue: AppConstants.BarGeneration.minHeight, duration: AppConstants.Audio.toneDuration)

        #expect(audio.audioEngine.isRunning)
    }

    @Test func aMutedManagerStillPlaysItsTones() {
        let audio = AudioManager.muted()
        audio.setAudioEnabled(true)

        audio.playTone(forValue: AppConstants.BarGeneration.minHeight, duration: AppConstants.Audio.toneDuration)

        #expect(audio.audioEngine.isInManualRenderingMode)
        #expect(audio.audioEngine.isRunning)
    }

    @Test func aShortToneStillStartsAndEndsSilent() throws {
        let buffer = try #require(AudioManager().createToneBuffer(frequency: 440, duration: 0.01))
        let samples = try #require(buffer.floatChannelData)[0]
        let last = Int(buffer.frameLength) - 1

        #expect(abs(samples[0]) < 0.01)
        #expect(abs(samples[last]) < 0.01)
    }
}
