import CoreGraphics
import Foundation
import Testing
@testable import SortingVisualizerApp

/// Where the sparks and fireworks are at any moment (`specs/look-and-feel.md`, The completion moment).
struct SparkTests {
    private static let start = Date(timeIntervalSinceReferenceDate: 0)
    private static let hues = [0.02, 0.55, 0.14, 0.75, 0.35]
    private static let area = CGSize(width: 740, height: 332)

    // MARK: - One spark

    private static let spark = Spark(velocity: CGVector(dx: 200, dy: -100), life: 1, radius: 3, hue: 0)

    @Test func aSparkStartsWhereItWasThrown() {
        #expect(Self.spark.offset(atAge: 0) == .zero)
        #expect(Self.spark.strength(atAge: 0) == 1)
    }

    @Test func aSparkSlowsDownAsItFlies() {
        let distances = [0, 0.25, 0.5, 0.75, 1].map { Self.spark.offset(atAge: $0).dx }
        let gains = zip(distances, distances.dropFirst()).map { $1 - $0 }

        #expect(gains.allSatisfy { $0 > 0 })
        #expect(zip(gains, gains.dropFirst()).allSatisfy { $0 > $1 })
        // speed * (1 - e^(-2.2 * age)) / 2.2, from the mock-up
        #expect(abs(distances[4] - 80.84) < 0.1)
    }

    @Test func aSparkThrownUpFallsBack() {
        #expect(Self.spark.offset(atAge: 0.2).dy < 0)
        #expect(Self.spark.offset(atAge: 0.9).dy > Self.spark.offset(atAge: 0.5).dy)
    }

    @Test func aSparkFadesUntilItsLifeIsOver() {
        #expect(abs(Self.spark.strength(atAge: 0.5) - 0.5) < 0.001)
        #expect(Self.spark.strength(atAge: 1) == 0)
        #expect(Self.spark.strength(atAge: 5) == 0)
    }

    // MARK: - Off a bar

    @Test func sevenSparksFlyUpFromTheTopOfTheBar() {
        let layout = BarLayout(size: Self.area, barCount: 25, maxValue: 500)
        let burst = SparkBurst.offBar(at: 7, value: 200, hue: 0.4, start: Self.start)
        let bar = layout.frame(ofBarAt: 7, value: 200)

        #expect(burst.sparks.count == 7)
        #expect(burst.origin(in: layout) == CGPoint(x: bar.midX, y: bar.minY))
        #expect(burst.sparks.allSatisfy { $0.velocity.dy <= -40 && $0.velocity.dy >= -140 && abs($0.velocity.dx) <= 47 })
        #expect(burst.sparks.allSatisfy { $0.hue == 0.4 })
        #expect(burst.end > Self.start)
        #expect(burst.end <= Self.start + 0.7)
    }

    // MARK: - Fireworks

    @Test func fiveBurstsGoOffOneAfterAnotherAndAreGoneInTime() {
        let bursts = Self.fireworks(over: Self.staircase(30))

        #expect(bursts.map { $0.start.timeIntervalSince(Self.start) } == [0, 0.22, 0.42, 0.62, 0.85])
        #expect(bursts.allSatisfy { $0.sparks.count == 64 })
        #expect(bursts.allSatisfy { $0.end <= Self.start + 2.25 })
    }

    @Test func aBurstSpreadsEvenlyInEveryDirection() {
        for burst in Self.fireworks(over: Self.staircase(30)) {
            let angles = burst.sparks.map { atan2($0.velocity.dy, $0.velocity.dx) }.sorted()
            let gaps = zip(angles, angles.dropFirst()).map { $1 - $0 }

            #expect(gaps.count == 63)
            #expect(gaps.allSatisfy { abs($0 - 2 * .pi / 64) < 0.001 })
        }
    }

    @Test func eachBurstKeepsCloseToItsOwnColor() {
        let bursts = Self.fireworks(over: Self.staircase(30))

        #expect(bursts.count == Self.hues.count)
        for (burst, hue) in zip(bursts, Self.hues) {
            #expect(burst.sparks.allSatisfy { abs($0.hue - hue) <= 0.05 })
        }
    }

    /// The mock-up's bursts, which were placed by hand: how far across the bars, and how far up the tallest.
    @Test func overAnEvenStaircaseTheBurstsAreWhereTheMockUpHadThem() {
        let layout = BarLayout(size: Self.area, barCount: 30, maxValue: 500)
        let tallest = layout.height(forValue: 500)
        let places = Self.fireworks(over: Self.staircase(30)).map { $0.origin(in: layout) }
        let expected = [(0.17, 0.72), (0.37, 0.87), (0.08, 0.53), (0.28, 0.60), (0.50, 0.90)]

        #expect(places.count == expected.count)
        for (place, (across, up)) in zip(places, expected) {
            #expect(abs(place.x / Self.area.width - across) < 0.03)
            #expect(abs((Self.area.height - place.y) / tallest - up) < 0.03)
        }
    }

    @Test(arguments: [10, 25, 60, 61, 100])
    func everyBurstIsOnScreenAndAboveTheBarBeneathIt(count: Int) {
        let shapes = [
            Self.staircase(count),
            (0..<count).map { 490 + $0 * 10 / count },
            Array(repeating: 500, count: count),
            Array(repeating: 10, count: count - 1) + [500]
        ]
        for values in shapes {
            let layout = BarLayout(size: Self.area, barCount: count, maxValue: values.max() ?? 0)
            let bursts = Self.fireworks(over: values)

            #expect(bursts.count == 5)
            for burst in bursts {
                let place = burst.origin(in: layout)
                let beneath = layout.frame(ofBarAt: burst.barIndex, value: values[burst.barIndex])
                #expect(place.y > 0)
                #expect(place.y < beneath.minY)
                #expect((0...Self.area.width).contains(place.x))
            }
        }
    }

    @Test func thereAreNoFireworksOverNothing() {
        #expect(Self.fireworks(over: []).isEmpty)
    }

    private static func fireworks(over values: [Int]) -> [SparkBurst] {
        SparkBurst.fireworks(over: values, hues: hues, start: start)
    }

    private static func staircase(_ count: Int) -> [Int] {
        (0..<count).map { 10 + $0 * 490 / (count - 1) }
    }
}
