/// Bubble sort that alternates between the pairs starting at odd positions and the pairs starting at even ones.
enum OddEvenSort {
    static func sort<T: Comparable>(
        array: [T],
        onStep: SortingStepType.StepCallback<T>
    ) async -> [T] {
        var arr = array
        var start = 1
        var passesWithoutSwap = 0

        while passesWithoutSwap < 2 {
            var swapped = false

            for i in stride(from: start, to: arr.count - 1, by: 2) {
                guard await onStep(.compare(i, i + 1), arr) else { return arr }
                guard arr[i] > arr[i + 1] else { continue }

                arr.swapAt(i, i + 1)
                swapped = true
                guard await onStep(.swap(i, i + 1), arr) else { return arr }
            }

            passesWithoutSwap = swapped ? 0 : passesWithoutSwap + 1
            start = 1 - start
        }

        _ = await onStep(.completed, arr)
        return arr
    }
}
