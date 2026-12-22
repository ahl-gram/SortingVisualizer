import Testing
@testable import SortingVisualizerApp

/// Bubble Sort at top speed on 5 bars, so a whole sort and its sweep finish in about a second.
/// Every wait is for a condition, with a deadline.
@MainActor
@Suite(.serialized)
struct ReplayInputTests {
    private static let barCount = 5
    private static let speed = AppConstants.Animation.maxAnimationSpeed
    private static let pollInterval = Duration.milliseconds(5)
    private static let waitLimit = Duration.seconds(20)

    @Test func startAfterAFinishedSortReplaysTheSameInput() async throws {
        let (viewModel, input) = try await Self.viewModelAfterAFinishedSort()

        viewModel.startSorting(animationSpeed: Self.speed)

        #expect(Self.picture(viewModel.bars) == input)
        viewModel.stopSorting()
    }

    @Test func stepAfterAFinishedSortReplaysTheSameInput() async throws {
        let (viewModel, input) = try await Self.viewModelAfterAFinishedSort()

        viewModel.stepSorting(animationSpeed: Self.speed)

        #expect(Self.picture(viewModel.bars) == input)
        viewModel.stopSorting()
    }

    @Test func pickingAnotherAlgorithmRestoresTheInput() async throws {
        let (viewModel, input) = try await Self.viewModelAfterAFinishedSort()

        viewModel.selectedAlgorithm = .insertion

        #expect(Self.picture(viewModel.bars) == input)
    }

    @Test func pickingAnotherAlgorithmDiscardsAPausedSortAndRestoresTheInput() async throws {
        let viewModel = SortingViewModel(audioManager: .muted())
        viewModel.theme = .classic
        viewModel.selectedAlgorithm = .bubble
        viewModel.randomizeArray(size: Self.barCount)
        let input = Self.picture(viewModel.bars)
        viewModel.stepSorting(animationSpeed: Self.speed)
        let held = await Self.waitUntil { viewModel.isHoldingBeforeNextStep }
        try #require(held)

        viewModel.selectedAlgorithm = .insertion

        #expect(!viewModel.isPaused)
        #expect(Self.picture(viewModel.bars) == input)
    }

    @Test func randomizeAfterAFinishedSortStartsTheNextSortFromTheNewArray() async throws {
        let (viewModel, _) = try await Self.viewModelAfterAFinishedSort()

        viewModel.randomizeArray(size: Self.barCount)
        let newInput = Self.picture(viewModel.bars)
        viewModel.startSorting(animationSpeed: Self.speed)

        #expect(Self.picture(viewModel.bars) == newInput)
        viewModel.stopSorting()
    }

    /// A finished Bubble Sort, and the array it started from as the screen showed it.
    private static func viewModelAfterAFinishedSort() async throws -> (SortingViewModel, [String]) {
        let viewModel = SortingViewModel(audioManager: .muted())
        viewModel.theme = .classic
        viewModel.selectedAlgorithm = .bubble
        viewModel.randomizeArray(size: barCount)
        let input = picture(viewModel.bars)
        viewModel.startSorting(animationSpeed: speed)
        let finished = await waitUntil { !viewModel.isSorting && !viewModel.isPaused }
        try #require(finished, "the first sort never finished")
        return (viewModel, input)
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
}
