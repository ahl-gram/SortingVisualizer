/// Bubble sort across a gap that shrinks by a factor of 1.3 each pass, then between neighbors until nothing swaps.
enum CombSort {
    static func sort<T: Comparable>(
        array: [T],
        onStep: SortingStepType.StepCallback<T>
    ) async -> [T] {
        var arr = array
        var gap = arr.count
        var swapped = false

        while gap > 1 || swapped {
            gap = max(gap * 10 / 13, 1)
            swapped = false

            for i in 0..<(arr.count - gap) {
                guard await onStep(.compare(i, i + gap), arr) else { return arr }
                guard arr[i] > arr[i + gap] else { continue }

                arr.swapAt(i, i + gap)
                swapped = true
                guard await onStep(.swap(i, i + gap), arr) else { return arr }
            }
        }

        _ = await onStep(.completed, arr)
        return arr
    }
}
