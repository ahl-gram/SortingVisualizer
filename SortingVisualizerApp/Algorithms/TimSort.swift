import Foundation


/// A simplified Timsort: insertion sort for runs shorter than `insertionSortThreshold`, merge sort above that
/// - Parameters:
///   - array: Array to sort
///   - onStep: Callback that's called for each step in the algorithm
/// - Returns: Sorted array
enum TimSort {
    private static let insertionSortThreshold = 16

    static func sort<T: Comparable>(
        array: [T],
        onStep: SortingStepType.StepCallback<T>
    ) async -> [T] {
        let arr = array
        let n = arr.count
        
        // Check for empty or single-element array
        if n <= 1 {
            _ = await onStep(SortingStep.completed, arr)
            return arr
        }
        
        if n < insertionSortThreshold {
            return await InsertionSort.sort(array: arr, onStep: onStep)
        }
        
        // For larger arrays, use merge sort with insertion sort for small subarrays
        guard let result = await timSortHelper(array: arr, start: 0, end: n - 1, onStep: onStep) else { return arr }
        
        // Report completion
        _ = await onStep(SortingStep.completed, result)
        
        return result
    }
    
    /// Helper function for Tim Sort
    /// - Parameters:
    ///   - array: Array to sort
    ///   - start: Start index
    ///   - end: End index
    ///   - onStep: Callback that's called for each step in the algorithm
    /// - Returns: Sorted array, or nil if told to stop
    private static func timSortHelper<T: Comparable>(
        array: [T],
        start: Int,
        end: Int,
        onStep: SortingStepType.StepCallback<T>
    ) async -> [T]? {
        var arr = array
        
        // Base case: if the subarray is small enough, use insertion sort
        if end - start + 1 < insertionSortThreshold {
            let subArray = Array(arr[start...end])
            guard let sortedSubArray = await insertionSortSubarray(array: subArray, onStep: { step, updated in
                // Map the steps to the correct indices in the original array
                let mappedStep: SortingStep<T>
                switch step {
                case .compare(let i, let j):
                    mappedStep = .compare(i + start, j + start)
                case .swap(let i, let j):
                    mappedStep = .swap(i + start, j + start)
                case .markSorted(let i):
                    mappedStep = .markSorted(i + start)
                case .completed:
                    mappedStep = step
                case .merge(let i, let value):
                    mappedStep = .merge(i + start, value)
                case .bucket(let i, let j):
                    mappedStep = .bucket(i + start, j)
                case .move(let i, let j):
                    mappedStep = .move(i + start, j + start)
                }
                
                // Update the original array with the subarray changes
                var tempArr = arr
                for (i, val) in updated.enumerated() {
                    tempArr[start + i] = val
                }
                
                return await onStep(mappedStep, tempArr)
            }) else { return nil }
            
            // Update the original array with the sorted subarray
            for (i, val) in sortedSubArray.enumerated() {
                arr[start + i] = val
            }
            
            return arr
        }
        
        // Recursive case: divide and conquer with merge sort
        let mid = start + (end - start) / 2
        
        // Sort left half
        guard let leftSorted = await timSortHelper(array: arr, start: start, end: mid, onStep: onStep) else { return nil }
        
        // Sort right half
        guard var bothSorted = await timSortHelper(array: leftSorted, start: mid + 1, end: end, onStep: onStep) else { return nil }
        
        // Merge the sorted halves
        guard await MergeSort.merge(array: &bothSorted, start: start, mid: mid, end: end, onStep: onStep) else { return nil }
        return bothSorted
    }
    
    /// Helper function for Tim Sort to perform insertion sort on a subarray
    /// - Parameters:
    ///   - array: Subarray to sort
    ///   - onStep: Callback that's called for each step in the algorithm
    /// - Returns: Sorted subarray, or nil if told to stop
    private static func insertionSortSubarray<T: Comparable>(
        array: [T],
        onStep: SortingStepType.StepCallback<T>
    ) async -> [T]? {
        var arr = array
        let n = arr.count
        
        for i in 1..<n {
            let key = arr[i]
            var j = i - 1
            
            // Compare elements and shift as needed
            while j >= 0 {
                guard await onStep(.compare(j, j + 1), arr) else { return nil }
                
                if arr[j] > key {
                    arr[j + 1] = arr[j]
                    guard await onStep(.swap(j, j + 1), arr) else { return nil }
                    j -= 1
                } else {
                    break
                }
            }
            
            arr[j + 1] = key
        }
        
        return arr
    }
}
