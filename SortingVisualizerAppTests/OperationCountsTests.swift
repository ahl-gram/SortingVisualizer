import Testing
@testable import SortingVisualizerApp

struct OperationCountsTests {
    @Test func aComparisonIsOneComparisonAndTwoReads() {
        let counts = OperationCounts().adding(.compare(0, 1))

        #expect(counts.comparisons == 1)
        #expect(counts.arrayAccesses == 2)
    }

    @Test func aSwapReadsTwoValuesAndWritesTwo() {
        let counts = OperationCounts().adding(.swap(0, 1))

        #expect(counts.comparisons == 0)
        #expect(counts.arrayAccesses == 4)
    }

    @Test func aWriteIsOneAccess() {
        let counts = OperationCounts().adding(.merge(3, 42))

        #expect(counts.arrayAccesses == 1)
    }

    @Test func placingABarInABucketReadsIt() {
        let counts = OperationCounts().adding(.bucket(3, 1))

        #expect(counts.arrayAccesses == 1)
    }

    @Test(arguments: [SortingStep<Int>.move(5, 2), .move(2, 2)])
    func filingABarInTheCubeReadsIt(step: SortingStep<Int>) {
        #expect(OperationCounts().adding(step).arrayAccesses == 1)
        #expect(OperationCounts().adding(step).comparisons == 0)
    }

    @Test(arguments: [SortingStep<Int>.compare(2, 2), .swap(2, 2), .markSorted(2), .completed])
    func stepsThatTouchNoValuesCountNothing(step: SortingStep<Int>) {
        #expect(OperationCounts().adding(step) == OperationCounts())
    }

    @Test func countsAddUp() {
        let counts = [SortingStep<Int>.compare(0, 1), .swap(0, 1), .merge(1, 5), .compare(1, 2)]
            .reduce(OperationCounts()) { $0.adding($1) }

        #expect(counts.comparisons == 2)
        #expect(counts.arrayAccesses == 9)
    }

    @Test func addingLeavesTheOriginalAlone() {
        let original = OperationCounts()

        _ = original.adding(.compare(0, 1))

        #expect(original == OperationCounts())
    }
}
