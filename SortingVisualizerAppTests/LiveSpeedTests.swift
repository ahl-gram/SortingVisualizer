import Testing
@testable import SortingVisualizerApp

/// The sort's pauses are recorded, not slept, and the speed is changed from inside the first one.
@MainActor
@Suite(.timeLimit(.minutes(1)))
struct LiveSpeedTests {
    @Test func speedingUpARunningSortTakesEffectFromItsNextStep() async throws {
        let slow = SortingAnimator.stepDelay(forSpeed: AppConstants.Animation.minAnimationSpeed)
        let fast = SortingAnimator.stepDelay(forSpeed: AppConstants.Animation.maxAnimationSpeed)
        let recorder = PauseRecorder()
        let viewModel = SortingViewModel(audioManager: .muted(), pause: { recorder.pause($0) })
        viewModel.theme = .classic
        viewModel.sound = .off
        viewModel.selectedAlgorithm = .bubble
        viewModel.bars = (1...3).reversed().map { SortingBar(value: $0 * 10) }
        recorder.onFirstPause = { [weak viewModel] in
            viewModel?.changeSpeed(to: AppConstants.Animation.maxAnimationSpeed)
        }

        viewModel.startSorting(animationSpeed: AppConstants.Animation.minAnimationSpeed)
        try await #require(viewModel.sortingTask).value

        #expect(recorder.pauses.first == slow)
        #expect(recorder.pauses.count > 1)
        #expect(recorder.pauses.dropFirst().allSatisfy { $0 == fast }, "\(recorder.pauses)")
        #expect(viewModel.bars.map(\.value) == viewModel.bars.map(\.value).sorted())
        #expect(!viewModel.isSorting)
    }
}

@MainActor
private final class PauseRecorder {
    private(set) var pauses: [UInt64] = []
    var onFirstPause: () -> Void = {}

    func pause(_ nanoseconds: UInt64) {
        if pauses.isEmpty { onFirstPause() }
        pauses.append(nanoseconds)
    }
}
