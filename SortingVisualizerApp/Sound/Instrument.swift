/// What a tone sounds like. Each theme plays its own (`specs/sound.md`).
enum Instrument: CaseIterable {
    case sine, eightBit, marimba

    /// Peak level of all its tones together, out of 1. Set so the three sound equally loud: a buzz carries
    /// further than a soft tone, and a struck note is over sooner.
    var volume: Float {
        switch self {
        case .sine: AppConstants.Audio.sineVolume
        case .eightBit: AppConstants.Audio.eightBitVolume
        case .marimba: AppConstants.Audio.marimbaVolume
        }
    }

    func waveform(frequency: Float) -> Waveform {
        switch self {
        case .sine: .sine
        case .eightBit: SquareWave.waveform(frequency: frequency)
        case .marimba: .marimba
        }
    }

    /// A note of the closing chord. It rings for as long whatever the sound setting, and even the 8-bit sound dies away.
    var chordShape: ToneShape {
        ToneShape(length: 1.8, attack: shape(for: .medium).attack, release: 0.06, decay: 0.5)
    }

    /// A struck note rings on for longer than the setting's plain tone, because it is quiet for most of that time.
    func shape(for sound: SoundSetting) -> ToneShape {
        switch self {
        case .sine, .eightBit:
            .steady(length: sound.toneDuration)
        case .marimba:
            switch sound {
            case .off: .steady(length: 0)
            case .short: ToneShape(length: 0.12, attack: 0.0025, release: 0.02, decay: 0.03)
            case .medium: ToneShape(length: 0.35, attack: 0.0025, release: 0.06, decay: 0.09)
            case .long: ToneShape(length: 0.7, attack: 0.0025, release: 0.06, decay: 0.2)
            }
        }
    }
}
