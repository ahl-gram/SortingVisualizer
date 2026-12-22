/// Groups the bars by their most significant digit, then sorts inside each group by the next digit.
enum MSDRadixSort {
    private static let base = 10

    static func sort<T: BinaryInteger>(
        array: [T],
        onStep: SortingStepType.StepCallback<T>
    ) async -> [T] {
        var arr = array
        guard await sort(&arr, in: arr.indices, place: highestPlace(in: arr), onStep: onStep) else { return arr }

        _ = await onStep(.completed, arr)
        return arr
    }

    /// `place` is the power of ten to group by, or 0 when no digits are left. Returns false if told to stop.
    private static func sort<T: BinaryInteger>(
        _ array: inout [T],
        in range: Range<Int>,
        place: T,
        onStep: SortingStepType.StepCallback<T>
    ) async -> Bool {
        guard range.count > 1, place > 0 else {
            for i in range {
                guard await onStep(.markSorted(i), array) else { return false }
            }
            return true
        }

        var groups = Array(repeating: [T](), count: base)
        for i in range {
            let digit = Int(array[i] / place) % base
            guard await onStep(.bucket(i, digit), array) else { return false }
            groups[digit].append(array[i])
        }

        for (i, value) in zip(range, groups.joined()) where array[i] != value {
            array[i] = value
            guard await onStep(.merge(i, value), array) else { return false }
        }

        var start = range.lowerBound
        for group in groups {
            let end = start + group.count
            guard await sort(&array, in: start..<end, place: place / T(base), onStep: onStep) else { return false }
            start = end
        }
        return true
    }

    /// The power of ten of the largest value's first digit. Every value is grouped by the same digit places.
    private static func highestPlace<T: BinaryInteger>(in array: [T]) -> T {
        let largest = array.max() ?? 0
        var place: T = 1
        while largest / place >= T(base) { place *= T(base) }
        return place
    }
}
