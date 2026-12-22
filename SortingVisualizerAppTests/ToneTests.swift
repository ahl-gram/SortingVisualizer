import Testing
@testable import SortingVisualizerApp

/// Which steps make a sound, and at what pitch (`specs/sound.md`).
@MainActor
struct ToneTests {
    /// Bogo Sort is left out: its shuffles are random, so two runs do different work.
    @Test(arguments: SortingAlgorithmType.allCases.filter { $0 != .bogo })
    func onlyComparedDistributedAndWrittenBarsSoundAtTheirOwnValue(_ algorithm: SortingAlgorithmType) async {
        for input in TestInputs.animatorInputs(for: algorithm) {
            let recorder = ToneRecorder()
            _ = await AnimatorRun.record(algorithm, on: input, soundOn: true, audioManager: recorder)
            let steps = await SortRun.record(algorithm, on: input).steps
            #expect(recorder.values == Self.expectedTones(for: steps, on: input), "input: \(input)")
        }
    }

    @Test func theShortestBarPlaysTheLowestToneAndTheTallestTheHighest() {
        #expect(AudioManager.frequency(forValue: AppConstants.BarGeneration.minHeight) == 233)
        #expect(AudioManager.frequency(forValue: AppConstants.BarGeneration.maxHeight) == 1325)
    }

    @Test func aTallerBarPlaysAHigherTone() {
        let heights = AppConstants.BarGeneration.minHeight...AppConstants.BarGeneration.maxHeight
        let pitches = heights.map(AudioManager.frequency)

        #expect(zip(pitches, pitches.dropFirst()).allSatisfy { $0 < $1 })
    }

    private static func expectedTones(for steps: [SortingStep<Int>], on input: [Int]) -> [Int] {
        var bars = input
        var tones: [Int] = []
        for step in steps {
            switch step {
            case .compare(let i, let j):
                tones += i == j ? [bars[i]] : [bars[i], bars[j]]
            case .bucket(let i, _):
                tones.append(bars[i])
            case .move(let i, let j):
                tones.append(bars[i])
                bars.insert(bars.remove(at: i), at: j)
            case .merge(let i, let value):
                bars[i] = value
                tones.append(value)
            case .swap(let i, let j):
                bars.swapAt(i, j)
            case .markSorted, .completed:
                break
            }
        }
        return tones
    }
}

private final class ToneRecorder: AudioManager {
    private(set) var values: [Int] = []

    override func playTone(forValue value: Int) {
        values.append(value)
    }
}
