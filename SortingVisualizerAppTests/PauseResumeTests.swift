import Combine
import Testing
@testable import SortingVisualizerApp

/// Bubble Sort at top speed on reversed bars, paused once its first pass has put a bar in place.
/// Every wait is for a condition, with a deadline: no test sleeps for a fixed time.
@MainActor
@Suite(.serialized, .timeLimit(.minutes(1)))
struct PauseResumeTests {
    private static let barCount = 10
    private static let speed = AppConstants.Animation.maxAnimationSpeed
    private static let pollInterval = Duration.milliseconds(5)
    private static let waitLimit = Duration.seconds(20)

    @Test func pausingKeepsTheBarsWhereTheSortLeftThem() async throws {
        let viewModel = try await viewModelPausedAfterFirstPass()

        // Held: the sort has finished the step in flight, asked for its next one and been refused
        let held = await waitUntil { viewModel.isHoldingBeforeNextStep }

        try #require(held, "the paused sort never held")
        #expect(viewModel.isPaused)
        #expect(!viewModel.isSorting)
        #expect(viewModel.bars.contains { $0.state == .sorted })
        #expect(!viewModel.bars.contains { $0.state == .comparing || $0.state == .merging })
        viewModel.stopSorting()
    }

    @Test func resumingDoesNotCompareBarsAlreadyInPlace() async throws {
        let viewModel = try await viewModelPausedAfterFirstPass()
        let history = BarsHistory()
        let subscription = viewModel.$bars.sink { history.snapshots.append($0) }
        defer { subscription.cancel() }

        viewModel.startSorting(animationSpeed: Self.speed)
        let finished = await waitUntil { !viewModel.isSorting && !viewModel.isPaused }

        try #require(finished, "resumed sort never finished")
        #expect(viewModel.bars.map(\.value) == viewModel.bars.map(\.value).sorted())
        var inPlace = Set(history.snapshots.first?.filter { $0.state == .sorted }.map(\.id) ?? [])
        for bars in history.snapshots {
            let rechecked = bars.filter { $0.state == .comparing && inPlace.contains($0.id) }
            #expect(rechecked.isEmpty, "compared a bar already in place: \(rechecked.map(\.value))")
            inPlace.formUnion(bars.filter { $0.state == .sorted }.map(\.id))
        }
    }

    @Test func randomizingDiscardsAPausedSort() async throws {
        let viewModel = try await viewModelPausedAfterFirstPass()
        let pausedSort = try #require(viewModel.sortingTask)

        viewModel.randomizeArray(size: Self.barCount)
        let randomized = Self.picture(viewModel.bars)
        await pausedSort.value

        #expect(!viewModel.isPaused)
        #expect(Self.picture(viewModel.bars) == randomized)
    }

    @Test func aRunPicksUpANewSpeedBetweenSteps() async {
        let slow = SortingAnimator.stepDelay(forSpeed: AppConstants.Animation.minAnimationSpeed)
        let fast = SortingAnimator.stepDelay(forSpeed: Self.speed)
        let recorder = PauseRecorder()
        let audioManager = AudioManager()
        audioManager.setSound(.off)

        await SortingAnimator.runSortingAlgorithm(
            type: .bubble,
            bars: [3, 2, 1].map { SortingBar(value: $0) },
            animationSpeed: AppConstants.Animation.minAnimationSpeed,
            audioManager: audioManager,
            updateBars: { _ in },
            currentSpeed: { _ in recorder.speedForNextStep() },
            pause: { recorder.pauses.append($0) }
        )

        #expect(recorder.pauses.first == slow)
        #expect(recorder.pauses.count > 1)
        #expect(recorder.pauses.dropFirst().allSatisfy { $0 <= fast })
    }

    private func viewModelPausedAfterFirstPass() async throws -> SortingViewModel {
        let viewModel = SortingViewModel(audioManager: .muted())
        viewModel.theme = .classic
        viewModel.selectedAlgorithm = .bubble
        viewModel.bars = (1...Self.barCount).reversed().map { SortingBar(value: $0 * 10) }
        viewModel.startSorting(animationSpeed: Self.speed)
        let firstBarInPlace = await waitUntil { viewModel.bars.contains { $0.state == .sorted } }
        try #require(firstBarInPlace, "first pass never finished")
        viewModel.pauseSorting()
        return viewModel
    }

    /// What the screen shows: each bar's identity, height and color, in order.
    private static func picture(_ bars: [SortingBar]) -> [String] {
        bars.map { "\($0.id) \($0.value) \($0.state)" }
    }

    private func waitUntil(_ condition: () -> Bool) async -> Bool {
        let deadline = ContinuousClock.now + Self.waitLimit
        while !condition() {
            guard ContinuousClock.now < deadline else { return false }
            try? await Task.sleep(for: Self.pollInterval)
        }
        return true
    }
}

private final class BarsHistory {
    var snapshots: [[SortingBar]] = []
}

/// The first step runs at 1x; every later one at top speed, as if the speed changed during a pause.
private final class PauseRecorder {
    var pauses: [UInt64] = []
    private var steps = 0

    func speedForNextStep() -> Double {
        steps += 1
        return steps == 1 ? AppConstants.Animation.minAnimationSpeed : AppConstants.Animation.maxAnimationSpeed
    }
}
