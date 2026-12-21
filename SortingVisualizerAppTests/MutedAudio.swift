import AVFoundation
@testable import SortingVisualizerApp

extension AudioManager {
    /// Plays its tones through the same code, but renders offline instead of to the audio hardware,
    /// so a test run makes no sound on the Mac, not even the click of an output starting.
    static func muted() -> AudioManager {
        let audioManager = AudioManager()
        let engine = audioManager.audioEngine
        do {
            try engine.enableManualRenderingMode(.offline, format: engine.mainMixerNode.outputFormat(forBus: 0), maximumFrameCount: 4096)
        } catch {
            fatalError("Could not take the test's audio engine offline: \(error)")
        }
        return audioManager
    }
}
