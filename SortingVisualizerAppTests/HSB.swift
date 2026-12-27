import SwiftUI

/// A color's hue, saturation and brightness, each from 0 to 1.
struct HSB {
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
