import CoreGraphics
import Foundation

/// One spark's flight. Where it is follows from its age, so nothing has to be updated for each frame.
struct Spark {
    /// How quickly the air slows it, per second
    private static let drag = 2.2
    /// Points it drops in its first second
    private static let drop = 47.0

    /// Points per second. Down is positive.
    let velocity: CGVector
    let life: TimeInterval
    let radius: CGFloat
    let hue: Double

    /// How far it has flown from where it was thrown.
    func offset(atAge age: TimeInterval) -> CGVector {
        let glide = (1 - exp(-Self.drag * age)) / Self.drag
        return CGVector(dx: velocity.dx * glide, dy: velocity.dy * glide + Self.drop * age * age)
    }

    /// 1 as it is thrown, 0 once it is gone.
    func strength(atAge age: TimeInterval) -> Double {
        max(0, 1 - age / life)
    }
}
