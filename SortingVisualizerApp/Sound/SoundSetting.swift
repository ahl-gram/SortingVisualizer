/// Whether tones play, and how long each lasts.
enum SoundSetting: String, CaseIterable, Identifiable {
    case off = "Off"
    case short = "Short"
    case medium = "Medium"
    case long = "Long"

    var id: Self { self }

    /// Seconds
    var toneDuration: Float {
        switch self {
        case .off: 0
        case .short: AppConstants.Audio.shortTone
        case .medium: AppConstants.Audio.mediumTone
        case .long: AppConstants.Audio.longTone
        }
    }
}
