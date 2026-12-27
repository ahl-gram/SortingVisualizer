import Testing
@testable import SortingVisualizerApp

/// A sort of already-sorted bars finishes quickly, then the completion sweep lights one bar per
/// step delay. These tests stop the sort while that sweep runs, then wait for its task to end,
/// so whatever the stopped task could still do has happened. No test sleeps for a fixed time.
@MainActor
@Suite(.serialized, .timeLimit(.minutes(1)))
struct SortingViewModelTests {
    private static let barCount = 20
    private static let speed = AppConstants.Animation.maxAnimationSpeed
    private static let pollInterval = Duration.milliseconds(5)
    private static let waitLimit = Duration.seconds(10)

    @Test(arguments: [2, 10, 25, 99, 100])
    func uniformDistributionSpansTheWholeRangeWithoutRepeats(size: Int) {
        let viewModel = SortingViewModel(audioManager: .muted())
        viewModel.theme = .classic

        viewModel.randomizeArray(size: size, isUniformDistribution: true)

        let values = viewModel.bars.map(\.value)
        #expect(values.min() == AppConstants.BarGeneration.minHeight)
        #expect(values.max() == AppConstants.BarGeneration.maxHeight)
        #expect(Set(values).count == size)
    }

    @Test func anUninterruptedSortEndsAfterItsSweep() async throws {
        let viewModel = try await viewModelInCompletionSweep()

        let ended = await waitUntil { !viewModel.isSorting }

        #expect(ended)
        #expect(viewModel.bars.allSatisfy { $0.state == .sorted })
    }

    /// At the sort's own speed this sweep would take 3 seconds: half a second a bar, then a second at the end.
    @Test func theSweepRunsAtTopSpeedHoweverSlowTheSortWas() async throws {
        let viewModel = SortingViewModel(audioManager: .muted())
        viewModel.theme = .classic
        viewModel.selectedAlgorithm = .bubble
        viewModel.bars = Self.bars(values: 1...4)
        viewModel.startSorting(animationSpeed: AppConstants.Animation.minAnimationSpeed)
        let sweepStarted = await waitUntil { viewModel.bars.contains { $0.state == .completed } }
        try #require(sweepStarted, "completion sweep never started")

        let start = ContinuousClock.now
        let ended = await waitUntil { !viewModel.isSorting }

        #expect(ended)
        #expect(ContinuousClock.now - start < .seconds(1.5))
    }

    @Test func pausingTheSweepHoldsItUntilStartResumesIt() async throws {
        let viewModel = try await viewModelInCompletionSweep()

        viewModel.pauseSorting()
        let held = await waitUntil { viewModel.isHoldingBeforeNextStep }
        try #require(held, "the paused sweep never held")
        #expect(viewModel.isPaused)

        viewModel.startSorting(animationSpeed: Self.speed)
        let ended = await waitUntil { !viewModel.isSorting }
        #expect(ended)
        #expect(!viewModel.isPaused)
    }

    @Test func stopDuringTheCompletionSweepLeavesTheBarsUnsorted() async throws {
        let viewModel = try await viewModelInCompletionSweep()
        let sweep = try #require(viewModel.sortingTask)

        viewModel.stopSorting()
        await sweep.value

        #expect(viewModel.bars.allSatisfy { $0.state == .unsorted })
    }

    @Test func aStoppedSweepDoesNotEndTheNextSort() async throws {
        let viewModel = try await viewModelInCompletionSweep()
        let sweep = try #require(viewModel.sortingTask)

        viewModel.stopSorting()
        viewModel.bars = Self.bars(values: (1...Self.barCount).reversed())
        viewModel.startSorting(animationSpeed: AppConstants.Animation.minAnimationSpeed)
        await sweep.value

        #expect(viewModel.isSorting)
        viewModel.stopSorting()
    }

    @Test func shrinkingTheArrayAfterStoppingTheSweepDoesNotCrash() async throws {
        let viewModel = try await viewModelInCompletionSweep()
        let smallerSize = Self.barCount / 4
        let sweep = try #require(viewModel.sortingTask)

        viewModel.stopSorting()
        viewModel.randomizeArray(size: smallerSize)
        await sweep.value

        #expect(viewModel.bars.count == smallerSize)
    }

    private func viewModelInCompletionSweep() async throws -> SortingViewModel {
        let viewModel = SortingViewModel(audioManager: .muted())
        viewModel.theme = .classic
        viewModel.selectedAlgorithm = .bubble
        viewModel.bars = Self.bars(values: 1...Self.barCount)
        viewModel.startSorting(animationSpeed: Self.speed)
        let sweepStarted = await waitUntil { viewModel.bars.contains { $0.state == .completed } }
        try #require(sweepStarted, "completion sweep never started")
        return viewModel
    }

    private func waitUntil(_ condition: () -> Bool) async -> Bool {
        let deadline = ContinuousClock.now + Self.waitLimit
        while !condition() {
            guard ContinuousClock.now < deadline else { return false }
            try? await Task.sleep(for: Self.pollInterval)
        }
        return true
    }

    private static func bars(values: some Sequence<Int>) -> [SortingBar] {
        values.map { SortingBar(value: $0 * 10) }
    }
}
