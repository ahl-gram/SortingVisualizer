import AVFoundation
import os

class AudioManager {
    let audioEngine: AVAudioEngine
    private let toneSource: AVAudioSourceNode
    /// Shared with the audio thread, which draws samples from it.
    private let mixer: OSAllocatedUnfairLock<ToneMixer>
    private(set) var sound: SoundSetting = .off
    private(set) var instrument: Instrument = .sine

    var isAudioEnabled: Bool { sound != .off }

    init() {
        audioEngine = AVAudioEngine()
        let format = audioEngine.mainMixerNode.outputFormat(forBus: 0)
        mixer = OSAllocatedUnfairLock(initialState: ToneMixer(sampleRate: format.sampleRate))
        toneSource = Self.makeToneSource(mixer: mixer, format: format)

        audioEngine.attach(toneSource)
        audioEngine.connect(toneSource, to: audioEngine.mainMixerNode, format: format)

        do {
            let session = AVAudioSession.sharedInstance()
            // Ambient mixes with other apps' audio and respects the silent switch
            try session.setCategory(.ambient)
            // A tone starts with the next buffer, so long buffers would bunch quick tones together
            try session.setPreferredIOBufferDuration(AppConstants.Audio.bufferDuration)
        } catch {
            print("Could not set up the audio session: \(error.localizedDescription)")
        }
        // The engine starts with the first tone (startEngineIfStopped), so with sound off nothing runs
    }

    /// Plays over the tones already playing.
    func playTone(forValue value: Int) {
        guard isAudioEnabled, startEngineIfStopped() else { return }
        mixer.withLock {
            $0.start(frequency: Self.frequency(forValue: value), instrument: instrument, shape: instrument.shape(for: sound))
        }
    }

    /// The chord that follows the sweep.
    func playClosingChord() {
        guard isAudioEnabled, startEngineIfStopped() else { return }
        mixer.withLock { mixer in
            for (index, note) in AppConstants.Audio.chordNotes.enumerated() {
                mixer.start(
                    frequency: note,
                    instrument: instrument,
                    shape: instrument.chordShape,
                    delay: Float(index) * AppConstants.Audio.chordNoteGap
                )
            }
        }
    }

    /// A taller bar plays a higher tone.
    static func frequency(forValue value: Int) -> Float {
        let minHeight = AppConstants.BarGeneration.minHeight
        let height = Float(value - minHeight) / Float(AppConstants.BarGeneration.maxHeight - minHeight)
        return AppConstants.Audio.baseFrequency + height * (AppConstants.Audio.maxFrequency - AppConstants.Audio.baseFrequency)
    }

    /// Tones already playing keep their length, unless sound goes off: then they fade out.
    func setSound(_ sound: SoundSetting) {
        self.sound = sound
        if sound == .off {
            mixer.withLock { $0.fadeOut() }
        }
    }

    /// Tones already playing keep their own instrument.
    func setInstrument(_ instrument: Instrument) {
        self.instrument = instrument
    }

    func cleanup() {
        audioEngine.stop()
        audioEngine.detach(toneSource)
    }

    private static func makeToneSource(mixer: OSAllocatedUnfairLock<ToneMixer>, format: AVAudioFormat) -> AVAudioSourceNode {
        AVAudioSourceNode(format: format) { _, _, frameCount, audioBufferList in
            let channels = UnsafeMutableAudioBufferListPointer(audioBufferList)
            mixer.withLockUnchecked { mixer in
                for frame in 0..<Int(frameCount) {
                    let sample = mixer.nextSample()
                    for channel in channels {
                        channel.mData?.assumingMemoryBound(to: Float.self)[frame] = sample
                    }
                }
            }
            return noErr
        }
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
}
