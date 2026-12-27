import SwiftUI
import Testing
@testable import SortingVisualizerApp

/// Four bars, stepped at top speed. Each of these sorts writes 100 and 200 over the 300 and the 500 before it
/// writes those back, so for one tap the tallest bar on screen is 200. Every check is made while the sort is
/// held. No test sleeps for a fixed time.
@MainActor
@Suite(.serialized)
struct BarScaleTests {
    private static let values = [300, 500, 100, 200]
    private static let speed = AppConstants.Animation.maxAnimationSpeed
    private static let mostTaps = 50
    private static let pollInterval = Duration.milliseconds(5)
    private static let waitLimit = Duration.seconds(20)

    @Test(arguments: [SortingAlgorithmType.merge, .radix, .radixMSD, .bucket])
    func barsKeepTheirScaleWhileASortWritesOverItsTallestBar(algorithm: SortingAlgorithmType) async throws {
        let viewModel = SortingViewModel(audioManager: .muted())
        viewModel.selectedAlgorithm = algorithm
        viewModel.bars = Self.values.map { SortingBar(value: $0) }
        let tallest = try #require(Self.values.max())
        var tallestOnScreen: [Int] = []
        var scales: [Int] = []

        repeat {
            viewModel.stepSorting(animationSpeed: Self.speed)
            let settled = await Self.waitUntil { viewModel.isHoldingBeforeNextStep || !viewModel.isPaused }
            try #require(settled, "tap \(scales.count + 1) never finished")
            tallestOnScreen.append(viewModel.bars.map(\.value).max() ?? 0)
            scales.append(viewModel.tallestValue)
        } while viewModel.isPaused && scales.count < Self.mostTaps
        viewModel.stopSorting()

        try #require(tallestOnScreen.contains { $0 < tallest }, "the sort never wrote over its tallest bar")
        #expect(Set(scales) == [tallest])
    }

    @Test func theBarsAreDrawnToTheScaleTheyAreHandedNotToTheTallestOnScreen() {
        let view = BarsView(
            bars: [100, 200, 100, 200].map { SortingBar(value: $0) },
            tallestValue: 500,
            counts: OperationCounts(),
            theme: .classic,
            safeAreaInsets: EdgeInsets()
        )

        #expect(view.layout(in: CGSize(width: 750, height: 332)).maxValue == 500)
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
