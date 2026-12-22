import Foundation
@testable import SortingVisualizerApp

/// Every bars array SortingAnimator published during one run, in order, and the total
/// pause it asked for. Pauses are recorded, not slept, so runs are instant at any speed.
struct AnimatorRun {
    static let noDelaySpeed = Double.greatestFiniteMagnitude

    let initialBars: [SortingBar]
    let snapshots: [[SortingBar]]
    let requestedPause: UInt64

    /// `cancellingAt`: cancel the run's task from inside that update (1-based), as Stop does.
    @MainActor
    static func record(
        _ algorithm: SortingAlgorithmType,
        on values: [Int],
        cancellingAt cancelUpdate: Int? = nil,
        animationSpeed: Double = noDelaySpeed,
        soundOn: Bool = false,
        audioManager: AudioManager = .muted()
    ) async -> AnimatorRun {
        let bars = values.map { SortingBar(value: $0) }
        let recorder = SnapshotRecorder()
        audioManager.setSound(soundOn ? .medium : .off)
        let task = Task {
            await SortingAnimator.runSortingAlgorithm(
                type: algorithm,
                bars: bars,
                animationSpeed: animationSpeed,
                audioManager: audioManager,
                updateBars: { recorder.append($0) },
                pause: { recorder.pause($0) }
            )
        }
        recorder.onUpdate = { count in
            if count == cancelUpdate { task.cancel() }
        }
        await task.value
        return AnimatorRun(initialBars: bars, snapshots: recorder.snapshots, requestedPause: recorder.requestedPause)
    }

    var finalBars: [SortingBar] {
        snapshots.last ?? initialBars
    }

    /// Keeps the first bar for a repeated ID rather than trapping, so a bug that duplicates
    /// a bar fails the tests instead of crashing the whole test run.
    func values(byID bars: [SortingBar]) -> [UUID: Int] {
        Dictionary(bars.map { ($0.id, $0.value) }, uniquingKeysWith: { first, _ in first })
    }
}

private final class SnapshotRecorder {
    private(set) var snapshots: [[SortingBar]] = []
    private(set) var requestedPause: UInt64 = 0
    var onUpdate: (Int) -> Void = { _ in }

    func pause(_ nanoseconds: UInt64) {
        requestedPause += nanoseconds
    }

    func append(_ bars: [SortingBar]) {
        snapshots.append(bars)
        onUpdate(snapshots.count)
    }
}
