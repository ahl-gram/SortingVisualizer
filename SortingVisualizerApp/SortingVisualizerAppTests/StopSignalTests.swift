import Testing
@testable import SortingVisualizerApp

struct StopSignalTests {
    @Test(arguments: SortingAlgorithmType.allCases)
    func makesNoCallsAfterTheCallbackReturnsFalse(_ algorithm: SortingAlgorithmType) async {
        for input in TestInputs.stopInputs(for: algorithm) {
            let fullRun = await SortRun.record(algorithm, on: input)
            for stopCall in 1...fullRun.steps.count {
                let run = await SortRun.record(algorithm, on: input, stoppingAt: stopCall)
                let stopped = run.steps.count <= stopCall
                #expect(stopped, "\(run.steps.count) calls after stopping at call \(stopCall), input: \(input)")
                if !stopped { break }
            }
        }
    }
}
