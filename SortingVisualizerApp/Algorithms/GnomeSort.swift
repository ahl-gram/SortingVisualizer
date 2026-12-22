/// Walks forward while neighbors are in order, and takes a step back after each swap.
enum GnomeSort {
    static func sort<T: Comparable>(
        array: [T],
        onStep: SortingStepType.StepCallback<T>
    ) async -> [T] {
        var arr = array
        var position = 1

        while position < arr.count {
            guard await onStep(.compare(position - 1, position), arr) else { return arr }

            if arr[position - 1] > arr[position] {
                arr.swapAt(position - 1, position)
                guard await onStep(.swap(position - 1, position), arr) else { return arr }
                position = max(position - 1, 1)
            } else {
                position += 1
            }
        }

        _ = await onStep(.completed, arr)
        return arr
    }
}
