import SwiftUI

/// How one bar is drawn: a gradient across it, white light over it, and the light around it.
struct BarStyle: Equatable {
    let leading: Color
    let trailing: Color
    /// 1 turns the bar white. A white gradient instead would flash the opposite color whenever a bar is lit
    /// again mid-fade: SwiftUI adds the rest of the old fade to the new color, and overshoots.
    var whiteness: Double = 0
    var glow: Color = .clear
    var glowRadius: CGFloat = 0
}
