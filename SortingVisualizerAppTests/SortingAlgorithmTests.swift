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

    @Test func bitonicSortComparesInAFixedPattern() async {
        let run = await SortRun.record(.bitonic, on: [10, 20, 30, 40])
        #expect(run.comparedPairs == [[0, 1], [2, 3], [0, 2], [1, 3], [0, 1], [2, 3]])

        for size in 2...100 {
            let ascending = await SortRun.record(.bitonic, on: Array(1...size))
            let descending = await SortRun.record(.bitonic, on: (1...size).reversed())
            #expect(ascending.comparedPairs == descending.comparedPairs, "size: \(size)")
        }
    }

    /// A fixed pattern of comparisons that sorts every input of zeros and ones sorts every input.
    @Test func bitonicSortSortsEveryInputOfZerosAndOnes() async {
        for size in 1...10 {
            for bits in 0..<(1 << size) {
                let input = (0..<size).map { bits >> $0 & 1 }
                let run = await SortRun.record(.bitonic, on: input)
                #expect(run.output == input.sorted(), "input: \(input)")
            }
        }
    }

    @Test func bitonicSortFinishesBarsFromTheLeftInItsLastMerge() async {
        let run = await SortRun.record(.bitonic, on: [50, 20, 60, 10, 40, 30])
        #expect(run.markedSorted == [0, 1, 2, 3, 4, 5])
    }

    /// x is the first number, y the second and the bars in a bucket the third. Each may hold twice as many as x.
    @Test func cubeSortFilesEachBarByXThenYAndSplitsWhatGrowsTooBig() async {
        let run = await SortRun.record(.cube, on: [50, 20, 60, 10, 40, 30])
        #expect(run.moves == [[1, 1], [2, 2], [3, 1], [4, 2], [5, 3]])

        let thirdBarOverfillsTheBucket = [[0, 1], [1, 2]]
        let fourthLooksUpY = [[1, 3]]
        let fifthLooksUpYAndOverfillsBucketAndY = [[2, 4]] + [[0, 1], [1, 2]]
        let sixthLooksUpXThenY = [[1, 5], [3, 5]]
        let lastSortOfEachBucket = [[1, 2], [2, 3], [1, 2]] + [[4, 5]]
        #expect(run.comparedPairs == thirdBarOverfillsTheBucket + fourthLooksUpY + fifthLooksUpYAndOverfillsBucketAndY
            + sixthLooksUpXThenY + lastSortOfEachBucket)
        #expect(run.markedSorted == [0, 1, 2, 3, 4, 5])
    }

    @Test func msdRadixSortGroupsByHundredsThenSortsInsideEachGroup() async {
        let run = await SortRun.record(.radixMSD, on: [321, 45, 110, 212, 389, 18])
        #expect(run.bucketsUsed == [3, 0, 1, 2, 3, 0] + [4, 1] + [2, 8])
        #expect(run.markedSorted == [0, 1, 2, 3, 4, 5])
    }

    @Test func lsdRadixSortWritesOnlyTheBarsThatChangeOncePerRound() async {
        let run = await SortRun.record(.radix, on: [321, 45, 110, 212, 389, 18])
        #expect(run.writtenBars == [0, 1, 2, 3, 4, 5] + [1, 2, 3, 4] + [0, 1, 2, 3, 4])
    }

    @Test func msdRadixSortWritesOnlyTheBarsThatChangeOncePerRound() async {
        let run = await SortRun.record(.radixMSD, on: [321, 45, 110, 212, 389, 18])
        #expect(run.writtenBars == [0, 1, 4, 5] + [0, 1])
    }

    @Test(arguments: SortingAlgorithmType.allCases)
    func marksOnlyBarsInTheirFinalPlace(_ algorithm: SortingAlgorithmType) async {
        for input in TestInputs.inputs(for: algorithm) {
            let run = await SortRun.record(algorithm, on: input)
            #expect(run.barsMarkedTooEarly.isEmpty, "input: \(input)")
        }
    }

    /// Any later step on a marked bar turns it from blue back to white.
    @Test(arguments: SortingAlgorithmType.allCases)
    func leavesMarkedBarsAlone(_ algorithm: SortingAlgorithmType) async {
        for input in TestInputs.inputs(for: algorithm) {
            let run = await SortRun.record(algorithm, on: input)
            #expect(run.markedBarsUsedAgain.isEmpty, "input: \(input)")
        }
    }

    @Test(arguments: [SortingAlgorithmType.merge, .tim])
    func finishesBarsFromTheLeftDuringItsLastMerge(_ algorithm: SortingAlgorithmType) async throws {
        let input = try #require(TestInputs.stopInputs(for: algorithm).last)
        let run = await SortRun.record(algorithm, on: input)
        #expect(run.markedSorted == Array(input.indices))

        let firstMark = try #require(run.steps.firstIndex { if case .markSorted = $0 { true } else { false } })
        let lastComparison = try #require(run.steps.lastIndex { if case .compare = $0 { true } else { false } })
        #expect(firstMark < lastComparison)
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
