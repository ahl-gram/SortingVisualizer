import SwiftUI

/// The app's name, with the button that opens About.
struct TitleBar: View {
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
        }
    }
}

#Preview("Landscape", traits: .landscapeLeft) {
    TitleBar(onShowAbout: {})
}
