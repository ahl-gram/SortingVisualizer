import Testing
@testable import SortingVisualizerApp

/// The About page's numbers now come from the code; these pin the text it showed before.
struct AboutViewTests {
    @Test func countsTheAlgorithms() {
        #expect(AboutView.algorithmCountFeature == "18 different sorting algorithms")
    }

    @Test func explainsHowTheCountersCountFromTheirRules() {
        #expect(AboutView.countersAnswer == "The counters show how many comparisons and array accesses the sort has made. Array accesses are estimated from the steps each algorithm shows: a comparison reads 2 values, a swap reads 2 and writes 2, a write is 1 access, and placing a value in a bucket reads 1. The counts reset when a sort starts and stay on screen after it finishes.")
    }

    @Test func explainsLSDAndMSDUsingTheNamesInTheMenu() {
        #expect(AboutView.radixAnswer == "They stand for least significant digit and most significant digit. Both sorts work through the numbers one digit at a time. Radix Sort (LSD) starts from the last digit, the ones, so the bars look jumbled until the final pass. Radix Sort (MSD) starts from the first digit, the hundreds, so rough order appears right away.")
    }

    @Test func explainsTheBarColorsOfTheThemeInUse() {
        #expect(Self.lines(.classic) == [
            "White: Still being sorted. Bars are also white while they swap places.",
            "Green: Being compared with another bar, or placed in a bucket.",
            "Purple: Getting a new value. Some sorts write values instead of swapping bars.",
            "Blue: In its final place. Some sorts can't tell until the end.",
            "Red: The finishing sweep, from the shortest bar to the tallest."
        ])
        #expect(Self.lines(.neon) == [
            "Pink: Still being sorted. Bars are also pink while they swap places.",
            "Green: Being compared with another bar, or placed in a bucket.",
            "Purple: Getting a new value. Some sorts write values instead of swapping bars.",
            "Blue: In its final place. Some sorts can't tell until the end.",
            "White: The finishing sweep, from the shortest bar to the tallest."
        ])
        #expect(Self.lines(.rainbow) == [
            "Its own color: Still being sorted. The color comes from the bar's height, so the rainbow comes together as the bars are sorted.",
            "White: Being compared, placed in a bucket or given a new value. The finishing sweep is white too.",
            "Glowing: In its final place. Some sorts can't tell until the end."
        ])
    }

    private static func lines(_ theme: Theme) -> [String] {
        theme.colorKey.map { "\($0.colorName): \($0.meaning)" }
    }

    @Test func describesTheSlidersFromTheirLimits() {
        #expect(AboutView.slidersAnswer == "The array size slider controls how many elements to sort (10-100). The animation speed slider adjusts how fast the visualization runs (1x-20x). At 1x speed, there's a 0.5 second delay between steps, while at 20x the delay is reduced to just 0.025 seconds, making the sorting appear much faster.")
    }
}
