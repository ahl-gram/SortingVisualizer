# Sorting Visualizer

A SwiftUI-based iOS application that provides an interactive and educational visualization of various sorting algorithms with real-time animation and audio feedback.

## Features

- **Multiple Sorting Algorithms**: Visualize 18 different sorting algorithms:
  - Bubble Sort (O(n²))
  - Quick Sort (O(n log n))
  - Merge Sort (O(n log n))
  - Insertion Sort (O(n²))
  - Heap Sort (O(n log n))
  - Radix Sort (LSD) (O(nk))
  - Tim Sort (simplified Timsort hybrid, O(n log n))
  - Bucket Sort (O(n+k))
  - Selection Sort (O(n²))
  - Shell Sort (O(n²) worst case with halving gaps)
  - Cube Sort (O(n log n) as published)
  - Bogo Sort (O(n!))
  - Cocktail Shaker Sort (O(n²))
  - Gnome Sort (O(n²))
  - Comb Sort (O(n²) worst case)
  - Odd-Even Sort (O(n²))
  - Bitonic Sort (O(n log² n))
  - Radix Sort (MSD) (O(nk))


- **Interactive Controls**:
  - Adjust array size (10-100 elements) with a slider
  - Control animation speed (1x-20x) for faster or slower visualization, even while a sort runs
  - Turn sound off, or choose short, medium or long tones
  - Choose between uniform and non-uniform data distribution
  - Start, pause, step, resume, and randomize arrays at any time
  - While a sort runs, the controls shrink to a slim strip and the bars get most of the screen

- **Real-time Visualization**:
  - Live counters show the comparisons and array accesses a sort has made
  - Color-coded bars show the sorting process in action
  - Three themes, each with its own look and sound: Rainbow, Neon and Classic
  - Your settings are remembered when you close the app
  - See comparisons, swaps, and sorted elements with distinct visual feedback
  - Watch how each algorithm approaches the sorting problem differently

- **Audio Feedback**:
  - Hear tones that correspond to the values being compared and sorted
  - Audio pitch changes based on bar height for intuitive feedback
  - A finishing sweep through the bars, with a closing chord and fireworks in Rainbow and Neon

- **Modern UI/UX**:
  - Clean, responsive interface optimized for landscape orientation
  - Dynamic Island support on newer iPhones
  - Proper handling of safe areas across all iOS devices
  - Informative algorithm descriptions for each sorting method
  - Completion animation that highlights the sorted array

- **Educational Value**:
  - Compare algorithm efficiency in real-time
  - Understand how each algorithm approaches the sorting problem
  - Visualize algorithm complexity with different array sizes

## Requirements

- iOS 26.0+ (uses the Liquid Glass APIs)
- Xcode 26.0+
- Swift 5.0+

## Installation

1. Clone the repository
2. Open `SortingVisualizerApp.xcodeproj` in Xcode
3. Build and run the app on your device or simulator (landscape orientation)

## Usage

1. Launch the app in landscape orientation
2. Choose a sorting algorithm from the dropdown menu
3. Use the "Array Size" slider to adjust the number of elements
4. Use the "Animation Speed" slider to control the visualization speed
5. Choose the sound and distribution type you want
6. Press "Randomize" to generate a new random array
7. Press "Start" to begin the visualization
8. While a sort runs, a slim strip under the bars has "Pause" and the speed. Pausing holds the sort where it is and brings the other controls back, and "Resume" carries on from there
9. Press "Step" to run one operation at a time, either from a paused sort or to start a new one
10. After a sort finishes, press "Start" to replay it on the same array, or pick another algorithm to sort that same array with it

## License

This project is licensed under the [MIT](https://choosealicense.com/licenses/mit/) License

## Acknowledgments

- Inspired by [The Sound of Sorting](https://panthema.net/2013/sound-of-sorting/) by Timo Bingmann, whose demo program and videos brought these algorithms to life with sound
- Designed to make learning about sorting algorithms engaging and interactive 
