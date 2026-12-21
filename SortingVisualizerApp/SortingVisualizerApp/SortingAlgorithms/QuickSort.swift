import Foundation


/// Pure quicksort algorithm that reports steps through a callback
/// - Parameters:
///   - array: Array to sort
///   - onStep: Callback that's called for each step in the algorithm
/// - Returns: Sorted array
enum QuickSort {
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
        
        // Start recursive quicksort
        guard await quickSortHelper(
            array: &arr,
            low: 0,
            high: arr.count - 1,
            onStep: onStep
        ) else { return arr }
        
        // Report completion
        _ = await onStep(SortingStep.completed, arr)
        
        return arr
    }
    
    /// Helper function for quicksort. Returns false if told to stop.
    private static func quickSortHelper<T: Comparable>(
        array: inout [T],
        low: Int,
        high: Int,
        onStep: SortingStepType.StepCallback<T>
    ) async -> Bool {
        if low >= high {
            // Base case: segment is already sorted
            return await onStep(.markSorted(low), array)
        }
        
        // Partition and get pivot index
        guard let pivotIndex = await partition(
            array: &array,
            low: low,
            high: high,
            onStep: onStep
        ) else { return false }
        
        // Mark pivot as sorted
        guard await onStep(.markSorted(pivotIndex), array) else { return false }
        
        // Sort subarrays
        if pivotIndex > low {
            guard await quickSortHelper(
                array: &array,
                low: low,
                high: pivotIndex - 1,
                onStep: onStep
            ) else { return false }
        }
        
        if pivotIndex < high {
            guard await quickSortHelper(
                array: &array,
                low: pivotIndex + 1,
                high: high,
                onStep: onStep
            ) else { return false }
        }
        return true
    }
    
    /// Partition function for quicksort. Returns nil if told to stop.
    private static func partition<T: Comparable>(
        array: inout [T],
        low: Int,
        high: Int,
        onStep: SortingStepType.StepCallback<T>
    ) async -> Int? {
        // Use rightmost element as pivot
        let pivot = array[high]
        
        // Report pivot selection
        guard await onStep(.compare(high, high), array) else { return nil }
        
        // Index of smaller element
        var i = low - 1
        
        // Compare each element with pivot
        for j in low..<high {
            // Report comparison
            guard await onStep(.compare(j, high), array) else { return nil }
            
            // If current element <= pivot
            if array[j] < pivot {
                // Increment index of smaller element
                i += 1
                
                // Swap elements
                array.swapAt(i, j)
                
                // Report swap
                guard await onStep(.swap(i, j), array) else { return nil }
            }
        }
        
        // Swap pivot to its correct position
        i += 1
        array.swapAt(i, high)
        
        // Report final swap
        guard await onStep(.swap(i, high), array) else { return nil }
        
        return i
    }
}
