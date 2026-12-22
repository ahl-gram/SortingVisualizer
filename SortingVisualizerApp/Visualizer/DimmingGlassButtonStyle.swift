import SwiftUI

/// Looks like `.glass`, but dims to 50% when disabled, as the panel's other controls do.
/// In light mode `.glass` fades a disabled label until it can't be read.
struct DimmingGlassButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .contentShape(.capsule)
            .glassEffect(.regular.interactive(isEnabled), in: .capsule)
            .opacity(isEnabled ? 1 : 0.5)
    }
}
