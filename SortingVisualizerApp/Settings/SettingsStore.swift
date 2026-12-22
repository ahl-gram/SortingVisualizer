import Foundation

/// Keeps the settings on the device. A saved setting that this version doesn't know, or that is out of range,
/// goes back to its default.
struct SettingsStore {
    /// Changing a key, or a case's raw value, loses what people have already saved.
    private enum Key {
        static let theme = "theme"
        static let sound = "sound"
        static let algorithm = "algorithm"
        static let arraySize = "arraySize"
        static let animationSpeed = "animationSpeed"
        static let isUniformDistribution = "isUniformDistribution"
    }

    private static let speedRange = AppConstants.Animation.minAnimationSpeed...AppConstants.Animation.maxAnimationSpeed

    let defaults: UserDefaults

    func load() -> SavedSettings {
        let standard = SavedSettings()
        return SavedSettings(
            theme: choice(Key.theme) ?? standard.theme,
            sound: choice(Key.sound) ?? standard.sound,
            algorithm: choice(Key.algorithm) ?? standard.algorithm,
            arraySize: number(Key.arraySize, in: AppConstants.BarGeneration.arraySizeRange) ?? standard.arraySize,
            animationSpeed: number(Key.animationSpeed, in: Self.speedRange) ?? standard.animationSpeed,
            isUniformDistribution: defaults.object(forKey: Key.isUniformDistribution) as? Bool ?? standard.isUniformDistribution
        )
    }

    func save(_ settings: SavedSettings) {
        defaults.set(settings.theme.rawValue, forKey: Key.theme)
        defaults.set(settings.sound.rawValue, forKey: Key.sound)
        defaults.set(settings.algorithm.rawValue, forKey: Key.algorithm)
        defaults.set(settings.arraySize, forKey: Key.arraySize)
        defaults.set(settings.animationSpeed, forKey: Key.animationSpeed)
        defaults.set(settings.isUniformDistribution, forKey: Key.isUniformDistribution)
    }

    private func choice<Choice: RawRepresentable<String>>(_ key: String) -> Choice? {
        (defaults.object(forKey: key) as? String).flatMap(Choice.init)
    }

    private func number(_ key: String, in range: ClosedRange<Double>) -> Double? {
        (defaults.object(forKey: key) as? Double).flatMap { range.contains($0) ? $0 : nil }
    }
}
