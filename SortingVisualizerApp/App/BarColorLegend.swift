import SwiftUI

/// The About section that explains the bar colors, each with a sample bar.
struct BarColorLegend: View {
    private static let sampleSize = CGSize(width: 8, height: 18)

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Bar Colors")
                .font(.headline)
                .padding(.bottom, 2)

            ForEach(BarState.allCases, id: \.self) { state in
                HStack(spacing: 10) {
                    SortingBarView(value: 0, height: Self.sampleSize.height, state: state, width: Self.sampleSize.width)
                        .frame(width: 20)
                        .padding(.vertical, 3)
                        .background(.black, in: .rect(cornerRadius: 4))
                        .accessibilityHidden(true)
                    Text("\(Text(state.colorName).fontWeight(.semibold)): \(state.meaning)")
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

extension BarState {
    var colorName: String {
        switch self {
        case .unsorted: "White"
        case .comparing: "Green"
        case .merging: "Purple"
        case .sorted: "Blue"
        case .completed: "Red"
        }
    }

    var meaning: String {
        switch self {
        case .unsorted: "Still being sorted. Bars are also white while they swap places."
        case .comparing: "Being compared with another bar, or placed in a bucket."
        case .merging: "Getting a new value. Some sorts write values instead of swapping bars."
        case .sorted: "In its final place. Some sorts can't tell until the end."
        case .completed: "The finishing sweep, from the shortest bar to the tallest."
        }
    }
}
