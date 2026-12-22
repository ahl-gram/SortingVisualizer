/// Represents a step in the sorting process
enum SortingStep<T> {
    case compare(Int, Int)
    case swap(Int, Int)
    case merge(Int, T)
    case markSorted(Int)
    case bucket(Int, Int)
    case move(Int, Int)
    case completed
}

extension SortingStep {
    /// Marking bars sorted only records progress, so Step passes over it instead of spending a tap on it.
    var isBookkeeping: Bool {
        switch self {
        case .markSorted, .completed: true
        case .compare, .swap, .merge, .bucket, .move: false
        }
    }
}

/// Callback signature for reporting sorting steps
enum SortingStepType {
    typealias StepCallback<T> = (SortingStep<T>, [T]) async -> Bool
}