import Foundation
import Testing
@testable import SortingVisualizerApp

/// What comes back after the app is closed (`specs/features.md`). Each test saves to a place of its own,
/// never to the app's real settings.
@MainActor
final class RememberedSettingsTests {
    private let suiteName = "RememberedSettingsTests-\(UUID().uuidString)"
    private let defaults: UserDefaults
    private var store: SettingsStore { SettingsStore(defaults: defaults) }

    init() throws {
        defaults = try #require(UserDefaults(suiteName: suiteName))
    }

    deinit {
        UserDefaults.standard.removePersistentDomain(forName: suiteName)
    }

    /// A new view model reading the same store is what a fresh start of the app gets.
    private func openApp(audioManager: AudioManager = .muted()) -> SortingViewModel {
        SortingViewModel(audioManager: audioManager, store: store)
    }

    @Test func theFirstStartUsesTheDefaults() {
        let settings = openApp().settings

        #expect(settings.theme == .rainbow)
        #expect(settings.sound == .medium)
        #expect(settings.algorithm == .bubble)
        #expect(settings.arraySize == 25)
        #expect(settings.animationSpeed == 12)
        #expect(!settings.isUniformDistribution)
    }

    @Test func everySettingComesBackAsItWasLeft() {
        let app = openApp()
        app.theme = .classic
        app.sound = .long
        app.selectedAlgorithm = .merge
        app.settings.arraySize = 60
        app.settings.animationSpeed = 5
        app.settings.isUniformDistribution = true

        #expect(openApp().settings == SavedSettings(
            theme: .classic, sound: .long, algorithm: .merge, arraySize: 60, animationSpeed: 5, isUniformDistribution: true
        ))
    }

    @Test(arguments: Theme.allCases, SoundSetting.allCases)
    func theSoundThatComesBackIsTheOneThatPlays(_ theme: Theme, sound: SoundSetting) {
        let app = openApp()
        app.theme = theme
        app.sound = sound

        let audio = AudioManager.muted()
        _ = openApp(audioManager: audio)

        #expect(audio.instrument == theme.instrument)
        #expect(audio.sound == sound)
    }

    @Test(arguments: SortingAlgorithmType.allCases)
    func everyAlgorithmComesBack(_ algorithm: SortingAlgorithmType) {
        openApp().selectedAlgorithm = algorithm

        #expect(openApp().selectedAlgorithm == algorithm)
    }

    /// A speed changed while a sort runs is still the speed the app was left at.
    @Test func aChangeDuringASortIsRememberedToo() {
        let app = openApp()
        app.randomizeArray(size: 20)
        app.startSorting(animationSpeed: AppConstants.Animation.minAnimationSpeed)
        app.settings.animationSpeed = 3
        app.theme = .neon

        #expect(app.isSorting)
        #expect(openApp().settings.animationSpeed == 3)
        #expect(openApp().theme == .neon)
        app.stopSorting()
    }

    /// What is on people's phones: renaming a key or a case would lose their choice.
    @Test func settingsSavedByThisVersionStayReadable() {
        defaults.set("Neon", forKey: "theme")
        defaults.set("Short", forKey: "sound")
        defaults.set("Quick Sort", forKey: "algorithm")
        defaults.set(40.0, forKey: "arraySize")
        defaults.set(7.0, forKey: "animationSpeed")
        defaults.set(true, forKey: "isUniformDistribution")

        #expect(store.load() == SavedSettings(
            theme: .neon, sound: .short, algorithm: .quick, arraySize: 40, animationSpeed: 7, isUniformDistribution: true
        ))
    }

    @Test(arguments: [
        ("theme", "Sepia"), ("theme", 3), ("sound", "Deafening"), ("algorithm", "Sleep Sort"),
        ("arraySize", 0.0), ("arraySize", 1_000_000.0), ("arraySize", Double.nan), ("arraySize", "many"),
        ("animationSpeed", 0.0), ("animationSpeed", -4.0), ("animationSpeed", Double.infinity), ("isUniformDistribution", "perhaps")
    ] as [(String, any Sendable)])
    func aSettingThatMakesNoSenseGoesBackToItsDefaultAndTheRestStay(key: String, value: any Sendable) {
        let saved = SavedSettings(theme: .classic, sound: .off, algorithm: .heap, arraySize: 80, animationSpeed: 20, isUniformDistribution: true)
        store.save(saved)
        defaults.set(value, forKey: key)

        let loaded = store.load()

        let standard = SavedSettings()
        #expect(loaded.theme == (key == "theme" ? standard.theme : saved.theme))
        #expect(loaded.sound == (key == "sound" ? standard.sound : saved.sound))
        #expect(loaded.algorithm == (key == "algorithm" ? standard.algorithm : saved.algorithm))
        #expect(loaded.arraySize == (key == "arraySize" ? standard.arraySize : saved.arraySize))
        #expect(loaded.animationSpeed == (key == "animationSpeed" ? standard.animationSpeed : saved.animationSpeed))
        #expect(loaded.isUniformDistribution == (key == "isUniformDistribution" ? standard.isUniformDistribution : saved.isUniformDistribution))
    }

    /// Apple requires an app that uses `UserDefaults` to say why. CA92.1: only this app reads what it saves.
    @Test func theAppDeclaresWhyItSavesSettings() throws {
        let url = try #require(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let manifest = try #require(NSDictionary(contentsOf: url))
        let declared = try #require(manifest["NSPrivacyAccessedAPITypes"] as? [[String: Any]])

        let settings = declared.first { $0["NSPrivacyAccessedAPIType"] as? String == "NSPrivacyAccessedAPICategoryUserDefaults" }
        #expect(settings?["NSPrivacyAccessedAPITypeReasons"] as? [String] == ["CA92.1"])
    }

    @Test func aViewModelWithoutAStoreRemembersNothing() {
        SortingViewModel(audioManager: .muted()).theme = .classic

        #expect(SortingViewModel(audioManager: .muted()).theme == .rainbow)
    }
}
