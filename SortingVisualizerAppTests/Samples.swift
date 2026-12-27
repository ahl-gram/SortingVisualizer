import Foundation
@testable import SortingVisualizerApp

/// What the sound tests measure in a stretch of samples.
extension [Float] {
    var peak: Float {
        map(abs).max() ?? 0
    }

    /// A click is a jump between neighboring samples.
    var largestJump: Float {
        zip(self, dropFirst()).map { abs($1 - $0) }.max() ?? 0
    }

    /// Amplitude of one frequency. Exact when the samples hold a whole number of its cycles.
    func level(of frequency: Float, sampleRate: Double) -> Float {
        let step = 2 * Double.pi * Double(frequency) / sampleRate
        let (re, im) = enumerated().reduce((0.0, 0.0)) { sum, sample in
            let angle = step * Double(sample.offset)
            return (sum.0 + Double(sample.element) * cos(angle), sum.1 + Double(sample.element) * sin(angle))
        }
        return Float(2 * (re * re + im * im).squareRoot() / Double(count))
    }
}

extension ToneMixer {
    /// At 48 kHz.
    mutating func render(seconds: Float) -> [Float] {
        (0..<Int((seconds * 48_000).rounded())).map { _ in nextSample() }
    }
}
