import Testing
@testable import SortingVisualizerApp

/// The About page's numbers now come from the code; these pin the text it showed before.
struct AboutViewTests {
    @Test func countsTheAlgorithms() {
        #expect(AboutView.algorithmCountFeature == "12 different sorting algorithms")
    }

    @Test func describesTheSlidersFromTheirLimits() {
        #expect(AboutView.slidersAnswer == "The array size slider controls how many elements to sort (10-100). The animation speed slider adjusts how fast the visualization runs (1x-20x). At 1x speed, there's a 0.5 second delay between steps, while at 20x the delay is reduced to just 0.025 seconds, making the sorting appear much faster.")
    }
}
