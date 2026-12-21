/// Decides whether a sort may take its next step: always while running, and while paused only for a step granted by Step.
struct StepGate {
    private(set) var isPaused = false
    /// The last step taken was one Step granted, so the sort is being stepped rather than run.
    private(set) var lastStepWasGranted = false
    private var grantedSteps = 0
    private var lastStepWasRefused = false

    /// Step is driving the sort: it took a granted step, or has one waiting.
    var isBeingStepped: Bool { lastStepWasGranted || (isPaused && grantedSteps > 0) }

    /// The sort has asked for its next step and been refused, with no step granted: nothing moves until Step or Start.
    var isHolding: Bool { isPaused && grantedSteps == 0 && lastStepWasRefused }

    mutating func pause() {
        isPaused = true
    }

    mutating func resume() {
        isPaused = false
        grantedSteps = 0
        lastStepWasRefused = false
    }

    /// Holds the sort, then lets one more step through.
    mutating func grantStep() {
        isPaused = true
        grantedSteps += 1
    }

    /// Whether the next step may run now. Uses up a granted step when paused.
    /// A bookkeeping step goes through with the step Step granted around it, without using one up.
    mutating func takeStep(isBookkeeping: Bool = false) -> Bool {
        guard isPaused else {
            lastStepWasGranted = false
            lastStepWasRefused = false
            return true
        }
        if isBookkeeping && (grantedSteps > 0 || lastStepWasGranted) {
            lastStepWasRefused = false
            return true
        }
        guard grantedSteps > 0 else {
            lastStepWasRefused = true
            return false
        }
        grantedSteps -= 1
        lastStepWasGranted = true
        lastStepWasRefused = false
        return true
    }
}
