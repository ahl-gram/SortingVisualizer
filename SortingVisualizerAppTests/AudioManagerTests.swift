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

    @Test func playingAToneRestartsAnEngineTheSystemStopped() {
        let audio = AudioManager()
        audio.setAudioEnabled(true)
        audio.audioEngine.stop()

        audio.playTone(forValue: AppConstants.BarGeneration.minHeight)

        #expect(audio.audioEngine.isRunning)
    }
}
