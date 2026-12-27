import SwiftUI

/// The About section that explains the bar colors of the theme in use, each with a sample bar.
struct BarColorLegend: View {
    private static let sampleSize = CGSize(width: 8, height: 18)
    /// Halfway up, which is a clear green in Rainbow
    private static let sampleValue = (AppConstants.BarGeneration.minHeight + AppConstants.BarGeneration.maxHeight) / 2

    let theme: Theme

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Bar Colors in \(theme.rawValue)")
                .font(.headline)
                .padding(.bottom, 2)

            ForEach(theme.colorKey) { line in
                HStack(spacing: 10) {
                    SortingBarView(
                        value: Self.sampleValue,
                        height: Self.sampleSize.height,
                        state: line.states[0],
                        width: Self.sampleSize.width,
                        theme: theme
                    )
                    .frame(width: 20)
                    .padding(.vertical, 3)
                    .background(.black, in: .rect(cornerRadius: 4))
                    .accessibilityHidden(true)
                    Text("\(Text(line.colorName).fontWeight(.semibold)): \(line.meaning)")
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
