import CoreGraphics
import Testing
@testable import SortingVisualizerApp

struct BarLayoutTests {
    private static let size = CGSize(width: 750, height: 332)

    @Test(arguments: [10, 25, 60, 61, 100])
    func theBarsFillTheWidth(count: Int) {
        let layout = BarLayout(size: Self.size, barCount: count, maxValue: 500)

        #expect(layout.frame(ofBarAt: 0, value: 500).minX == 0)
        #expect(abs(layout.frame(ofBarAt: count - 1, value: 500).maxX - Self.size.width) < 0.001)
    }

    @Test func manyBarsStandCloserTogether() {
        #expect(BarLayout(size: Self.size, barCount: 60, maxValue: 500).spacing == 2)
        #expect(BarLayout(size: Self.size, barCount: 61, maxValue: 500).spacing == 1)
    }

    @Test func aBarIsNeverThinnerThanAPoint() {
        #expect(BarLayout(size: CGSize(width: 50, height: 100), barCount: 100, maxValue: 500).barWidth == 1)
    }

    @Test func theTallestBarLeavesALittleRoomAndTheRestAreInProportion() {
        let layout = BarLayout(size: Self.size, barCount: 25, maxValue: 400)

        #expect(abs(layout.height(forValue: 400) - Self.size.height * 0.95) < 0.001)
        #expect(abs(layout.height(forValue: 100) - Self.size.height * 0.95 / 4) < 0.001)
    }

    @Test func everyBarStandsOnTheBottomEdge() {
        let layout = BarLayout(size: Self.size, barCount: 25, maxValue: 400)

        for value in [10, 200, 400] {
            let frame = layout.frame(ofBarAt: 3, value: value)
            #expect(abs(frame.maxY - Self.size.height) < 0.001)
            #expect(abs(frame.height - layout.height(forValue: value)) < 0.001)
        }
    }
}
