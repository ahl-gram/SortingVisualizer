/// Comparisons and array accesses a sort has made, counted from the steps it reports.
/// The original counts every access directly; this app sees only the steps, so accesses are estimated from them.
struct OperationCounts: Equatable {
    static let readsPerComparison = 2
    static let accessesPerSwap = 4
    static let accessesPerWrite = 1
    static let accessesPerDistribution = 1

    private(set) var comparisons = 0
    private(set) var arrayAccesses = 0

    func adding(_ step: SortingStep<Int>) -> OperationCounts {
        var counts = self
        switch step {
        case .compare(let first, let second) where first != second:
            counts.comparisons += 1
            counts.arrayAccesses += Self.readsPerComparison
        case .swap(let first, let second) where first != second:
            counts.arrayAccesses += Self.accessesPerSwap
        case .merge:
            counts.arrayAccesses += Self.accessesPerWrite
        case .bucket, .move:
            counts.arrayAccesses += Self.accessesPerDistribution
        case .compare, .swap, .markSorted, .completed:
            break
        }
        return counts
    }
}
