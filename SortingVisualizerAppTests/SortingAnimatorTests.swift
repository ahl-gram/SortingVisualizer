import Foundation
import Testing
@testable import SortingVisualizerApp

@MainActor
struct SortingAnimatorTests {
    private static let maxComparingBars = 2
    private static let maxMergingBars = 1
    private static let stopUpdate = 5
    /// A step already under way when Stop lands can still publish the rest of itself.
    private static let maxUpdatesFinishingAStep = 2

    @Test(arguments: SortingAlgorithmType.allCases)
    func endsWithTheSortedValuesAllMarkedSorted(_ algorithm: SortingAlgorithmType) async {
        for input in TestInputs.animatorInputs(for: algorithm) {
            let run = await AnimatorRun.record(algorithm, on: input)
            #expect(run.finalBars.map(\.value) == input.sorted(), "input: \(input)")
            #expect(run.finalBars.allSatisfy { $0.state == .sorted }, "input: \(input)")
        }
    }

    @Test(arguments: SortingAlgorithmType.allCases)
    func neverAddsOrLosesABar(_ algorithm: SortingAlgorithmType) async {
        for input in TestInputs.animatorInputs(for: algorithm) {
            let run = await AnimatorRun.record(algorithm, on: input)
            let ids = Set(run.initialBars.map(\.id))
            let changed = run.snapshots.firstIndex { $0.count != ids.count || Set($0.map(\.id)) != ids }
            #expect(changed == nil, "update \(changed ?? 0), input: \(input)")
        }
    }

    @Test(arguments: SortingAlgorithmType.allCases)
    func swapsMoveTheBarsThemselves(_ algorithm: SortingAlgorithmType) async {
        for input in TestInputs.animatorInputs(for: algorithm) {
            let steps = await SortRun.record(algorithm, on: input).steps
            guard !steps.contains(where: \.isMerge) else { continue }
            let run = await AnimatorRun.record(algorithm, on: input)
            #expect(run.values(byID: run.finalBars) == run.values(byID: run.initialBars), "input: \(input)")
        }
    }

    @Test(arguments: SortingAlgorithmType.allCases)
    func clearsEachHighlightBeforeTheNext(_ algorithm: SortingAlgorithmType) async {
        for input in TestInputs.animatorInputs(for: algorithm) {
            let run = await AnimatorRun.record(algorithm, on: input)
            let overHighlighted = run.snapshots.firstIndex {
                $0.count { $0.state == .comparing } > Self.maxComparingBars
                    || $0.count { $0.state == .merging } > Self.maxMergingBars
            }
            #expect(overHighlighted == nil, "update \(overHighlighted.map { $0 + 1 } ?? 0) of \(run.snapshots.count), input: \(input)")
        }
    }

    @Test func aMovedBarIsTheOnlyOneLitAndItIsLitInItsNewPlace() async throws {
        for input in TestInputs.animatorInputs(for: .cube) where input.count > 1 {
            let destinations = await SortRun.record(.cube, on: input).moves.map { $0[1] }
            try #require(!destinations.isEmpty, "input: \(input)")
            let run = await AnimatorRun.record(.cube, on: input)
            let litBars = run.snapshots.map { bars in bars.indices.filter { bars[$0].state == .comparing } }
            #expect(litBars.filter { $0.count == 1 } == destinations.map { [$0] }, "input: \(input)")
        }
    }

    /// Bogo Sort is left out: its shuffles are random, so two runs do different work.
    @Test(arguments: SortingAlgorithmType.allCases.filter { $0 != .bogo })
    func soundDoesNotChangeHowLongStepsPause(_ algorithm: SortingAlgorithmType) async {
        let input = TestInputs.stopInput(for: algorithm)
        let speed = AppConstants.Animation.maxAnimationSpeed
        let soundOff = await AnimatorRun.record(algorithm, on: input, animationSpeed: speed, soundOn: false)
        let soundOn = await AnimatorRun.record(algorithm, on: input, animationSpeed: speed, soundOn: true)
        #expect(soundOn.requestedPause == soundOff.requestedPause)
    }

    @Test(arguments: SortingAlgorithmType.allCases)
    func stopsUpdatingRightAfterCancel(_ algorithm: SortingAlgorithmType) async {
        let input = TestInputs.stopInput(for: algorithm)
        let run = await AnimatorRun.record(algorithm, on: input, cancellingAt: Self.stopUpdate)
        #expect(run.snapshots.count >= Self.stopUpdate, "run ended before Stop")
        #expect(run.snapshots.count <= Self.stopUpdate + Self.maxUpdatesFinishingAStep)
        #expect(!run.finalBars.allSatisfy { $0.state == .sorted })
    }
}

private extension SortingStep {
    var isMerge: Bool {
        if case .merge = self { true } else { false }
    }
}
