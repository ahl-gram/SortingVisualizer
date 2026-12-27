import Testing
@testable import SortingVisualizerApp

/// Bubble Sort at top speed on 6 reversed bars. Every wait is for a condition, with a deadline.
@MainActor
@Suite(.serialized)
struct CountersTests {
    private static let values = [60, 50, 40, 30, 20, 10]
    private static let speed = AppConstants.Animation.maxAnimationSpeed
    private static let pollInterval = Duration.milliseconds(5)
    private static let waitLimit = Duration.seconds(20)

    @Test func aFinishedSortCountsEveryStepItTook() async throws {
        let viewModel = Self.bubbleSort()

        viewModel.startSorting(animationSpeed: Self.speed)
        let finished = await Self.waitUntil { !viewModel.isSorting && !viewModel.isPaused }

        try #require(finished)
        let expected = await Self.countsOfAWholeSort()
        #expect(expected.comparisons > 0)
        #expect(viewModel.counts == expected)
    }

    @Test func countingCarriesOnThroughPauseAndResume() async throws {
        let viewModel = Self.bubbleSort()
        viewModel.startSorting(animationSpeed: Self.speed)
        let partWay = await Self.waitUntil { viewModel.counts.comparisons >= 3 }
        try #require(partWay)

        viewModel.pauseSorting()
        let held = await Self.waitUntil { viewModel.isHoldingBeforeNextStep }
        try #require(held)
        let countedWhilePaused = viewModel.counts
        viewModel.startSorting(animationSpeed: Self.speed)
        let finished = await Self.waitUntil { !viewModel.isSorting && !viewModel.isPaused }

        try #require(finished)
        let expected = await Self.countsOfAWholeSort()
        #expect(countedWhilePaused.comparisons >= 3)
        #expect(viewModel.counts == expected)
    }

    @Test func startingASortResetsTheCounts() async throws {
        let viewModel = Self.bubbleSort()
        viewModel.startSorting(animationSpeed: Self.speed)
        let finished = await Self.waitUntil { !viewModel.isSorting && !viewModel.isPaused }
        try #require(finished)
        let countedBefore = viewModel.counts

        viewModel.startSorting(animationSpeed: Self.speed)

        #expect(countedBefore.comparisons > 0)
        #expect(viewModel.counts == OperationCounts())
        viewModel.stopSorting()
    }

    @Test func theSortsNameStandsInFrontOfTheCountsWhenItIsGiven() {
        let counts = [SortingStep<Int>.compare(0, 1), .swap(0, 1)].reduce(OperationCounts()) { $0.adding($1) }

        #expect(CountersView(counts: counts).text == "1 comparisons · 6 array accesses")
        #expect(CountersView(counts: counts, algorithmName: "Quick Sort").text == "Quick Sort · 1 comparisons · 6 array accesses")
    }

    private static func bubbleSort() -> SortingViewModel {
        let viewModel = SortingViewModel(audioManager: .muted())
        viewModel.theme = .classic
        viewModel.selectedAlgorithm = .bubble
        viewModel.bars = values.map { SortingBar(value: $0) }
        return viewModel
    }

    /// The counts of every step Bubble Sort reports for these values, run directly.
    private static func countsOfAWholeSort() async -> OperationCounts {
        let sort = SortingAlgorithmType.getSortingFunction(for: .bubble)
        var steps: [SortingStep<Int>] = []
        _ = await sort(values) { step, _ in
            steps.append(step)
            return true
        }
        return steps.reduce(OperationCounts()) { $0.adding($1) }
    }

    private static func waitUntil(_ condition: () -> Bool) async -> Bool {
        let deadline = ContinuousClock.now + waitLimit
        while !condition() {
            guard ContinuousClock.now < deadline else { return false }
            try? await Task.sleep(for: pollInterval)
        }
        return true
    }
}
