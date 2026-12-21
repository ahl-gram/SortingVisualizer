import Testing
@testable import SortingVisualizerApp

struct ToneQueueTests {
    private static let tone = 0.1

    @Test func tonesThatDoNotOverlapAllPlay() {
        var queue = ToneQueue()

        let played = (0..<10).map { queue.admit(duration: Self.tone, at: Double($0) * Self.tone) }

        #expect(played.allSatisfy { $0 })
    }

    @Test func aToneDuringAnotherWaitsForIt() {
        var queue = ToneQueue()

        let first = queue.admit(duration: Self.tone, at: 0)
        let second = queue.admit(duration: Self.tone, at: 0.01)

        #expect(first && second)
    }

    /// Quick Sort marks a pivot sorted, then picks the next pivot with no pause between.
    @Test func aBurstPlaysTwoTonesAndDropsTheRest() {
        var queue = ToneQueue()

        let played = (0..<5).map { _ in queue.admit(duration: Self.tone, at: 0) }

        #expect(played == [true, true, false, false, false])
    }

    @Test func tonesPlayAgainOnceTheQueueHasDrained() {
        var queue = ToneQueue()
        _ = (0..<5).map { _ in queue.admit(duration: Self.tone, at: 0) }

        let later = queue.admit(duration: Self.tone, at: 2 * Self.tone)

        #expect(later)
    }

    @Test func clearingTheQueueLetsTheNextTonePlay() {
        var queue = ToneQueue()
        _ = (0..<2).map { _ in queue.admit(duration: Self.tone, at: 0) }

        queue.clear()
        let played = (0..<2).map { _ in queue.admit(duration: Self.tone, at: 0) }

        #expect(played == [true, true])
    }
}
