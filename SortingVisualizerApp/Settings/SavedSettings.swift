/// The choices that come back after the app is closed (`specs/features.md`, Remembered settings).
struct SavedSettings: Equatable {
    var theme: Theme = AppConstants.DefaultValues.theme
    var sound: SoundSetting = AppConstants.DefaultValues.sound
    var algorithm: SortingAlgorithmType = AppConstants.DefaultValues.algorithm
    var arraySize: Double = AppConstants.DefaultValues.arraySize
    var animationSpeed: Double = AppConstants.DefaultValues.animationSpeed
    var isUniformDistribution: Bool = AppConstants.DefaultValues.isUniformDistribution
}
