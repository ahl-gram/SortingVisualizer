import Foundation
import AVFoundation

class AudioManager {
    private(set) var audioEngine: AVAudioEngine
    private var tonePlayer: AVAudioPlayerNode
    private var mixer: AVAudioMixerNode
    private(set) var isAudioEnabled: Bool = AppConstants.DefaultValues.isAudioEnabled
    private var outputFormat: AVAudioFormat
    private var toneQueue = ToneQueue()
    private let baseFrequency: Float = AppConstants.Audio.baseFrequency // Bflat 3 note
    private let maxValue: Float = Float(AppConstants.Audio.maxBarValue) // Maximum possible value
    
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
        
        do {
            try audioEngine.start()
        } catch {
            print("Could not start audio engine: \(error.localizedDescription)")
            isAudioEnabled = false
        }
    }
    
    func playTone(forValue value: Int, duration: Float) {
        guard isAudioEnabled, startEngineIfStopped() else { return }
        
        // Calculate frequency based on the bar's height/value
        // Higher values produce higher pitches
        let normalizedValue = Float(value) / maxValue
        let frequency = baseFrequency + (normalizedValue * (AppConstants.Audio.maxFrequency - baseFrequency)) // Range from Bflat 3 to Bflat 5
        
        guard toneQueue.admit(duration: TimeInterval(duration), at: ProcessInfo.processInfo.systemUptime),
              let buffer = createToneBuffer(frequency: frequency, duration: duration) else { return }
        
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
    
    /// How long a tone can last and still end before the next one, `gap` nanoseconds later, cuts it off.
    static func toneDuration(fitting gap: UInt64) -> Float {
        let gapSeconds = Float(gap) / Float(NSEC_PER_SEC)
        return min(AppConstants.Audio.toneDuration, gapSeconds * AppConstants.Audio.toneGapFraction)
    }

    /// The system stops the engine on interruptions (calls, Siri) and route changes.
    private func startEngineIfStopped() -> Bool {
        guard !audioEngine.isRunning else { return true }
        do {
            try audioEngine.start()
            return true
        } catch {
            print("Could not restart audio engine: \(error.localizedDescription)")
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
