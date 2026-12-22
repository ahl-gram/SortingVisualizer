import Foundation


/// Pure merge sort algorithm that reports steps through a callback
/// - Parameters:
///   - array: Array to sort
///   - onStep: Callback that's called for each step in the algorithm
/// - Returns: Sorted array
enum MergeSort {
    static func sort<T: Comparable>(
        array: [T],
        onStep: SortingStepType.StepCallback<T>
    ) async -> [T] {
        var arr = array
        
        // Check for empty or single-element array
        if arr.count <= 1 {
            _ = await onStep(SortingStep.completed, arr)
            return arr
        }
        
        // Start recursive merge sort
        guard await mergeSortHelper(
            array: &arr,
            start: 0,
            end: arr.count - 1,
            onStep: onStep
        ) else { return arr }
        
        // Report completion
        _ = await onStep(SortingStep.completed, arr)
        
        return arr
    }
    
    /// Helper function for merge sort. Returns false if told to stop.
    private static func mergeSortHelper<T: Comparable>(
        array: inout [T],
        start: Int,
        end: Int,
        onStep: SortingStepType.StepCallback<T>
    ) async -> Bool {
        // Base case: if the array segment has 1 or fewer elements, it's already sorted
        if start >= end {
            return true
        }
        
        // Find the middle point
        let mid = start + (end - start) / 2
        
        // Sort first and second halves
        guard await mergeSortHelper(array: &array, start: start, end: mid, onStep: onStep),
              await mergeSortHelper(array: &array, start: mid + 1, end: end, onStep: onStep) else { return false }
        
        // Merge the sorted halves
        return await merge(array: &array, start: start, mid: mid, end: end, onStep: onStep)
    }
    
    /// Merge function for merge sort (also used by Tim Sort and Cube Sort). Returns false if told to stop.
    static func merge<T: Comparable>(
        array: inout [T],
        start: Int,
        mid: Int,
        end: Int,
        onStep: SortingStepType.StepCallback<T>
    ) async -> Bool {
        // Bars are in their final place only once the whole array is merged
        let isLastMerge = start == 0 && end == array.count - 1
        
        // Create temporary arrays for the two halves
        let leftSize = mid - start + 1
        let rightSize = end - mid
        
        let leftArray = Array(array[start...(start + leftSize - 1)])
        let rightArray = Array(array[(mid + 1)...end])
        
        // Indexes for traversing the temporary arrays
        var i = 0, j = 0
        // Index for the main array
        var k = start
        
        // Merge the temporary arrays back into the main array
        while i < leftSize && j < rightSize {
            // Compare elements from both arrays
            guard await onStep(.compare(start + i, mid + 1 + j), array) else { return false }
            
            if leftArray[i] <= rightArray[j] {
                // If the current element in the left array is smaller
                // than the current element in the right array
                if array[k] != leftArray[i] {
                    // Update the element in the main array
                    array[k] = leftArray[i]
                    
                    // Report as a merge operation with the new value
                    guard await onStep(.merge(k, leftArray[i]), array) else { return false }
                }
                // Final, and no later comparison highlights it
                if isLastMerge {
                    guard await onStep(.markSorted(start + i), array) else { return false }
                }
                i += 1
            } else {
                // If the current element in the right array is smaller
                if array[k] != rightArray[j] {
                    // Update the element in the main array
                    array[k] = rightArray[j]
                    
                    // Report as a merge operation with the new value
                    guard await onStep(.merge(k, rightArray[j]), array) else { return false }
                }
                j += 1
            }
            k += 1
        }
        
        let firstUnmarked = start + i
        
        // Copy any remaining elements from the left array
        while i < leftSize {
            if array[k] != leftArray[i] {
                array[k] = leftArray[i]
                guard await onStep(.merge(k, leftArray[i]), array) else { return false }
            }
            i += 1
            k += 1
        }
        
        // Copy any remaining elements from the right array
        while j < rightSize {
            if array[k] != rightArray[j] {
                array[k] = rightArray[j]
                guard await onStep(.merge(k, rightArray[j]), array) else { return false }
            }
            j += 1
            k += 1
        }
        
        guard isLastMerge else { return true }
        for index in firstUnmarked...end {
            guard await onStep(.markSorted(index), array) else { return false }
        }
        return true
    }   
}
