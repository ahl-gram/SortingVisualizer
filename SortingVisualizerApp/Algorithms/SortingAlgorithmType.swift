//
//  SortingAlgorithmType.swift
//  SortingVisualizerApp
//
//  Created for Sorting Visualizer App
//

import Foundation

// Define the available sorting algorithms
enum SortingAlgorithmType: String, CaseIterable, Identifiable {
    case bubble = "Bubble Sort"
    case quick = "Quick Sort"
    case merge = "Merge Sort"
    case insertion = "Insertion Sort"
    case heap = "Heap Sort"
    case radix = "Radix Sort (LSD)"
    case tim = "Tim Sort"
    case bucket = "Bucket Sort"
    case selection = "Selection Sort"
    case shell = "Shell Sort"
    case cube = "Cube Sort"
    case bogo = "Bogo Sort"
    case cocktailShaker = "Cocktail Shaker Sort"
    case gnome = "Gnome Sort"
    case comb = "Comb Sort"
    case oddEven = "Odd-Even Sort"
    case bitonic = "Bitonic Sort"
    case radixMSD = "Radix Sort (MSD)"

    var id: String { self.rawValue }
    
    var description: String {
        switch self {
        case .bubble:
            return "A simple comparison-based sort that repeatedly steps through the list, compares adjacent elements, and swaps them if they are in the wrong order. Average time complexity: O(n²)"
        case .quick:
            return "A divide-and-conquer sort that works by selecting a 'pivot' element and partitioning the array around the pivot. Average time complexity: O(n log n)"
        case .merge:
            return "A divide-and-conquer sort that divides the array into halves, sorts them separately, and then merges the sorted halves. Average time complexity: O(n log n)"
        case .insertion:
            return "A simple sort that builds the final sorted array one item at a time, similar to how people sort playing cards in their hands. Average time complexity: O(n²)"
        case .heap:
            return "A comparison-based sort that uses a binary heap data structure. It transforms the array into a heap, then repeatedly extracts the maximum element and rebuilds the heap. Average time complexity: O(n log n)"
        case .radix:
            return "A non-comparative sort that sorts data by processing individual digits. It groups numbers by digit values and sorts from least to most significant digit. Average time complexity: O(nk) where k is the number of digits"
        case .tim:
            return "A simplified version of Timsort, a hybrid sort named after Tim Peters. It uses insertion sort on runs of fewer than 16 elements and merges the sorted runs. Average time complexity: O(n log n)"
        case .bucket:
            return "A distribution sort that distributes elements into a number of buckets, sorts each bucket individually, and then concatenates the buckets. Performs best with uniform distributions. Average time complexity: O(n+k), where k is the number of buckets"
        case .selection:
            return "A simple in-place comparison sort that divides the input into a sorted and an unsorted region. It repeatedly finds the minimum element from the unsorted region and puts it at the end of the sorted region. Average time complexity: O(n²)"
        case .shell:
            return "An in-place comparison sort that generalizes insertion sort by allowing the exchange of items that are far apart. It uses a gap sequence to compare elements that are a certain distance apart, reducing the number of comparisons needed. This version halves the gap each pass, which has a worst-case time complexity of O(n²)"
        case .cube:
            return "Files each element into a cube of small buckets by looking up x, then y. Any part that grows too big is split, so the cube stays balanced. Here it lies flat, growing from the left, and a last sort of each bucket finishes the job. Published time complexity: O(n log n)"
        case .bogo:
            return "A highly inefficient sorting algorithm used for educational or humorous purposes. It works by repeatedly shuffling the array until it happens to be sorted. Average time complexity: O(n!)"
        case .cocktailShaker:
            return "A bubble sort that works in both directions. One pass carries the largest element to the end, and the next carries the smallest to the start, so the sorted part grows from both ends. Average time complexity: O(n²)"
        case .gnome:
            return "Sorts like a gnome tidying a row of flower pots. It walks forward while neighbors are in order, and after each swap it steps back to check the one before. Average time complexity: O(n²)"
        case .comb:
            return "A bubble sort that starts by comparing elements far apart. The gap shrinks after each pass until it compares neighbors, so small elements near the end reach the front quickly. Worst-case time complexity: O(n²)"
        case .oddEven:
            return "A bubble sort that takes turns between two sets of neighboring pairs: first the odd ones, then the even ones. It stops when neither set needs a swap. Average time complexity: O(n²)"
        case .bitonic:
            return "A sorting network: the elements it compares depend only on how many there are, never on their values. It sorts the two halves in opposite directions, then merges them in a fixed pattern. Time complexity: O(n log² n)"
        case .radixMSD:
            return "A non-comparative sort that starts from the most significant digit. It groups numbers by their hundreds, then each group by its tens, then by its ones, so rough order appears early. Average time complexity: O(nk) where k is the number of digits"
        }
    }

    /// Maps algorithm type to the corresponding sorting function
    static func getSortingFunction(for type: SortingAlgorithmType) -> ([Int], @escaping SortingStepType.StepCallback<Int>) async -> [Int] {
        switch type {
        case .bubble:
            return BubbleSort.sort
        case .quick:
            return QuickSort.sort
        case .merge:
            return MergeSort.sort
        case .insertion:
            return InsertionSort.sort
        case .heap:
            return HeapSort.sort
        case .radix:
            return RadixSort.sort
        case .tim:
            return TimSort.sort
        case .bucket:
            return BucketSort.sort
        case .selection:
            return SelectionSort.sort
        case .shell:
            return ShellSort.sort
        case .cube:
            return CubeSort.sort
        case .bogo:
            return BogoSort.sort
        case .cocktailShaker:
            return CocktailShakerSort.sort
        case .gnome:
            return GnomeSort.sort
        case .comb:
            return CombSort.sort
        case .oddEven:
            return OddEvenSort.sort
        case .bitonic:
            return BitonicSort.sort
        case .radixMSD:
            return MSDRadixSort.sort
        }
    }
}


