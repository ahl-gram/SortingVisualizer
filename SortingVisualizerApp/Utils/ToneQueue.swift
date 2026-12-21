import Foundation

/// Decides which tones play, so a tone is never cut off: one that arrives while another
/// is playing waits for it, and at most one waits, so a burst can't fall behind the bars.
struct ToneQueue {
    private var busyUntil: TimeInterval = 0

    /// `now` and `duration` in seconds. Returns false for a tone to drop.
    mutating func admit(duration: TimeInterval, at now: TimeInterval) -> Bool {
        let start = max(now, busyUntil)
        // A wait longer than this tone means another tone is already waiting
        guard start - now <= duration else { return false }
        busyUntil = start + duration
        return true
    }

    mutating func clear() {
        busyUntil = 0
    }
}
