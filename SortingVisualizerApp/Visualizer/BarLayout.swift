import CoreGraphics

/// Where each bar stands and how tall it is, for the space the bars have. The origin is the top left corner.
struct BarLayout {
    /// How much of the height the tallest bar takes
    private static let heightShare: CGFloat = 0.95
    private static let mostWidelySpacedBars = 60

    let size: CGSize
    let barCount: Int
    /// The tallest bar's value. It gets the full height a bar may have.
    let maxValue: Int

    var spacing: CGFloat { barCount > Self.mostWidelySpacedBars ? 1 : 2 }

    var barWidth: CGFloat {
        max(1, (size.width - spacing * CGFloat(barCount - 1)) / CGFloat(barCount))
    }

    func height(forValue value: Int) -> CGFloat {
        CGFloat(value) / CGFloat(maxValue) * size.height * Self.heightShare
    }

    func frame(ofBarAt index: Int, value: Int) -> CGRect {
        let height = height(forValue: value)
        return CGRect(x: CGFloat(index) * (barWidth + spacing), y: size.height - height, width: barWidth, height: height)
    }
}
