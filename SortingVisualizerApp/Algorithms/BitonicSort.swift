/// A sorting network: which bars it compares depends only on how many there are, never on their values.
enum BitonicSort {
    static func sort<T: Comparable>(
        array: [T],
        onStep: SortingStepType.StepCallback<T>
    ) async -> [T] {
        var arr = array
        guard await sort(&arr, in: arr.indices, ascending: true, isWholeArray: true, onStep: onStep) else { return arr }

        _ = await onStep(.completed, arr)
        return arr
    }

    /// Sorts the first half the opposite way from the second, then merges them. Returns false if told to stop.
    private static func sort<T: Comparable>(
        _ array: inout [T],
        in range: Range<Int>,
        ascending: Bool,
        isWholeArray: Bool = false,
        onStep: SortingStepType.StepCallback<T>
    ) async -> Bool {
        guard range.count > 1 else { return true }

        let middle = range.lowerBound + range.count / 2
        guard await sort(&array, in: range.lowerBound..<middle, ascending: !ascending, onStep: onStep),
              await sort(&array, in: middle..<range.upperBound, ascending: ascending, onStep: onStep)
        else { return false }

        return await merge(&array, in: range, ascending: ascending, isLastMerge: isWholeArray, onStep: onStep)
    }

    /// Splits at a power of two, not the middle: that is what makes lengths that aren't a power of two work.
    private static func merge<T: Comparable>(
        _ array: inout [T],
        in range: Range<Int>,
        ascending: Bool,
        isLastMerge: Bool,
        onStep: SortingStepType.StepCallback<T>
    ) async -> Bool {
        guard range.count > 1 else {
            return isLastMerge ? await onStep(.markSorted(range.lowerBound), array) : true
        }

        let distance = greatestPowerOfTwo(below: range.count)
        for i in range.lowerBound..<(range.upperBound - distance) {
            let j = i + distance
            guard await onStep(.compare(i, j), array) else { return false }
            guard ascending ? array[i] > array[j] : array[i] < array[j] else { continue }

            array.swapAt(i, j)
            guard await onStep(.swap(i, j), array) else { return false }
        }

        let split = range.lowerBound + distance
        guard await merge(&array, in: range.lowerBound..<split, ascending: ascending, isLastMerge: isLastMerge, onStep: onStep)
        else { return false }
        return await merge(&array, in: split..<range.upperBound, ascending: ascending, isLastMerge: isLastMerge, onStep: onStep)
    }

    private static func greatestPowerOfTwo(below count: Int) -> Int {
        var power = 1
        while power * 2 < count { power *= 2 }
        return power
    }
}
