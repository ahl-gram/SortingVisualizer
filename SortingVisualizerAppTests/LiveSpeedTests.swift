import Testing
@testable import SortingVisualizerApp

/// A sort started at the slowest speed would take about a minute (Bubble Sort, 10 reversed bars,
/// half a second a step). Speeding it up mid-sort must finish it within the deadline instead.
@MainActor
@Suite(.serialized)
struct LiveSpeedTests {
    private static let pollInterval = Duration.milliseconds(5)
    private static let deadline = Duration.seconds(15)

    @Test func speedingUpARunningSortTakesEffectFromItsNextStep() async throws {
        let viewModel = SortingViewModel(audioManager: .muted())
        viewModel.theme = .classic
        viewModel.selectedAlgorithm = .bubble
        viewModel.bars = (1...10).reversed().map { SortingBar(value: $0 * 10) }
        viewModel.startSorting(animationSpeed: AppConstants.Animation.minAnimationSpeed)

        viewModel.changeSpeed(to: AppConstants.Animation.maxAnimationSpeed)
        let finished = await waitUntil { !viewModel.isSorting && !viewModel.isPaused }

        #expect(finished, "the sort kept its slow speed")
        #expect(viewModel.bars.map(\.value) == viewModel.bars.map(\.value).sorted())
        viewModel.stopSorting()
    }

    private func waitUntil(_ condition: () -> Bool) async -> Bool {
        let end = ContinuousClock.now + Self.deadline
        while !condition() {
            guard ContinuousClock.now < end else { return false }
            try? await Task.sleep(for: Self.pollInterval)
        }
        return true
    }
}
