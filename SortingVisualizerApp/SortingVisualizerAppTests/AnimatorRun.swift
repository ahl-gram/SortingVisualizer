import Foundation
@testable import SortingVisualizerApp

/// Every bars array SortingAnimator published during one run, in order.
struct AnimatorRun {
    private static let noDelaySpeed = Double.greatestFiniteMagnitude

    let initialBars: [SortingBar]
    let snapshots: [[SortingBar]]

    /// `cancellingAt`: cancel the run's task from inside that update (1-based), as Stop does.
    @MainActor
    static func record(
        _ algorithm: SortingAlgorithmType,
        on values: [Int],
        cancellingAt cancelUpdate: Int? = nil
    ) async -> AnimatorRun {
        let bars = values.map { SortingBar(value: $0) }
        let recorder = SnapshotRecorder()
        let audioManager = AudioManager()
        let task = Task {
            await SortingAnimator.runSortingAlgorithm(
                type: algorithm,
                bars: bars,
                animationSpeed: noDelaySpeed,
                audioManager: audioManager,
                updateBars: { recorder.append($0) }
            )
        }
        recorder.onUpdate = { count in
            if count == cancelUpdate { task.cancel() }
        }
        await task.value
        return AnimatorRun(initialBars: bars, snapshots: recorder.snapshots)
    }

    var finalBars: [SortingBar] {
        snapshots.last ?? initialBars
    }

    func values(byID bars: [SortingBar]) -> [UUID: Int] {
        Dictionary(uniqueKeysWithValues: bars.map { ($0.id, $0.value) })
    }
}

private final class SnapshotRecorder {
    private(set) var snapshots: [[SortingBar]] = []
    var onUpdate: (Int) -> Void = { _ in }

    func append(_ bars: [SortingBar]) {
        snapshots.append(bars)
        onUpdate(snapshots.count)
    }
}
