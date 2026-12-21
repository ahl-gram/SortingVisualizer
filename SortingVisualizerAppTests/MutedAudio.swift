@testable import SortingVisualizerApp

extension AudioManager {
    /// Plays its tones through the same code, at zero volume, so a test run makes no sound on the Mac.
    static func muted() -> AudioManager {
        let audioManager = AudioManager()
        audioManager.audioEngine.mainMixerNode.outputVolume = 0
        return audioManager
    }
}
