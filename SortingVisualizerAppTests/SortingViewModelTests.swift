import Testing
@testable import SortingVisualizerApp

/// Timing-based: a sort of already-sorted bars finishes quickly, then the completion sweep
/// lights one bar per step delay. These tests tap Stop while that sweep is running.
@MainActor
@Suite(.serialized)
struct SortingViewModelTests {
    private static let barCount = 20
    private static let speed = AppConstants.Animation.maxAnimationSpeed
    private static let stepDelay = Duration.nanoseconds(Int(Double(AppConstants.Animation.baseDelay) / speed))
    /// Longer than a whole sweep: one delay per bar, plus its two-delay closing pause, doubled.
    private static let longerThanASweep = stepDelay * (barCount + 2) * 2
    private static let pollInterval = Duration.milliseconds(5)
    private static let waitLimit = Duration.seconds(10)

    @Test(arguments: [2, 10, 25, 99, 100])
    func uniformDistributionSpansTheWholeRangeWithoutRepeats(size: Int) {
        let viewModel = SortingViewModel()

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

    @Test func stopDuringTheCompletionSweepLeavesTheBarsUnsorted() async throws {
        let viewModel = try await viewModelInCompletionSweep()

        viewModel.stopSorting()
        try await Task.sleep(for: Self.longerThanASweep)

        #expect(viewModel.bars.allSatisfy { $0.state == .unsorted })
    }

    @Test func aStoppedSweepDoesNotEndTheNextSort() async throws {
        let viewModel = try await viewModelInCompletionSweep()

        viewModel.stopSorting()
        viewModel.bars = Self.bars(values: (1...Self.barCount).reversed())
        viewModel.startSorting(animationSpeed: AppConstants.Animation.minAnimationSpeed)
        try await Task.sleep(for: Self.longerThanASweep)

        #expect(viewModel.isSorting)
        viewModel.stopSorting()
    }

    @Test func shrinkingTheArrayAfterStoppingTheSweepDoesNotCrash() async throws {
        let viewModel = try await viewModelInCompletionSweep()
        let smallerSize = Self.barCount / 4

        viewModel.stopSorting()
        viewModel.randomizeArray(size: smallerSize)
        try await Task.sleep(for: Self.longerThanASweep)

        #expect(viewModel.bars.count == smallerSize)
    }

    private func viewModelInCompletionSweep() async throws -> SortingViewModel {
        let viewModel = SortingViewModel()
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
