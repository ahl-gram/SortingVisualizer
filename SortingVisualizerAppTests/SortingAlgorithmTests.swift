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

    @Test(arguments: SortingAlgorithmType.allCases)
    func replayingTheStepsGivesTheReturnedArray(_ algorithm: SortingAlgorithmType) async throws {
        for input in TestInputs.inputs(for: algorithm) {
            let run = await SortRun.record(algorithm, on: input)
            try #require(run.outOfBoundsSteps.isEmpty, "input: \(input)")
            #expect(run.replayed == run.output, "input: \(input)")
        }
    }
}
