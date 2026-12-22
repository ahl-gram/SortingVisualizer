import SwiftUI
import Testing
@testable import SortingVisualizerApp

/// What each theme shows and plays (`specs/look-and-feel.md`, Themes).
@MainActor
struct ThemeTests {
    private static let heights = [10, 100, 250, 400, 500]

    // MARK: - Classic

    @Test func classicKeepsTheColorsTheAppAlwaysHad() {
        func style(_ state: BarState) -> BarStyle { Theme.classic.barStyle(for: state, value: 250) }

        #expect(style(.unsorted) == BarStyle(leading: .white.opacity(0.9), trailing: .white))
        #expect(style(.comparing) == BarStyle(leading: .green.opacity(0.8), trailing: .green, glow: .green.opacity(0.7), glowRadius: 3))
        #expect(style(.merging) == BarStyle(leading: .purple.opacity(0.7), trailing: .purple, glow: .purple.opacity(0.7)))
        #expect(style(.sorted) == BarStyle(
            leading: Color(red: 0, green: 0.7, blue: 0.9), trailing: Color(red: 0.3, green: 0.8, blue: 1), glow: .cyan.opacity(0.3)
        ))
        #expect(style(.completed) == BarStyle(
            leading: Color(red: 1, green: 0.2, blue: 0.2), trailing: Color(red: 1, green: 0.2, blue: 0.2), glow: .red.opacity(0.7)
        ))
    }

    // MARK: - Rainbow

    @Test(arguments: [BarState.unsorted, .sorted])
    func rainbowColorsRunFromRedForTheShortestBarToVioletForTheTallest(_ state: BarState) {
        let hues = Self.heights.map { HSB(Theme.rainbow.barStyle(for: state, value: $0).trailing).hue }

        #expect(hues[0] < 0.02)
        #expect((0.75...0.85).contains(hues[4]))
        #expect(zip(hues, hues.dropFirst()).allSatisfy { $0 < $1 })
    }

    @Test func aRainbowBarInItsFinalPlaceKeepsItsColorAndGlowsBrighter() {
        for height in Self.heights {
            let waiting = Theme.rainbow.barStyle(for: .unsorted, value: height)
            let final = Theme.rainbow.barStyle(for: .sorted, value: height)

            #expect(abs(HSB(waiting.trailing).hue - HSB(final.trailing).hue) < 0.01)
            #expect(HSB(final.trailing).brightness > HSB(waiting.trailing).brightness)
            #expect(waiting.glowRadius == 0)
            #expect(final.glowRadius > 0)
        }
    }

    @Test(arguments: [BarState.comparing, .merging, .completed])
    func aRainbowBarBeingWorkedOnIsWhite(_ state: BarState) {
        for height in Self.heights {
            let style = Theme.rainbow.barStyle(for: state, value: height)

            #expect(HSB(style.leading).saturation < 0.01)
            #expect(HSB(style.trailing).saturation < 0.01)
            #expect(HSB(style.trailing).brightness > 0.99)
        }
    }

    /// The app never makes a bar this short, but the color key draws one.
    @Test func aBarOutsideTheUsualHeightsStillHasARainbowColor() {
        #expect(HSB(Theme.rainbow.barStyle(for: .unsorted, value: 0).trailing).hue < 0.02)
        #expect((0.75...0.85).contains(HSB(Theme.rainbow.barStyle(for: .unsorted, value: 5000).trailing).hue))
    }

    // MARK: - Neon

    @Test func neonBarsAreAPinkGreenPurpleAndBlueThatAllGlow() {
        func hue(_ state: BarState) -> Double { HSB(Theme.neon.barStyle(for: state, value: 250).trailing).hue }

        #expect((0.88...0.95).contains(hue(.unsorted)))
        #expect((0.25...0.4).contains(hue(.comparing)))
        #expect((0.72...0.8).contains(hue(.merging)))
        #expect((0.5...0.6).contains(hue(.sorted)))
        #expect(BarState.allCases.allSatisfy { Theme.neon.barStyle(for: $0, value: 250).glowRadius > 0 })
    }

    @Test func neonColorsDoNotDependOnHeight() {
        for state in BarState.allCases {
            #expect(Theme.neon.barStyle(for: state, value: 10) == Theme.neon.barStyle(for: state, value: 500))
        }
    }

    // MARK: - Fades

    @Test func classicFadesAsItAlwaysHas() {
        for state in [BarState.unsorted, .comparing, .merging, .sorted] {
            #expect(Theme.classic.fadeDuration(to: state) == 0.3)
        }
        #expect(Theme.classic.fadeDuration(to: .completed) == 0.1)
    }

    /// A step is over in 42 ms at the opening speed, so a color that fades in never gets there.
    @Test(arguments: [Theme.rainbow, .neon], [BarState.comparing, .merging, .completed])
    func theNewThemesLightABarAtOnce(_ theme: Theme, state: BarState) {
        #expect(theme.fadeDuration(to: state) == 0)
    }

    /// Halfway from green to pink is tan.
    @Test func neonBarsGoBackToPinkAtOnce() {
        #expect(Theme.neon.fadeDuration(to: .unsorted) == 0)
    }

    @Test func aRainbowFlashFadesBackIntoTheBarsColor() {
        #expect(Theme.rainbow.fadeDuration(to: .unsorted) > 0)
        #expect(Theme.rainbow.fadeDuration(to: .sorted) > 0)
    }

    // MARK: - Sound

    @Test func eachThemeHasItsOwnInstrument() {
        #expect(Theme.classic.instrument == .sine)
        #expect(Theme.neon.instrument == .eightBit)
        #expect(Theme.rainbow.instrument == .marimba)
    }

    @Test func theAppOpensInRainbowWithItsSound() {
        let audio = AudioManager.muted()
        let viewModel = SortingViewModel(audioManager: audio)

        #expect(viewModel.theme == .rainbow)
        #expect(audio.instrument == .marimba)
    }

    @Test(arguments: Theme.allCases)
    func pickingAThemeDuringASortChangesItsSoundAndLeavesTheSortRunning(_ theme: Theme) {
        let audio = AudioManager.muted()
        let viewModel = SortingViewModel(audioManager: audio)
        viewModel.randomizeArray(size: 20)
        viewModel.startSorting(animationSpeed: AppConstants.Animation.minAnimationSpeed)

        viewModel.theme = theme

        #expect(audio.instrument == theme.instrument)
        #expect(viewModel.isSorting)
        viewModel.stopSorting()
    }

    // MARK: - The color key

    @Test(arguments: Theme.allCases)
    func theColorKeyCoversEveryStateOnceAndNamesNoColorTwice(_ theme: Theme) {
        let states = theme.colorKey.flatMap(\.states)

        #expect(states.count == BarState.allCases.count)
        #expect(Set(states) == Set(BarState.allCases))
        #expect(Set(theme.colorKey.map(\.colorName)).count == theme.colorKey.count)
    }

    /// A color that means two things gets one line, so the key never shows the same sample twice.
    @Test(arguments: Theme.allCases)
    func statesThatShareALineLookTheSame(_ theme: Theme) {
        for line in theme.colorKey {
            let looks = line.states.map { theme.barStyle(for: $0, value: 250).trailing }
            #expect(looks.allSatisfy { $0 == looks[0] }, "\(line.colorName)")
        }
    }
}

/// A color's hue, saturation and brightness, each from 0 to 1.
private struct HSB {
    let hue: Double
    let saturation: Double
    let brightness: Double

    init(_ color: Color) {
        var (hue, saturation, brightness, alpha) = (CGFloat(0), CGFloat(0), CGFloat(0), CGFloat(0))
        UIColor(color).getHue(&hue, saturation: &saturation, brightness: &brightness, alpha: &alpha)
        self.hue = Double(hue)
        self.saturation = Double(saturation)
        self.brightness = Double(brightness)
    }
}
