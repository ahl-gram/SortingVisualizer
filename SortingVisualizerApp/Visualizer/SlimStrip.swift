import SwiftUI

/// Takes the control panel's place while a sort runs, so the bars get most of the screen (`specs/look-and-feel.md`).
struct SlimStrip: View {
    @Binding var animationSpeed: Double
    @Binding var theme: Theme
    var onPauseSorting: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            Button {
                HapticManager.shared.mediumImpact()
                onPauseSorting()
            } label: {
                Label("Pause", systemImage: "pause.fill")
                    .padding(.horizontal, 10)
            }
            .buttonStyle(.glass)
            .tint(.red)
            .accessibilityLabel("Pause Button")

            Image(systemName: "hare.fill")
                .accessibilityHidden(true)
            Slider(value: $animationSpeed, in: AppConstants.Animation.minAnimationSpeed...AppConstants.Animation.maxAnimationSpeed, step: 1)
                .accessibilityLabel("Animation Speed Slider")
            Text("\(Int(animationSpeed))x")
                .monospacedDigit()
                .frame(width: 40, alignment: .trailing)

            ThemeButton(theme: $theme)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .glassEffect(.regular, in: .capsule)
        // It stands on the black screen the bars have to themselves, in light mode too
        .environment(\.colorScheme, .dark)
    }
}

#Preview("Landscape", traits: .landscapeLeft) {
    SlimStrip(animationSpeed: .constant(12), theme: .constant(.rainbow), onPauseSorting: {})
}
