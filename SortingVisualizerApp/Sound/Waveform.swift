import Foundation

/// One tone's wave, between -1 and 1. Read on the audio thread, so nothing here may be slow or wait on memory.
enum Waveform {
    case sine
    /// One cycle, already worked out
    case table([Float])
    case marimba

    func sample(cycles: Double, seconds: Float) -> Float {
        switch self {
        case .sine:
            return Self.sine(cycles)
        case .table(let cycle):
            let position = Self.fraction(cycles) * Float(cycle.count)
            let index = Int(position) % cycle.count
            let next = (index + 1) % cycle.count
            return cycle[index] + (cycle[next] - cycle[index]) * (position - position.rounded(.down))
        case .marimba:
            return Marimba.sample(cycles: cycles, seconds: seconds)
        }
    }

    static func sine(_ cycles: Double) -> Float {
        sin(2 * .pi * fraction(cycles))
    }

    private static func fraction(_ cycles: Double) -> Float {
        Float(cycles - cycles.rounded(.down))
    }
}

/// An old game console's wave. It is built from its harmonics and stops short of the highest frequencies,
/// which would otherwise fold back as notes that were never played.
enum SquareWave {
    private static let highestFrequency: Float = 14_000
    private static let cycleLength = 1024
    /// A square wave built from harmonics overshoots its edges by this much
    private static let overshoot: Float = 1.18

    /// `cycles[n]` has the first n + 1 odd harmonics.
    private static let cycles: [[Float]] = {
        let most = harmonicCount(forFrequency: AppConstants.Audio.baseFrequency)
        return (1..<most).reduce(into: [harmonic(0)]) { cycles, index in
            cycles.append(zip(cycles[index - 1], harmonic(index)).map(+))
        }
    }()

    static func prepare() {
        _ = cycles.count
    }

    static func waveform(frequency: Float) -> Waveform {
        .table(cycles[min(harmonicCount(forFrequency: frequency), cycles.count) - 1])
    }

    private static func harmonicCount(forFrequency frequency: Float) -> Int {
        max(1, Int((highestFrequency / frequency + 1) / 2))
    }

    private static func harmonic(_ index: Int) -> [Float] {
        let number = Double(2 * index + 1)
        return (0..<cycleLength).map { position in
            let cycles = number * Double(position) / Double(cycleLength)
            return Waveform.sine(cycles) / Float(number) * 4 / .pi / overshoot
        }
    }
}

/// A wooden bar struck with a soft mallet: its note, and two higher ones that are gone almost at once.
enum Marimba {
    private struct Overtone {
        let ratio: Double
        let level: Float
        let decay: Float

        func sample(cycles: Double, seconds: Float) -> Float {
            level * exp(-seconds / decay) * Waveform.sine(cycles * ratio)
        }
    }

    private static let second = Overtone(ratio: 3.93, level: 0.35, decay: 0.025)
    private static let third = Overtone(ratio: 9.2, level: 0.12, decay: 0.01)
    /// The most the three can reach together
    private static let total: Float = 1.47

    static func sample(cycles: Double, seconds: Float) -> Float {
        let overtones = second.sample(cycles: cycles, seconds: seconds) + third.sample(cycles: cycles, seconds: seconds)
        return (Waveform.sine(cycles) + overtones) / total
    }
}
