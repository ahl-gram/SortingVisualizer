@testable import SortingVisualizerApp

enum TestInputs {
    private static let valueRange = AppConstants.BarGeneration.minHeight...AppConstants.BarGeneration.maxHeight
    private static let sweepSizes = 0...100
    private static let shapeSizes = [2, 15, 16, 17, 32, 33, 100]
    private static let bogoSizes = 0...4
    private static let stopSizes = [17, 33]

    static func inputs(for algorithm: SortingAlgorithmType) -> [[Int]] {
        algorithm == .bogo ? bogoInputs : standardInputs
    }

    /// Fewer inputs than `inputs(for:)`: a stop test reruns the sort once per step.
    /// 17 and 33 cover Cube Sort's and Time Sort's chunk-merging paths.
    static func stopInputs(for algorithm: SortingAlgorithmType) -> [[Int]] {
        algorithm == .bogo ? [random(count: bogoSizes.upperBound)] : stopSizes.map(random)
    }

    private static let standardInputs: [[Int]] =
        sweepSizes.map(random) + shapeSizes.flatMap { [ascending($0), descending($0), allEqual($0)] }

    private static let bogoInputs: [[Int]] =
        bogoSizes.map(random) + [descending(bogoSizes.upperBound), allEqual(bogoSizes.upperBound)]

    private static func random(count: Int) -> [Int] {
        var generator = SplitMix64(seed: UInt64(count))
        return (0..<count).map { _ in Int.random(in: valueRange, using: &generator) }
    }

    private static func ascending(_ count: Int) -> [Int] {
        (0..<count).map { valueRange.lowerBound + $0 * 3 }
    }

    private static func descending(_ count: Int) -> [Int] {
        ascending(count).reversed()
    }

    private static func allEqual(_ count: Int) -> [Int] {
        Array(repeating: valueRange.upperBound, count: count)
    }
}

/// Seeded generator so a failing input is the same on every run.
private struct SplitMix64: RandomNumberGenerator {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed
    }

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}
