/// One line of About's color key. States that look the same share a line.
struct BarColorMeaning: Identifiable {
    let states: [BarState]
    let colorName: String
    let meaning: String

    var id: String { colorName }
}

extension Theme {
    private static let compared = "Being compared with another bar, or placed in a bucket."
    private static let written = "Getting a new value. Some sorts write values instead of swapping bars."
    private static let final = "In its final place. Some sorts can't tell until the end."
    private static let sweep = "The finishing sweep, from the shortest bar to the tallest."

    /// What each bar color means, for About.
    var colorKey: [BarColorMeaning] {
        switch self {
        case .classic:
            [
                BarColorMeaning(states: [.unsorted], colorName: "White", meaning: "Still being sorted. Bars are also white while they swap places."),
                BarColorMeaning(states: [.comparing], colorName: "Green", meaning: Self.compared),
                BarColorMeaning(states: [.merging], colorName: "Purple", meaning: Self.written),
                BarColorMeaning(states: [.sorted], colorName: "Blue", meaning: Self.final),
                BarColorMeaning(states: [.completed], colorName: "Red", meaning: Self.sweep)
            ]
        case .neon:
            [
                BarColorMeaning(states: [.unsorted], colorName: "Pink", meaning: "Still being sorted. Bars are also pink while they swap places."),
                BarColorMeaning(states: [.comparing], colorName: "Green", meaning: Self.compared),
                BarColorMeaning(states: [.merging], colorName: "Purple", meaning: Self.written),
                BarColorMeaning(states: [.sorted], colorName: "Blue", meaning: Self.final),
                BarColorMeaning(states: [.completed], colorName: "White", meaning: Self.sweep)
            ]
        case .rainbow:
            [
                BarColorMeaning(
                    states: [.unsorted],
                    colorName: "Its own color",
                    meaning: "Still being sorted. The color comes from the bar's height, so the rainbow comes together as the bars are sorted."
                ),
                BarColorMeaning(
                    states: [.comparing, .merging, .completed],
                    colorName: "White",
                    meaning: "Being compared, placed in a bucket or given a new value. The finishing sweep is white too."
                ),
                BarColorMeaning(states: [.sorted], colorName: "Glowing", meaning: Self.final)
            ]
        }
    }
}
