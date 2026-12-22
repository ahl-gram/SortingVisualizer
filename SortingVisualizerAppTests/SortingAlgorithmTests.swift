import Testing
@testable import SortingVisualizerApp

struct SortingAlgorithmTests {
    @Test(arguments: SortingAlgorithmType.allCases)
    func returnsTheSortedArray(_ algorithm: SortingAlgorithmType) async {
        for input in TestInputs.inputs(for: algorithm) {
            let run = await SortRun.record(algorithm, on: input)
            #expect(run.output == input.sorted(), "input: \(input)")
        }
    }

    @Test(arguments: SortingAlgorithmType.allCases)
    func reportsCompletedOnceAsTheLastStep(_ algorithm: SortingAlgorithmType) async {
        for input in TestInputs.inputs(for: algorithm) {
            let run = await SortRun.record(algorithm, on: input)
            #expect(run.completedCount == 1, "input: \(input)")
            #expect(run.steps.last?.isCompleted == true, "input: \(input)")
        }
    }

    @Test(arguments: SortingAlgorithmType.allCases)
    func reportsOnlyIndicesInsideTheArray(_ algorithm: SortingAlgorithmType) async {
        for input in TestInputs.inputs(for: algorithm) {
            let run = await SortRun.record(algorithm, on: input)
            #expect(run.outOfBoundsSteps.isEmpty, "input: \(input)")
        }
    }

    @Test func heapSortNeverSwapsABarWithItself() async {
        for input in TestInputs.inputs(for: .heap) {
            let run = await SortRun.record(.heap, on: input)
            #expect(!run.steps.contains { $0.isSelfSwap }, "input: \(input)")
        }
    }

    @Test func cocktailShakerSortFinishesBarsFromBothEnds() async {
        let run = await SortRun.record(.cocktailShaker, on: [50, 20, 60, 10, 40, 30])
        #expect(run.markedSorted == [5, 0, 4, 1])
    }

    @Test func gnomeSortWalksForwardAgainAfterPlacingABar() async {
        let run = await SortRun.record(.gnome, on: [20, 30, 10])
        #expect(run.comparedPairs == [[0, 1], [1, 2], [0, 1], [0, 1], [1, 2]])
    }

    @Test func combSortShrinksItsGapDownToNeighbors() async {
        let run = await SortRun.record(.comb, on: Array((1...13).reversed()))
        let gaps = run.comparedPairs.map { $0[1] - $0[0] }
        let gapOfEachPass = gaps.reduce(into: [Int]()) { if $0.last != $1 { $0.append($1) } }
        #expect(gapOfEachPass == [10, 7, 5, 3, 2, 1])
    }

    @Test func oddEvenSortStopsOnceBothSetsOfPairsAreInOrder() async {
        let run = await SortRun.record(.oddEven, on: [10, 20, 30, 40, 50, 60])
        #expect(run.comparedPairs == [[1, 2], [3, 4], [0, 1], [2, 3], [4, 5]])
    }

    @Test(arguments: [SortingAlgorithmType.cocktailShaker, .gnome, .comb, .oddEven])
    func marksOnlyBarsInTheirFinalPlace(_ algorithm: SortingAlgorithmType) async {
        for input in TestInputs.inputs(for: algorithm) {
            let run = await SortRun.record(algorithm, on: input)
            #expect(run.barsMarkedTooEarly.isEmpty, "input: \(input)")
        }
    }

    /// These sorts swap one bar left until it is in place, so every comparison on the way is of that bar.
    @Test(arguments: [SortingAlgorithmType.insertion, .shell, .gnome, .tim, .cube])
    func comparesTheBarBeingPlaced(_ algorithm: SortingAlgorithmType) async {
        for input in TestInputs.inputs(for: algorithm) {
            let run = await SortRun.record(algorithm, on: input)
            #expect(run.comparisonsMissingTheMovedBar.isEmpty, "input: \(input)")
        }
    }

    @Test(arguments: SortingAlgorithmType.allCases)
    func replayingTheStepsGivesTheReturnedArray(_ algorithm: SortingAlgorithmType) async throws {
        for input in TestInputs.inputs(for: algorithm) {
            let run = await SortRun.record(algorithm, on: input)
            try #require(run.outOfBoundsSteps.isEmpty, "input: \(input)")
            #expect(run.replayed == run.output, "input: \(input)")
        }
    }
}
