/// How a tone swells and dies away, in seconds.
struct ToneShape {
    let length: Float
    let attack: Float
    let release: Float
    /// How long the tone takes to fall to about a third of its loudness, for one that rings like a struck bar. Nil holds steady.
    var decay: Float?

    /// Full loudness throughout, apart from a short fade at each end.
    static func steady(length: Float) -> ToneShape {
        let fade = min(AppConstants.Audio.maxFadeDuration, length / 4)
        return ToneShape(length: length, attack: fade, release: fade)
    }
}
