import CoreGraphics
import Foundation

/// Sparks thrown together from a point on or above a bar.
struct SparkBurst {
    let start: Date
    let barIndex: Int
    let barValue: Int
    /// How far up the free space above the bar: 0 is the bar's top, 1 the top of the screen.
    let lift: CGFloat
    let sparks: [Spark]

    var end: Date {
        start + (sparks.map(\.life).max() ?? 0)
    }

    func origin(in layout: BarLayout) -> CGPoint {
        let bar = layout.frame(ofBarAt: barIndex, value: barValue)
        return CGPoint(x: bar.midX, y: bar.minY * (1 - lift))
    }
}

// MARK: - Off the bars

extension SparkBurst {
    private static let sparksPerBar = 7

    /// The sparks that fly off a bar as the sweep reaches it.
    static func offBar(at index: Int, value: Int, hue: Double, start: Date) -> SparkBurst {
        let sparks = (0..<sparksPerBar).map { _ in
            Spark(
                velocity: CGVector(dx: .random(in: -47...47), dy: .random(in: -140 ... -40)),
                life: .random(in: 0.35...0.7),
                radius: .random(in: 1.3...2.4),
                hue: hue
            )
        }
        return SparkBurst(start: start, barIndex: index, barValue: value, lift: 0, sparks: sparks)
    }
}

// MARK: - Fireworks

extension SparkBurst {
    /// When a burst goes off, how far across the bars, and how far up the free space there. A finished sort
    /// leaves the most space over its short bars, so most of them are on the left.
    private static let places: [(delay: TimeInterval, across: Double, lift: CGFloat)] = [
        (0, 0.17, 0.62), (0.22, 0.37, 0.73), (0.42, 0.08, 0.46), (0.62, 0.28, 0.41), (0.85, 0.5, 0.72)
    ]
    private static let sparksPerFirework = 64
    private static let hueSpread = 0.05

    /// The fireworks over a finished sort's bars, one for each hue.
    static func fireworks(over values: [Int], hues: [Double], start: Date) -> [SparkBurst] {
        guard !values.isEmpty else { return [] }
        return zip(places, hues).map { place, hue in
            let index = Int((place.across * Double(values.count - 1)).rounded())
            return SparkBurst(
                start: start + place.delay,
                barIndex: index,
                barValue: values[index],
                lift: place.lift,
                sparks: firework(hue: hue)
            )
        }
    }

    private static func firework(hue: Double) -> [Spark] {
        (0..<sparksPerFirework).map { index in
            let angle = 2 * Double.pi * Double(index) / Double(sparksPerFirework)
            let speed = Double.random(in: 100...253)
            return Spark(
                velocity: CGVector(dx: cos(angle) * speed, dy: sin(angle) * speed),
                life: .random(in: 0.8...1.4),
                radius: .random(in: 1.6...3.3),
                hue: hue + .random(in: -hueSpread...hueSpread)
            )
        }
    }
}
