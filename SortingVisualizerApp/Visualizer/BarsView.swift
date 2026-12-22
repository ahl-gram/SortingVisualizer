import SwiftUI

/// The bars on black, with the counts in the top left corner.
struct BarsView: View {
    let bars: [SortingBar]
    let counts: OperationCounts
    /// Shown with the counts while the algorithm menu is hidden.
    var algorithmName: String?
    let theme: Theme
    var sparkBursts: [SparkBurst] = []
    let safeAreaInsets: EdgeInsets

    var body: some View {
        GeometryReader { geometry in
            let layout = layout(in: geometry.size)

            HStack(alignment: .bottom, spacing: layout.spacing) {
                ForEach(bars) { bar in
                    SortingBarView(
                        value: bar.value,
                        height: layout.height(forValue: bar.value),
                        state: bar.state,
                        width: layout.barWidth,
                        theme: theme
                    )
                }
            }
            .frame(width: layout.size.width, height: layout.size.height, alignment: .bottom)
            .background(Color.black)
            .overlay {
                if !sparkBursts.isEmpty {
                    SparksView(bursts: sparkBursts, layout: layout)
                }
            }
            .overlay(alignment: .topLeading) {
                CountersView(counts: counts, algorithmName: algorithmName)
            }
            .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
        }
    }

    /// The bars line up with the controls inside the panel below, not with the panel's edges.
    private func layout(in size: CGSize) -> BarLayout {
        let width = size.width - safeAreaInsets.leading / 4 - safeAreaInsets.trailing / 4
        return BarLayout(
            size: CGSize(width: width, height: size.height),
            barCount: bars.count,
            maxValue: bars.map(\.value).max() ?? AppConstants.BarGeneration.maxHeight
        )
    }
}

#Preview("Landscape", traits: .landscapeLeft) {
    BarsView(
        bars: (1...25).map { SortingBar(value: $0 * 20) },
        counts: OperationCounts(),
        algorithmName: "Quick Sort",
        theme: .rainbow,
        safeAreaInsets: EdgeInsets()
    )
}
