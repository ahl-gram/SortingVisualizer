import Foundation
import AVFoundation

class AudioManager {
    private(set) var audioEngine: AVAudioEngine
    private var tonePlayer: AVAudioPlayerNode
    private var mixer: AVAudioMixerNode
    private(set) var isAudioEnabled: Bool = AppConstants.DefaultValues.isAudioEnabled
    private var outputFormat: AVAudioFormat
    private var toneQueue = ToneQueue()
    
    init() {
        audioEngine = AVAudioEngine()
        tonePlayer = AVAudioPlayerNode()
        mixer = audioEngine.mainMixerNode
        
        // Get the output format from the mixer
        outputFormat = mixer.outputFormat(forBus: 0)
        
        audioEngine.attach(tonePlayer)
        audioEngine.connect(tonePlayer, to: mixer, format: outputFormat)
        
        // Ambient mixes with other apps' audio and respects the silent switch
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient)
        } catch {
            print("Could not set audio session category: \(error.localizedDescription)")
        }
        // The engine starts with the first tone (startEngineIfStopped), so with sound off nothing runs
    }
    
    func playTone(forValue value: Int, duration: Float) {
        guard isAudioEnabled, startEngineIfStopped() else { return }
        
        guard toneQueue.admit(duration: TimeInterval(duration), at: ProcessInfo.processInfo.systemUptime),
              let buffer = createToneBuffer(frequency: Self.frequency(forValue: value), duration: duration) else { return }
        
        // Queued after the tone playing, never cutting it off: a cut-off tone snaps
        tonePlayer.scheduleBuffer(buffer, at: nil, options: [], completionHandler: nil)
        
        if !tonePlayer.isPlaying {
            tonePlayer.play()
        }
    }
    
    func createToneBuffer(frequency: Float, duration: Float) -> AVAudioPCMBuffer? {
        let sampleRate = Float(outputFormat.sampleRate)
        let frameCount = AVAudioFrameCount(duration * sampleRate)
        
        // Use the same format as the mixer's output
        guard frameCount > 0,
              let buffer = AVAudioPCMBuffer(pcmFormat: outputFormat, frameCapacity: frameCount) else { return nil }
        buffer.frameLength = frameCount
        
        let omega = 2.0 * Float.pi * frequency / sampleRate
        let channelCount = Int(outputFormat.channelCount)
        
        // Fade in and out so the tone starts and ends silent, however short it is
        let attackReleaseSamples = max(1, min(Int(AppConstants.Audio.maxFadeDuration * sampleRate), Int(frameCount) / 4))

        // Fill the buffer with a sine wave for all channels
        for frame in 0..<Int(frameCount) {
            let value = sin(omega * Float(frame))
            var amplitude: Float = 0.5
            
            if frame < attackReleaseSamples {
                // Attack phase
                amplitude *= Float(frame) / Float(attackReleaseSamples)
            } else if frame > Int(frameCount) - attackReleaseSamples {
                // Release phase
                amplitude *= Float(Int(frameCount) - frame) / Float(attackReleaseSamples)
            }
            
            // Fill all channels with the same value
            for channel in 0..<channelCount {
                buffer.floatChannelData?[channel][frame] = value * amplitude
            }
        }
        
        return buffer
    }
    
    /// A taller bar plays a higher tone.
    static func frequency(forValue value: Int) -> Float {
        let minHeight = AppConstants.BarGeneration.minHeight
        let height = Float(value - minHeight) / Float(AppConstants.BarGeneration.maxHeight - minHeight)
        return AppConstants.Audio.baseFrequency + height * (AppConstants.Audio.maxFrequency - AppConstants.Audio.baseFrequency)
    }

    /// How long a tone can last and still end before the next one, `gap` nanoseconds later, cuts it off.
    static func toneDuration(fitting gap: UInt64) -> Float {
        let gapSeconds = Float(gap) / Float(NSEC_PER_SEC)
        return min(AppConstants.Audio.toneDuration, gapSeconds * AppConstants.Audio.toneGapFraction)
    }

    /// Starts the engine for the first tone, and again after the system stops it on interruptions (calls, Siri) and route changes.
    private func startEngineIfStopped() -> Bool {
        guard !audioEngine.isRunning else { return true }
        do {
            try audioEngine.start()
            return true
        } catch {
            print("Could not start audio engine: \(error.localizedDescription)")
            return false
        }
    }
    
    func setAudioEnabled(_ enabled: Bool) {
        isAudioEnabled = enabled
        
        if !enabled && tonePlayer.isPlaying {
            tonePlayer.stop()
            toneQueue.clear()
        }
    }
    
    func cleanup() {
        tonePlayer.stop()
        audioEngine.stop()
        audioEngine.detach(tonePlayer)
    }
} 
