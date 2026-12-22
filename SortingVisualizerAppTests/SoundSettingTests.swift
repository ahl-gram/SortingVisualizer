import AVFoundation
import Testing
@testable import SortingVisualizerApp

@MainActor
struct SoundSettingTests {
    @Test func theAppOpensOnMedium() {
        let audio = AudioManager.muted()
        let viewModel = SortingViewModel(audioManager: audio)

        #expect(viewModel.sound == .medium)
        #expect(audio.sound == .medium)
    }

    @Test(arguments: SoundSetting.allCases)
    func choosingASettingReachesTheAudio(_ setting: SoundSetting) {
        let audio = AudioManager.muted()
        let viewModel = SortingViewModel(audioManager: audio)

        viewModel.sound = .long
        viewModel.sound = setting

        #expect(audio.sound == setting)
    }

    @Test(arguments: [(SoundSetting.short, 0.03), (.medium, 0.1), (.long, 0.3)])
    func aToneLastsAsLongAsItsSetting(_ setting: SoundSetting, seconds: Double) throws {
        let audio = AudioManager.muted()
        audio.setSound(setting)

        audio.playTone(forValue: AppConstants.BarGeneration.maxHeight)
        let samples = try (0..<10).flatMap { _ in try audio.renderedSamples(seconds: 0.05) }

        let lastSound = try #require(samples.lastIndex { $0 != 0 })
        #expect(abs(Double(lastSound) / audio.sampleRate - seconds) < 0.001)
    }

    @Test func offPlaysNothing() {
        let audio = AudioManager.muted()
        audio.setSound(.off)

        audio.playTone(forValue: AppConstants.BarGeneration.maxHeight)

        #expect(!audio.audioEngine.isRunning)
    }
}
