import SwiftUI

/// The thin line of counts over the bars, as the original shows them.
struct CountersView: View {
    let counts: OperationCounts
    /// The sort's name, shown while the algorithm menu is hidden.
    var algorithmName: String?

    var text: String {
        [algorithmName, "\(counts.comparisons) comparisons", "\(counts.arrayAccesses) array accesses"]
            .compactMap { $0 }
            .joined(separator: " · ")
    }

    var body: some View {
        Text(text)
            .font(.caption.monospacedDigit())
            .foregroundStyle(.white.opacity(0.85))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(.black.opacity(0.55), in: Capsule())
            .padding(6)
            .accessibilityElement(children: .combine)
    }
}

#Preview {
    CountersView(counts: [SortingStep<Int>.compare(0, 1), .swap(0, 1)].reduce(OperationCounts()) { $0.adding($1) })
        .background(Color.black)
}
