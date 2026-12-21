import Testing
@testable import SortingVisualizerApp

struct StepGateTests {
    @Test func aRunningSortTakesEveryStep() {
        var gate = StepGate()

        let taken = gate.take(2)

        #expect(taken == [true, true])
        #expect(!gate.lastStepWasGranted)
    }

    @Test func aPausedSortTakesNoStep() {
        var gate = StepGate()
        gate.pause()

        let taken = gate.take(2)

        #expect(taken == [false, false])
    }

    @Test func aGrantedStepLetsExactlyOneStepThrough() {
        var gate = StepGate()
        gate.pause()

        gate.grantStep()
        let first = gate.take(1)
        let wasGranted = gate.lastStepWasGranted
        let rest = gate.take(2)

        #expect(first == [true])
        #expect(wasGranted)
        #expect(rest == [false, false])
        #expect(gate.isPaused)
    }

    @Test func grantingAStepPausesARunningSort() {
        var gate = StepGate()

        gate.grantStep()
        let taken = gate.take(2)

        #expect(gate.isPaused)
        #expect(taken == [true, false])
    }

    @Test func stepsGrantedInARowAreAllTaken() {
        var gate = StepGate()
        gate.pause()

        gate.grantStep()
        gate.grantStep()
        let taken = gate.take(3)

        #expect(taken == [true, true, false])
    }

    @Test func resumingDropsUnusedStepsAndRunsFreely() {
        var gate = StepGate()
        gate.pause()
        gate.grantStep()
        gate.grantStep()
        _ = gate.take(1)

        gate.resume()
        let running = gate.take(2)
        let wasGranted = gate.lastStepWasGranted
        gate.pause()
        let pausedAgain = gate.take(1)

        #expect(running == [true, true])
        #expect(!wasGranted)
        #expect(pausedAgain == [false])
    }

    @Test func aPausedSortIsHoldingOnceItAsksForAStep() {
        var gate = StepGate()
        gate.pause()
        let holdingBeforeAsking = gate.isHolding

        _ = gate.take(1)

        #expect(!holdingBeforeAsking)
        #expect(gate.isHolding)
    }

    @Test func aGrantedStepHoldsAgainOnlyAfterTheNextStepIsRefused() {
        var gate = StepGate()
        gate.pause()
        _ = gate.take(1)

        gate.grantStep()
        let holdingWhileGranted = gate.isHolding
        _ = gate.take(1)
        let holdingWhileStepping = gate.isHolding
        _ = gate.take(1)

        #expect(!holdingWhileGranted)
        #expect(!holdingWhileStepping)
        #expect(gate.isHolding)
    }

    @Test func aRunningSortIsNeverHolding() {
        var gate = StepGate()
        gate.pause()
        _ = gate.take(1)

        gate.resume()
        let holdingAfterResume = gate.isHolding
        _ = gate.take(2)

        #expect(!holdingAfterResume)
        #expect(!gate.isHolding)
    }

    @Test func pausingAgainAfterResumeIsNotHoldingUntilTheSortAsks() {
        var gate = StepGate()
        gate.pause()
        _ = gate.take(1)
        gate.resume()

        gate.pause()
        let holdingBeforeAsking = gate.isHolding
        _ = gate.take(1)

        #expect(!holdingBeforeAsking)
        #expect(gate.isHolding)
    }
}

private extension StepGate {
    mutating func take(_ count: Int) -> [Bool] {
        (0..<count).map { _ in takeStep() }
    }
}
