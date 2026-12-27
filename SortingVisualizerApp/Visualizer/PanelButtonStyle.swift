import SwiftUI

/// `.glass` with less padding at the sides, so three buttons fit in half the panel.
struct PanelButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 4)
            .padding(.vertical, 7)
            .contentShape(.capsule)
            .glassEffect(.regular.interactive(), in: .capsule)
    }
}
