import SwiftUI
import Testing
@testable import SortingVisualizerApp

/// Bars slide to their new places even when their color changes in the same step, read from bars drawn in a window.
@MainActor
@Suite(.serialized, .timeLimit(.minutes(1)))
struct BarMotionTests {
    /// Cube Sort lights a bar as it files it away. Starting again after a finished sort sends every bar back,
    /// and takes its finished color away.
    @Test(arguments: Theme.allCases, [[BarState.unsorted, .comparing], [.sorted, .unsorted]])
    func aBarThatChangesColorStillSlides(_ theme: Theme, states: [BarState]) async throws {
        let moving = Self.bar(500, states[0])
        let others = [Self.bar(50), Self.bar(50), Self.bar(50)]
        var moved = moving
        moved.state = states[1]
        let drawn = try DrawnBars(theme: theme, bars: [moving] + others)

        let seen = await drawn.isSeenOnTheWay(from: [moving] + others, to: others + [moved]) { drawn.place() }

        #expect(seen, "the bar jumped to its new place")
    }

    /// Starting again after a sort that writes values gives every bar its old height back.
    @Test(arguments: Theme.allCases)
    func aBarThatChangesColorStillGrows(_ theme: Theme) async throws {
        let others = [Self.bar(500), Self.bar(50), Self.bar(50)]
        let tall = Self.bar(500, .sorted)
        var short = tall
        short.value = 250
        short.state = .unsorted
        let drawn = try DrawnBars(theme: theme, bars: others + [tall])

        let seen = await drawn.isSeenOnTheWay(from: others + [tall], to: others + [short]) { drawn.lastBarHeight() }

        #expect(seen, "the bar jumped to its new height")
    }

    private static func bar(_ value: Int, _ state: BarState = .unsorted) -> SortingBar {
        var bar = SortingBar(value: value)
        bar.state = state
        return bar
    }
}

/// Four bars in a window of their own.
@MainActor
private final class DrawnBars {
    private static let size = CGSize(width: 400, height: 300)
    /// Below the counters, and above the short bars
    private static let row = 120

    private final class Model: ObservableObject {
        @Published var bars: [SortingBar] = []
    }

    private struct Content: View {
        @ObservedObject var model: Model
        let theme: Theme

        var body: some View {
            BarsView(
                bars: model.bars,
                tallestValue: AppConstants.BarGeneration.maxHeight,
                counts: OperationCounts(),
                theme: theme,
                safeAreaInsets: EdgeInsets()
            )
                .ignoresSafeArea()
        }
    }

    private let model = Model()
    private let window: UIWindow

    init(theme: Theme, bars: [SortingBar]) throws {
        model.bars = bars
        let scene = try #require(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        window = UIWindow(windowScene: scene)
        window.frame = CGRect(origin: .zero, size: Self.size)
        window.rootViewController = UIHostingController(rootView: Content(model: model, theme: theme))
        window.isHidden = false
    }

    /// Makes the change again and again until the bar is seen between its start and its end. One time is not
    /// enough on a busy Mac, where a whole move can pass between two looks. A bar that jumps is never seen there.
    func isSeenOnTheWay(from start: [SortingBar], to end: [SortingBar], measure: () -> CGFloat?) async -> Bool {
        let margin: CGFloat = 15
        let deadline = ContinuousClock.now + .seconds(4)
        while ContinuousClock.now < deadline {
            model.bars = start
            guard let first = await settled(measure) else { return false }
            withAnimation(.spring(response: AppConstants.Animation.standardDuration, dampingFraction: 1)) {
                model.bars = end
            }
            let samples = await samplesUntilSettled(measure)
            guard let last = samples.last, abs(last - first) > 4 * margin else { continue }
            if samples.contains(where: { min(abs($0 - first), abs($0 - last)) > margin }) { return true }
        }
        return false
    }

    /// The measure once it has stopped changing.
    private func settled(_ measure: () -> CGFloat?) async -> CGFloat? {
        await samplesUntilSettled(measure).last
    }

    private func samplesUntilSettled(_ measure: () -> CGFloat?) async -> [CGFloat] {
        let deadline = ContinuousClock.now + .seconds(2)
        let stillness = Duration.milliseconds(150)
        var samples: [CGFloat] = []
        var lastChange = ContinuousClock.now
        while ContinuousClock.now < deadline, samples.isEmpty || ContinuousClock.now - lastChange < stillness {
            try? await Task.sleep(for: .milliseconds(8))
            guard let sample = measure() else { continue }
            if sample != samples.last { lastChange = ContinuousClock.now }
            samples.append(sample)
        }
        return samples
    }

    /// The middle of the only tall bar, as it is on screen now.
    func place() -> CGFloat? {
        let lit = litPixels(in: CGRect(x: 0, y: CGFloat(Self.row), width: Self.size.width, height: 1))
        guard let first = lit.first, let last = lit.last else { return nil }
        return CGFloat(first + last) / 2
    }

    /// The last bar's height, down its middle. The counters are in the way over the first.
    func lastBarHeight() -> CGFloat? {
        litPixels(in: CGRect(x: 350, y: 0, width: 1, height: Self.size.height)).first.map { Self.size.height - CGFloat($0) }
    }

    /// Where along a line one pixel thin something bright is drawn.
    private func litPixels(in line: CGRect) -> [Int] {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let image = UIGraphicsImageRenderer(size: Self.size, format: format).image { _ in
            window.drawHierarchy(in: CGRect(origin: .zero, size: Self.size), afterScreenUpdates: false)
        }
        guard let cropped = image.cgImage?.cropping(to: line) else { return [] }
        let (width, height) = (Int(line.width), Int(line.height))
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        let context = CGContext(
            data: &pixels, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        )
        context?.draw(cropped, in: CGRect(origin: .zero, size: line.size))
        return (0..<width * height).filter { index in pixels[(index * 4)..<(index * 4 + 3)].contains { $0 > 128 } }
    }
}
