import AVFoundation
import Testing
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

    var sampleRate: Double {
        audioEngine.manualRenderingFormat.sampleRate
    }

    /// The next stretch of what a muted manager would have played, from its first channel.
    func renderedSamples(seconds: Float) throws -> [Float] {
        var left = AVAudioFrameCount((Double(seconds) * sampleRate).rounded())
        var samples: [Float] = []
        while left > 0 {
            let piece = min(left, audioEngine.manualRenderingMaximumFrameCount)
            samples += try renderedPiece(frames: piece)
            left -= piece
        }
        return samples
    }

    private func renderedPiece(frames: AVAudioFrameCount) throws -> [Float] {
        let buffer = try #require(AVAudioPCMBuffer(pcmFormat: audioEngine.manualRenderingFormat, frameCapacity: frames))
        #expect(try audioEngine.renderOffline(frames, to: buffer) == .success)
        let channel = try #require(buffer.floatChannelData)[0]
        return Array(UnsafeBufferPointer(start: channel, count: Int(buffer.frameLength)))
    }
}
