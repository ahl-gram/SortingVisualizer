@testable import SortingVisualizerApp

/// One recorded run of a sorting algorithm: what it returned and every step it reported.
struct SortRun {
    let input: [Int]
    let output: [Int]
    let steps: [SortingStep<Int>]

    /// `stoppingAt`: the callback returns `false` on that call (1-based), as it does when the user taps Stop.
    static func record(_ algorithm: SortingAlgorithmType, on input: [Int], stoppingAt stopCall: Int? = nil) async -> SortRun {
        let recorder = StepRecorder(stopCall: stopCall)
        let sort = SortingAlgorithmType.getSortingFunction(for: algorithm)
        let output = await sort(input) { step, _ in recorder.append(step) }
        return SortRun(input: input, output: output, steps: recorder.steps)
    }

    var completedCount: Int {
        steps.filter(\.isCompleted).count
    }

    var outOfBoundsSteps: [SortingStep<Int>] {
        steps.filter { !$0.arrayIndices.allSatisfy(input.indices.contains) }
    }

    /// The pairs compared, in order.
    var comparedPairs: [[Int]] {
        steps.compactMap { step in
            if case .compare(let i, let j) = step { [i, j] } else { nil }
        }
    }

    /// Where each moved bar came from and went to, in order.
    var moves: [[Int]] {
        steps.compactMap { step in
            if case .move(let i, let j) = step { [i, j] } else { nil }
        }
    }

    /// The bucket each bar was placed in, in order.
    var bucketsUsed: [Int] {
        steps.compactMap { step in
            if case .bucket(_, let bucket) = step { bucket } else { nil }
        }
    }

    /// The bars written to, in order.
    var writtenBars: [Int] {
        steps.compactMap { step in
            if case .merge(let i, _) = step { i } else { nil }
        }
    }

    /// The bars marked sorted, in order.
    var markedSorted: [Int] {
        steps.compactMap { step in
            if case .markSorted(let i) = step { i } else { nil }
        }
    }

    /// Bars marked sorted before they held the value they end up with.
    var barsMarkedTooEarly: [Int] {
        var bars = input
        return steps.compactMap { step in
            switch step {
            case .swap(let i, let j): bars.swapAt(i, j)
            case .merge(let i, let value): bars[i] = value
            case .move(let i, let j): bars.insert(bars.remove(at: i), at: j)
            case .markSorted(let i): return bars[i] == output[i] ? nil : i
            case .compare, .bucket, .completed: break
            }
            return nil
        }
    }

    /// Bars a later step compared, moved or wrote after they were marked sorted.
    var markedBarsUsedAgain: [Int] {
        var marked: Set<Int> = []
        return steps.flatMap { step -> [Int] in
            if case .markSorted(let i) = step {
                marked.insert(i)
                return []
            }
            return step.arrayIndices.filter(marked.contains)
        }
    }

    /// Comparisons made right after a swap moved a bar left that still use the position it left.
    /// One that reaches further right is the next bar's first.
    var comparisonsMissingTheMovedBar: [SortingStep<Int>] {
        zip(steps, steps.dropFirst()).compactMap { previous, next in
            guard case .swap(let i, let j) = previous, i != j, case .compare(let a, let b) = next else { return nil }
            return max(a, b) == max(i, j) && min(a, b) != min(i, j) ? next : nil
        }
    }

    /// The bars as SortingAnimator draws them: it ignores the array passed to the callback
    /// and applies only swaps (`.swap(i, i)` is a no-op), moves and merges to the starting bars.
    var replayed: [Int] {
        steps.reduce(into: input) { bars, step in
            switch step {
            case .swap(let i, let j): bars.swapAt(i, j)
            case .merge(let i, let value): bars[i] = value
            case .move(let i, let j): bars.insert(bars.remove(at: i), at: j)
            case .compare, .markSorted, .bucket, .completed: break
            }
        }
    }
}

private final class StepRecorder {
    private let stopCall: Int?
    private(set) var steps: [SortingStep<Int>] = []

    init(stopCall: Int?) {
        self.stopCall = stopCall
    }

    func append(_ step: SortingStep<Int>) -> Bool {
        steps.append(step)
        return steps.count != stopCall
    }
}

extension SortingStep {
    var isCompleted: Bool {
        if case .completed = self { true } else { false }
    }

    var isSelfSwap: Bool {
        if case .swap(let i, let j) = self { i == j } else { false }
    }

    var arrayIndices: [Int] {
        switch self {
        case .compare(let i, let j), .swap(let i, let j): [i, j]
        case .move(let i, let j): Array(min(i, j)...max(i, j))  // the bars in between make room
        case .merge(let i, _), .markSorted(let i), .bucket(let i, _): [i]
        case .completed: []
        }
    }
}
