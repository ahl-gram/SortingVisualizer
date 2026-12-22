/// Igor van den Hoven's Cubesort, written from his description (https://github.com/scandum/binary_cube), not his code.
/// Each bar is filed into a cube of small buckets by looking up x, then y. Whatever outgrows the cube is split.
/// The cube lies flat at the front of the array, one bucket after another.
enum CubeSort {
    /// `cube[x][y]` is how many bars that bucket holds.
    private typealias Cube = [[Int]]

    static func sort<T: Comparable>(
        array: [T],
        onStep: SortingStepType.StepCallback<T>
    ) async -> [T] {
        var arr = array
        if arr.count > 1 {
            var cube: Cube = [[1]]
            for key in 1..<arr.count {
                guard let grown = await file(key, into: cube, in: &arr, onStep: onStep) else { return arr }
                cube = grown
            }
            guard await finishBuckets(of: cube, in: &arr, onStep: onStep) else { return arr }
        }

        _ = await onStep(.completed, arr)
        return arr
    }

    /// Moves the bar at `key` to the end of its bucket. Returns the cube with that bar in it, or nil if told to stop.
    private static func file<T: Comparable>(
        _ key: Int,
        into cube: Cube,
        in array: inout [T],
        onStep: SortingStepType.StepCallback<T>
    ) async -> Cube? {
        let xFloors = starts(of: cube.map { $0.reduce(0, +) }, from: 0)
        guard let x = await lastFloor(of: xFloors, notAbove: key, in: array, onStep: onStep) else { return nil }
        let yFloors = starts(of: cube[x], from: xFloors[x])
        guard let y = await lastFloor(of: yFloors, notAbove: key, in: array, onStep: onStep) else { return nil }

        let end = yFloors[y] + cube[x][y]
        array.insert(array.remove(at: key), at: end)
        guard await onStep(.move(key, end), array) else { return nil }

        var grown = cube
        grown[x][y] += 1
        let limit = 2 * cube.count
        guard grown[x][y] > limit else { return grown }

        guard await insertionSort(yFloors[y]...end, in: &array, onStep: onStep) else { return nil }
        let half = grown[x][y] / 2
        grown[x].replaceSubrange(y...y, with: [half, grown[x][y] - half])
        guard grown[x].count > limit else { return grown }

        let row = grown[x]
        grown.replaceSubrange(x...x, with: [Array(row[..<(row.count / 2)]), Array(row[(row.count / 2)...])])
        return grown
    }

    /// Where each part starts when parts of these sizes lie end to end. The bar there is the part's floor:
    /// its smallest, except in the first bucket, whose floor is never compared.
    private static func starts(of sizes: [Int], from start: Int) -> [Int] {
        sizes.dropLast().reduce(into: [start]) { $0.append($0[$0.count - 1] + $1) }
    }

    /// Binary search. A bar below every other floor belongs in the first part. Returns nil if told to stop.
    private static func lastFloor<T: Comparable>(
        of floors: [Int],
        notAbove key: Int,
        in array: [T],
        onStep: SortingStepType.StepCallback<T>
    ) async -> Int? {
        var low = 0
        var high = floors.count - 1
        while low < high {
            let middle = (low + high + 1) / 2
            guard await onStep(.compare(floors[middle], key), array) else { return nil }
            if array[floors[middle]] <= array[key] {
                low = middle
            } else {
                high = middle - 1
            }
        }
        return low
    }

    /// The buckets are in order but the bars inside them may not be. Returns false if told to stop.
    private static func finishBuckets<T: Comparable>(
        of cube: Cube,
        in array: inout [T],
        onStep: SortingStepType.StepCallback<T>
    ) async -> Bool {
        let sizes = cube.flatMap { $0 }
        for (start, size) in zip(starts(of: sizes, from: 0), sizes) {
            let bucket = start...(start + size - 1)
            guard await insertionSort(bucket, in: &array, onStep: onStep) else { return false }
            for i in bucket {
                guard await onStep(.markSorted(i), array) else { return false }
            }
        }
        return true
    }

    /// Returns false if told to stop.
    private static func insertionSort<T: Comparable>(
        _ bucket: ClosedRange<Int>,
        in array: inout [T],
        onStep: SortingStepType.StepCallback<T>
    ) async -> Bool {
        for i in bucket.dropFirst() {
            var j = i
            while j > bucket.lowerBound {
                guard await onStep(.compare(j - 1, j), array) else { return false }
                guard array[j - 1] > array[j] else { break }

                array.swapAt(j - 1, j)
                guard await onStep(.swap(j - 1, j), array) else { return false }
                j -= 1
            }
        }
        return true
    }
}
