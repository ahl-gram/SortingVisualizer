import SwiftUI

/// The app's name, between the buttons for About and the themes.
struct TitleBar: View {
    @Binding var theme: Theme
    var onShowAbout: () -> Void

    var body: some View {
        HStack {
            Button(action: onShowAbout) {
                Image(systemName: "info.circle")
                    .font(.title2)
            }
            .buttonStyle(.glass)
            .padding(.leading, 16)
            .accessibility(label: Text("About this app"))

            Spacer()

            Text("Sorting Visualizer")
                .font(.title)
                .fontWeight(.bold)

            Spacer()

            ThemeButton(theme: $theme)
                .padding(.trailing, 16)
        }
    }
}

#Preview("Landscape", traits: .landscapeLeft) {
    TitleBar(theme: .constant(.rainbow), onShowAbout: {})
}
