/// Bubble sort in both directions: one pass carries the largest bar right, the next the smallest bar left.
enum CocktailShakerSort {
    static func sort<T: Comparable>(
        array: [T],
        onStep: SortingStepType.StepCallback<T>
    ) async -> [T] {
        var arr = array
        var low = 0
        var high = arr.count - 1
        var isForward = true

        while low < high {
            let pairs = isForward ? Array(low..<high) : (low..<high).reversed()
            guard let swapped = await swapNeighbors(at: pairs, in: &arr, onStep: onStep) else { return arr }

            guard await onStep(.markSorted(isForward ? high : low), arr) else { return arr }
            guard swapped else { break }

            if isForward { high -= 1 } else { low += 1 }
            isForward.toggle()
        }

        _ = await onStep(.completed, arr)
        return arr
    }

    /// Compares each bar in `pairs` with the one after it, in order. Returns whether any swapped, or nil if told to stop.
    private static func swapNeighbors<T: Comparable>(
        at pairs: [Int],
        in array: inout [T],
        onStep: SortingStepType.StepCallback<T>
    ) async -> Bool? {
        var swapped = false
        for i in pairs {
            guard await onStep(.compare(i, i + 1), array) else { return nil }
            guard array[i] > array[i + 1] else { continue }

            array.swapAt(i, i + 1)
            swapped = true
            guard await onStep(.swap(i, i + 1), array) else { return nil }
        }
        return swapped
    }
}
