/// How each theme ends a sort. Classic ends with the sweep alone (`specs/look-and-feel.md`).
extension Theme {
    var hasFireworks: Bool { !fireworkHues.isEmpty }

    /// One for each burst, in the order they go off.
    var fireworkHues: [Double] {
        switch self {
        case .rainbow: [0.02, 0.55, 0.14, 0.75, 0.35]
        case .neon: [NeonPalette.pinkHue, NeonPalette.blueHue, NeonPalette.greenHue, NeonPalette.purpleHue, NeonPalette.pinkHue]
        case .classic: []
        }
    }

    /// The color of the sparks that fly off a finished bar: the bar's own.
    func sparkHue(forValue value: Int) -> Double {
        switch self {
        case .rainbow: RainbowPalette.hue(forValue: value)
        case .neon, .classic: NeonPalette.blueHue
        }
    }
}
