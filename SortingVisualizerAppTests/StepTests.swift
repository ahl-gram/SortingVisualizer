import Combine
import Testing
@testable import SortingVisualizerApp

/// Bubble Sort at top speed. A stepped sort is checked once it is held: it has asked for its next step
/// and been refused, so nothing can move until the next Step. No test sleeps for a fixed time.
@MainActor
@Suite(.serialized)
struct StepTests {
    private static let barCount = 10
    private static let speed = AppConstants.Animation.maxAnimationSpeed
    private static let pollInterval = Duration.milliseconds(5)
    private static let waitLimit = Duration.seconds(20)
    /// The bar updates one operation publishes: a swap or a mark publishes one, a compare two, a write three.
    private static let updatesPerOperation = 1...3

    @Test func stepBeforeASortStartsItAndHoldsAfterOneComparison() async throws {
        let viewModel = Self.bubbleSort(values: (1...Self.barCount).reversed())
        let before = Self.picture(viewModel.bars)
        let history = BarsHistory()
        let subscription = viewModel.$bars.dropFirst().sink { history.snapshots.append($0) }
        defer { subscription.cancel() }

        viewModel.stepSorting(animationSpeed: Self.speed)
        let held = await waitUntil { viewModel.isHoldingBeforeNextStep }

        try #require(held, "the stepped sort never held")
        #expect(viewModel.isPaused)
        #expect(!viewModel.isSorting)
        // Bubble Sort's first operation compares bars 0 and 1: they light up, then go back unchanged
        #expect(history.snapshots.filter { $0.contains { $0.state == .comparing } }.count == 1)
        #expect(Self.picture(viewModel.bars) == before)
        viewModel.stopSorting()
    }

    @Test func eachStepRunsOneOperationAndHolds() async throws {
        let viewModel = try await Self.bubbleSortPausedMidway()
        let history = BarsHistory()
        let subscription = viewModel.$bars.dropFirst().sink { history.snapshots.append($0) }
        defer { subscription.cancel() }

        for _ in 1...3 {
            let updatesBefore = history.snapshots.count
            viewModel.stepSorting(animationSpeed: Self.speed)
            let held = await waitUntil { viewModel.isHoldingBeforeNextStep }

            try #require(held, "the stepped sort never held")
            #expect(Self.updatesPerOperation.contains(history.snapshots.count - updatesBefore))
            #expect(viewModel.isPaused)
        }
        viewModel.stopSorting()
    }

    @Test func everyStepLandsOnAComparisonASwapOrAWrite() async throws {
        let viewModel = Self.bubbleSort(values: (1...6).reversed())
        let history = BarsHistory()
        let subscription = viewModel.$bars.dropFirst().sink { history.snapshots.append($0) }
        defer { subscription.cancel() }
        var taps = 0

        repeat {
            let updatesBefore = history.snapshots.count
            let valuesBefore = viewModel.bars.map(\.value)
            viewModel.stepSorting(animationSpeed: Self.speed)
            taps += 1
            let settled = await waitUntil { viewModel.isHoldingBeforeNextStep || !viewModel.isPaused }
            try #require(settled, "tap \(taps) never finished")

            let updates = history.snapshots.dropFirst(updatesBefore)
            let compared = updates.contains { $0.contains { $0.state == .comparing || $0.state == .merging } }
            let moved = viewModel.bars.map(\.value) != valuesBefore
            #expect(compared || moved, "tap \(taps) showed no comparison, swap or write")
        } while viewModel.isPaused && taps < 50

        #expect(taps < 50, "stepping never reached the end of the sort")
        viewModel.stopSorting()
    }

    @Test func steppingThroughToTheEndPlaysTheSweepAndFinishes() async throws {
        let viewModel = Self.bubbleSort(values: [10, 20, 30])
        var steps = 0

        repeat {
            viewModel.stepSorting(animationSpeed: Self.speed)
            steps += 1
            let settled = await waitUntil { viewModel.isHoldingBeforeNextStep || !viewModel.isPaused }
            try #require(settled, "step \(steps) never finished")
        } while viewModel.isPaused && steps < 50
        let finished = await waitUntil { !viewModel.isSorting && !viewModel.isPaused }

        #expect(steps < 50, "stepping never reached the end of the sort")
        #expect(finished)
        #expect(viewModel.bars.allSatisfy { $0.state == .sorted })
    }

    @Test func stepDoesNothingWhileASortRuns() async throws {
        let viewModel = Self.bubbleSort(values: (1...Self.barCount).reversed())
        viewModel.startSorting(animationSpeed: Self.speed)

        viewModel.stepSorting(animationSpeed: Self.speed)

        #expect(viewModel.isSorting)
        #expect(!viewModel.isPaused)
        viewModel.stopSorting()
    }

    private static func bubbleSort(values: some Sequence<Int>) -> SortingViewModel {
        let viewModel = SortingViewModel(audioManager: .muted())
        viewModel.theme = .classic
        viewModel.selectedAlgorithm = .bubble
        viewModel.bars = values.map { SortingBar(value: $0 * 10) }
        return viewModel
    }

    private static func bubbleSortPausedMidway() async throws -> SortingViewModel {
        let viewModel = bubbleSort(values: (1...barCount).reversed())
        viewModel.startSorting(animationSpeed: speed)
        let firstBarInPlace = await waitUntil { viewModel.bars.contains { $0.state == .sorted } }
        try #require(firstBarInPlace, "first pass never finished")
        viewModel.pauseSorting()
        let held = await waitUntil { viewModel.isHoldingBeforeNextStep }
        try #require(held, "the paused sort never held")
        return viewModel
    }

    /// What the screen shows: each bar's identity, height and color, in order.
    private static func picture(_ bars: [SortingBar]) -> [String] {
        bars.map { "\($0.id) \($0.value) \($0.state)" }
    }

    private static func waitUntil(_ condition: () -> Bool) async -> Bool {
        let deadline = ContinuousClock.now + waitLimit
        while !condition() {
            guard ContinuousClock.now < deadline else { return false }
            try? await Task.sleep(for: pollInterval)
        }
        return true
    }

    private func waitUntil(_ condition: () -> Bool) async -> Bool {
        await Self.waitUntil(condition)
    }
}

private final class BarsHistory {
    var snapshots: [[SortingBar]] = []
}
