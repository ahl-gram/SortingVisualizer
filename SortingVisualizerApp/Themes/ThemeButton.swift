import SwiftUI

/// Opens the list of themes. It works while a sort runs.
struct ThemeButton: View {
    @Binding var theme: Theme

    var body: some View {
        Menu {
            Picker("Theme", selection: $theme) {
                ForEach(Theme.allCases) { theme in
                    Text(theme.rawValue).tag(theme)
                }
            }
        } label: {
            Image(systemName: "paintpalette")
                .font(.title2)
        }
        .buttonStyle(.glass)
        // The strip's menu opens upward, and iOS would turn the list upside down
        .menuOrder(.fixed)
        .accessibilityLabel("Theme")
        .accessibilityValue(theme.rawValue)
        .onChange(of: theme) {
            HapticManager.shared.buttonTap()
        }
    }
}

#Preview {
    ThemeButton(theme: .constant(.rainbow))
}
