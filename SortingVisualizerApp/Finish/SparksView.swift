import SwiftUI

/// Draws the sparks in flight over the bars, one canvas for all of them.
struct SparksView: View {
    /// Sparks fly past the bars' edges, so the canvas is this much larger on every side
    private static let margin: CGFloat = 120
    private static let haloWidth: CGFloat = 5

    let bursts: [SparkBurst]
    let layout: BarLayout

    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { context, _ in
                context.translateBy(x: Self.margin, y: Self.margin)
                for burst in bursts where burst.start <= timeline.date && timeline.date < burst.end {
                    draw(burst, at: timeline.date, in: &context)
                }
            }
        }
        .frame(width: layout.size.width + 2 * Self.margin, height: layout.size.height + 2 * Self.margin)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func draw(_ burst: SparkBurst, at date: Date, in context: inout GraphicsContext) {
        let age = date.timeIntervalSince(burst.start)
        let origin = burst.origin(in: layout)
        for spark in burst.sparks where age < spark.life {
            let strength = spark.strength(atAge: age)
            let offset = spark.offset(atAge: age)
            let center = CGPoint(x: origin.x + offset.dx, y: origin.y + offset.dy)
            let radius = spark.radius * (0.5 + 0.5 * strength)
            let hue = spark.hue - spark.hue.rounded(.down)

            let halo = Color(hue: hue, saturation: 0.8, brightness: 1)
            context.fill(circle(at: center, radius: radius + Self.haloWidth), with: .radialGradient(
                Gradient(colors: [halo.opacity(0.7 * strength), halo.opacity(0)]),
                center: center,
                startRadius: radius / 2,
                endRadius: radius + Self.haloWidth
            ))
            context.fill(circle(at: center, radius: radius), with: .color(Color(hue: hue, saturation: 0.45, brightness: 1).opacity(strength)))
        }
    }

    private func circle(at center: CGPoint, radius: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: 2 * radius, height: 2 * radius))
    }
}
