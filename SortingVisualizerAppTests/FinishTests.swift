import Combine
import Foundation
import Testing
@testable import SortingVisualizerApp

/// How a sort ends in each theme (`specs/look-and-feel.md`, The completion moment). A few sorted bars at top
/// speed, so the finish comes at once. No test sleeps for a fixed time.
@MainActor
@Suite(.timeLimit(.minutes(1)))
struct FinishTests {
    private static let barCount = 6
    nonisolated private static let withFireworks: [Theme] = [.rainbow, .neon]

    @Test(arguments: withFireworks)
    func sparksFlyOffEveryBarThenAChordAndFireworksFollow(_ theme: Theme) async throws {
        let finish = Finish(theme)
        finish.start()
        let playing = await finish.wait { $0.isPlayingFireworks }
        try #require(playing, "the fireworks never started")

        let bursts = finish.viewModel.sparkBursts
        #expect(bursts.count == Self.barCount + 5)
        #expect(bursts.prefix(Self.barCount).map(\.barIndex) == Array(0..<Self.barCount))
        #expect(bursts.prefix(Self.barCount).allSatisfy { $0.lift == 0 && $0.barValue == finish.viewModel.bars[$0.barIndex].value })
        #expect(finish.audio.chords == 1)
        #expect(finish.viewModel.isSorting, "the slim strip stays until the show is over")

        #expect(await finish.wait { !$0.isSorting })
        #expect(finish.viewModel.sparkBursts.isEmpty)
        #expect(!finish.viewModel.isPlayingFireworks)
        #expect(finish.viewModel.bars.allSatisfy { $0.state == .sorted })
        #expect(finish.audio.chords == 1)
    }

    @Test func classicEndsWithTheSweepAlone() async {
        let finish = Finish(.classic)
        finish.start()

        #expect(await finish.wait { !$0.isSorting })
        #expect(finish.mostBursts == 0)
        #expect(finish.audio.chords == 0)
        #expect(finish.swept.count == Self.barCount)
    }

    @Test(arguments: withFireworks)
    func withReduceMotionTheChordPlaysWithoutSparks(_ theme: Theme) async {
        let finish = Finish(theme, reducesMotion: true)
        finish.start()

        #expect(await finish.wait { !$0.isSorting })
        #expect(finish.mostBursts == 0)
        #expect(finish.audio.chords == 1)
        #expect(finish.swept.count == Self.barCount)
    }

    /// The next Start replays the sort, as it does after a finish nobody cut short.
    @Test func aTapEndsTheFireworksEarlyAndTheSortCountsAsFinished() async throws {
        let finish = Finish(.rainbow, values: [50, 40, 30, 20, 10])
        let input = finish.viewModel.bars.map(\.id)
        finish.start()
        let playing = await finish.wait { $0.isPlayingFireworks }
        try #require(playing, "the fireworks never started")
        let end = try #require(finish.viewModel.sparkBursts.map(\.end).max())

        finish.viewModel.endFireworks()

        #expect(finish.viewModel.sparkBursts.isEmpty)
        #expect(await finish.wait { !$0.isSorting })
        #expect(Date.now < end)
        #expect(!finish.viewModel.isPaused)

        finish.viewModel.stepSorting(animationSpeed: AppConstants.Animation.maxAnimationSpeed)
        #expect(finish.viewModel.bars.map(\.id) == input)
        finish.viewModel.stopSorting()
    }

    /// There is nothing left to pause.
    @Test func pauseEndsTheFireworks() async throws {
        let finish = Finish(.neon)
        finish.start()
        let playing = await finish.wait { $0.isPlayingFireworks }
        try #require(playing, "the fireworks never started")
        let end = try #require(finish.viewModel.sparkBursts.map(\.end).max())

        finish.viewModel.pauseSorting()

        #expect(await finish.wait { !$0.isSorting })
        #expect(Date.now < end)
        #expect(!finish.viewModel.isPaused)
    }

    @Test func aTapDuringTheSweepChangesNothing() async throws {
        let finish = Finish(.rainbow)
        finish.start()
        let sweeping = await finish.wait { !$0.sparkBursts.isEmpty }
        try #require(sweeping, "the sweep never threw a spark")

        finish.viewModel.endFireworks()

        #expect(!finish.viewModel.sparkBursts.isEmpty)
        #expect(await finish.wait { $0.isPlayingFireworks })
        finish.viewModel.stopSorting()
    }

    @Test func pickingClassicEndsTheFireworks() async throws {
        let finish = Finish(.rainbow)
        finish.start()
        let playing = await finish.wait { $0.isPlayingFireworks }
        try #require(playing, "the fireworks never started")
        let end = try #require(finish.viewModel.sparkBursts.map(\.end).max())

        finish.viewModel.theme = .classic

        #expect(finish.viewModel.sparkBursts.isEmpty)
        #expect(await finish.wait { !$0.isSorting })
        #expect(Date.now < end)
    }

    @Test func stoppingDuringTheFireworksClearsThem() async throws {
        let finish = Finish(.rainbow)
        finish.start()
        let playing = await finish.wait { $0.isPlayingFireworks }
        try #require(playing, "the fireworks never started")
        let task = try #require(finish.viewModel.sortingTask)

        finish.viewModel.randomizeArray(size: 12)
        await task.value

        #expect(finish.viewModel.sparkBursts.isEmpty)
        #expect(!finish.viewModel.isPlayingFireworks)
        #expect(finish.viewModel.bars.count == 12)
        #expect(finish.viewModel.bars.allSatisfy { $0.state == .unsorted })
    }

    @Test func sparksHaveTheirBarsColor() {
        #expect(Theme.rainbow.sparkHue(forValue: 10) < 0.02)
        #expect((0.75...0.85).contains(Theme.rainbow.sparkHue(forValue: 500)))
        #expect((0.5...0.6).contains(Theme.neon.sparkHue(forValue: 10)))
        #expect(Theme.neon.sparkHue(forValue: 10) == Theme.neon.sparkHue(forValue: 500))
    }

    @Test func onlyClassicHasNoFireworks() {
        #expect(Theme.allCases.filter { !$0.hasFireworks } == [.classic])
        #expect(Self.withFireworks.allSatisfy { $0.fireworkHues.count == 5 })
    }
}

/// A sort that is about to finish, and what its finish did.
@MainActor
private final class Finish {
    let audio = SilentRecorder()
    let viewModel: SortingViewModel
    private(set) var mostBursts = 0
    /// The bars the sweep has lit
    private(set) var swept: Set<UUID> = []
    private var watching: Set<AnyCancellable> = []

    init(_ theme: Theme, values: [Int] = [10, 20, 30, 40, 50, 60], reducesMotion: Bool = false) {
        viewModel = SortingViewModel(audioManager: audio, reducesMotion: { reducesMotion })
        viewModel.theme = theme
        viewModel.selectedAlgorithm = .bubble
        viewModel.bars = values.map { SortingBar(value: $0) }
        viewModel.$sparkBursts
            .sink { [weak self] bursts in self?.noteBursts(bursts.count) }
            .store(in: &watching)
        viewModel.$bars
            .sink { [weak self] bars in self?.noteSwept(bars) }
            .store(in: &watching)
    }

    private func noteBursts(_ count: Int) {
        mostBursts = max(mostBursts, count)
    }

    private func noteSwept(_ bars: [SortingBar]) {
        swept.formUnion(bars.filter { $0.state == .completed }.map(\.id))
    }

    func start() {
        viewModel.startSorting(animationSpeed: AppConstants.Animation.maxAnimationSpeed)
    }

    func wait(until condition: (SortingViewModel) -> Bool) async -> Bool {
        let deadline = ContinuousClock.now + .seconds(10)
        while !condition(viewModel) {
            guard ContinuousClock.now < deadline else { return false }
            try? await Task.sleep(for: .milliseconds(5))
        }
        return true
    }
}

/// Counts the chords it is asked for, and plays nothing.
private final class SilentRecorder: AudioManager {
    private(set) var chords = 0

    override func playTone(forValue value: Int) {}
    override func playClosingChord() { chords += 1 }
}
