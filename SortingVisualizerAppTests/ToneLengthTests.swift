import Testing
@testable import SortingVisualizerApp

/// A tone still playing when the next one starts is cut off mid-wave, which clicks.
struct ToneLengthTests {
    static let speeds = Array(1...20).map(Double.init)

    private static func seconds(_ nanoseconds: UInt64) -> Float {
        Float(nanoseconds) / 1_000_000_000
    }

    @Test(arguments: speeds)
    func animatorTonesEndWithinHalfAStep(speed: Double) {
        let halfStep = Self.seconds(SortingAnimator.stepDelay(forSpeed: speed) / 2)

        #expect(SortingAnimator.toneDuration(forSpeed: speed) <= halfStep)
    }

    @Test(arguments: speeds)
    func sweepTonesEndWithinAStep(speed: Double) {
        let step = SortingAnimator.stepDelay(forSpeed: speed)

        #expect(AudioManager.toneDuration(fitting: step) <= Self.seconds(step))
    }

    @Test(arguments: [1.0, 2.0])
    func slowSpeedsKeepTheFullTone(speed: Double) {
        #expect(SortingAnimator.toneDuration(forSpeed: speed) == AppConstants.Audio.toneDuration)
    }
}
