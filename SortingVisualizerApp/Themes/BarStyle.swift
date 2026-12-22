import SwiftUI

/// How one bar is drawn: a gradient across it, and the light around it.
struct BarStyle: Equatable {
    let leading: Color
    let trailing: Color
    var glow: Color = .clear
    var glowRadius: CGFloat = 0
}
