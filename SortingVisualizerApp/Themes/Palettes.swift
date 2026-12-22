import SwiftUI

/// The colors the app has had since its first version.
enum ClassicPalette {
    static func barStyle(for state: BarState) -> BarStyle {
        switch state {
        case .unsorted:
            BarStyle(leading: .white.opacity(0.9), trailing: .white)
        case .comparing:
            BarStyle(leading: .green.opacity(0.8), trailing: .green, glow: .green.opacity(0.7), glowRadius: 3)
        case .merging:
            BarStyle(leading: .purple.opacity(0.7), trailing: .purple, glow: .purple.opacity(0.7))
        case .sorted:
            BarStyle(leading: Color(red: 0, green: 0.7, blue: 0.9), trailing: Color(red: 0.3, green: 0.8, blue: 1), glow: .cyan.opacity(0.3))
        case .completed:
            BarStyle(leading: Color(red: 1, green: 0.2, blue: 0.2), trailing: Color(red: 1, green: 0.2, blue: 0.2), glow: .red.opacity(0.7))
        }
    }
}

/// Each bar's color comes from its height. What is happening to a bar shows as brightness, because every color is taken.
enum RainbowPalette {
    /// Short of 1, which is red again: the tallest bars are violet
    private static let lastHue = 0.8
    private static let saturation = 0.88
    private static let waitingBrightness = 0.82
    private static let glowSaturation = 0.75

    static func hue(forValue value: Int) -> Double {
        let shortest = AppConstants.BarGeneration.minHeight
        let height = Double(value - shortest) / Double(AppConstants.BarGeneration.maxHeight - shortest)
        return min(1, max(0, height)) * lastHue
    }

    static func barStyle(for state: BarState, value: Int) -> BarStyle {
        let hue = hue(forValue: value)
        let glow = Color(hue: hue, saturation: glowSaturation, brightness: 1)
        let waiting = Color(hue: hue, saturation: saturation, brightness: waitingBrightness)
        let final = Color(hue: hue, saturation: saturation, brightness: 1)
        switch state {
        case .unsorted:
            return BarStyle(leading: waiting, trailing: waiting)
        case .comparing, .merging:
            return BarStyle(leading: waiting, trailing: waiting, whiteness: 1, glow: glow, glowRadius: 6)
        case .completed:
            return BarStyle(leading: final, trailing: final, whiteness: 1, glow: glow, glowRadius: 6)
        case .sorted:
            return BarStyle(leading: final, trailing: final, glow: glow, glowRadius: 4)
        }
    }
}

/// Neon signs on black: Classic's meanings in glowing shades, on pink bars.
enum NeonPalette {
    static let pinkHue = 0.915
    static let greenHue = 0.305
    static let purpleHue = 0.75
    static let blueHue = 0.56

    private static let blue = Color(red: 0.05, green: 0.65, blue: 1)

    static func barStyle(for state: BarState) -> BarStyle {
        switch state {
        case .unsorted: tube(Color(red: 1, green: 0.08, blue: 0.55), glowRadius: 3)
        case .comparing: tube(Color(red: 0.25, green: 1, blue: 0.1), glowRadius: 6)
        case .merging: tube(Color(red: 0.6, green: 0.2, blue: 1), glowRadius: 6)
        case .sorted: tube(blue, glowRadius: 4)
        case .completed: BarStyle(leading: blue, trailing: blue, whiteness: 1, glow: .white, glowRadius: 7)
        }
    }

    private static func tube(_ color: Color, glowRadius: CGFloat) -> BarStyle {
        BarStyle(leading: color.mix(with: .white, by: 0.25), trailing: color, glow: color, glowRadius: glowRadius)
    }
}
