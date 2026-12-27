import SwiftUI
import Testing
@testable import SortingVisualizerApp

/// The color a bar really has on screen while its flashes come and go, read from a bar drawn in a window.
@MainActor
@Suite(.serialized, .timeLimit(.minutes(1)))
struct BarFlashTests {
    /// Sorts often come back to a bar before its last flash has faded.
    @Test(arguments: [10, 170, 250, 500])
    func aRainbowBarLitAgainWhileItsFlashFadesIsWhite(value: Int) async throws {
        let bar = try DrawnBar(value: value, theme: .rainbow)
        let atRest = await bar.wait { $0.saturation > 0.5 }
        try #require(atRest, "the bar never showed its own color, but \(bar.color())")

        bar.state = .comparing
        let lit = await bar.wait { $0.saturation < 0.02 }
        try #require(lit, "the bar never turned white")
        bar.state = .unsorted
        let fading = await bar.wait { $0.saturation > 0.2 }
        try #require(fading, "the flash never began to fade")
        bar.state = .comparing

        let colors = await bar.colors(for: .seconds(AppConstants.Animation.standardDuration))
        #expect(colors.dropFirst().allSatisfy { $0.saturation < 0.02 }, "\(colors.map(\.saturation))")
    }

    /// The sweep reaches the first bars while they are still turning blue.
    @Test func neonsSweepIsWhiteEvenOverABarStillChangingColor() async throws {
        let bar = try DrawnBar(value: 250, theme: .neon)
        let pink = await bar.wait { $0.saturation > 0.5 }
        try #require(pink, "the bar never turned pink")
        let hue = bar.color().hue

        bar.state = .sorted
        let turning = await bar.wait { abs($0.hue - hue) > 0.02 }
        try #require(turning, "the bar never began to turn blue")
        bar.state = .completed

        let colors = await bar.colors(for: .seconds(AppConstants.Animation.standardDuration))
        #expect(colors.dropFirst().allSatisfy { $0.saturation < 0.02 }, "\(colors.map(\.saturation))")
    }
}

/// One bar in a window of its own.
@MainActor
private final class DrawnBar {
    /// Large enough that the screen's safe area leaves the middle alone
    private static let size = CGSize(width: 400, height: 300)
    private static let fewestFrames = 2

    private final class Model: ObservableObject {
        @Published var state = BarState.unsorted
    }

    private struct Content: View {
        @ObservedObject var model: Model
        let value: Int
        let theme: Theme

        var body: some View {
            SortingBarView(value: value, height: 300, state: model.state, width: 400, theme: theme)
                .ignoresSafeArea()
        }
    }

    private let model = Model()
    private let window: UIWindow

    var state: BarState {
        get { model.state }
        set { model.state = newValue }
    }

    init(value: Int, theme: Theme) throws {
        let scene = try #require(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        window = UIWindow(windowScene: scene)
        window.frame = CGRect(origin: .zero, size: Self.size)
        window.rootViewController = UIHostingController(rootView: Content(model: model, value: value, theme: theme))
        window.isHidden = false
    }

    func wait(until condition: (HSB) -> Bool) async -> Bool {
        let deadline = ContinuousClock.now + .seconds(5)
        while !condition(color()) {
            guard ContinuousClock.now < deadline else { return false }
            await nextFrame()
        }
        return true
    }

    /// Each frame's color for that long, and at least two frames: on a busy Mac one can take longer than that.
    func colors(for duration: Duration) async -> [HSB] {
        let end = ContinuousClock.now + duration
        var colors: [HSB] = []
        while ContinuousClock.now < end || colors.count < Self.fewestFrames {
            await nextFrame()
            colors.append(color())
        }
        return colors
    }

    private func nextFrame() async {
        try? await Task.sleep(for: .milliseconds(8))
    }

    /// The middle of the bar, with every change so far drawn, so a busy Mac can't show the color before the change.
    func color() -> HSB {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let image = UIGraphicsImageRenderer(size: Self.size, format: format).image { _ in
            window.drawHierarchy(in: CGRect(origin: .zero, size: Self.size), afterScreenUpdates: true)
        }
        var pixel: [UInt8] = [0, 0, 0, 0]
        let context = CGContext(
            data: &pixel, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        )
        if let cgImage = image.cgImage {
            context?.draw(cgImage, in: CGRect(origin: CGPoint(x: -Self.size.width / 2, y: -Self.size.height / 2), size: Self.size))
        }
        return HSB(Color(red: Double(pixel[0]) / 255, green: Double(pixel[1]) / 255, blue: Double(pixel[2]) / 255))
    }
}
