/// How the app looks and sounds (`specs/look-and-feel.md`, Themes).
enum Theme: String, CaseIterable, Identifiable {
    case rainbow = "Rainbow"
    case neon = "Neon"
    case classic = "Classic"

    var id: Self { self }

    var instrument: Instrument {
        switch self {
        case .rainbow: .marimba
        case .neon: .eightBit
        case .classic: .sine
        }
    }

    func barStyle(for state: BarState, value: Int) -> BarStyle {
        switch self {
        case .rainbow: RainbowPalette.barStyle(for: state, value: value)
        case .neon: NeonPalette.barStyle(for: state)
        case .classic: ClassicPalette.barStyle(for: state)
        }
    }

    /// How long a bar takes to change to this state's color, in seconds. A step can be over before a fade is, so
    /// Rainbow and Neon light a bar at once. Neon also puts it out at once: halfway from green to pink is tan.
    func fadeDuration(to state: BarState) -> Double {
        switch (self, state) {
        case (.classic, .completed): AppConstants.Animation.completedFlashDuration
        case (.rainbow, .comparing), (.rainbow, .merging), (.rainbow, .completed): 0
        case (.neon, .unsorted), (.neon, .comparing), (.neon, .merging), (.neon, .completed): 0
        default: AppConstants.Animation.standardDuration
        }
    }
}
