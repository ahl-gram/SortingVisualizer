import Foundation
import SwiftUI

/// Turns the steps a sorting algorithm reports into bar updates, animations, pauses and tones.
enum SortingAnimator {
    private typealias Durations = AppConstants.Animation

    struct SortingParams {
        let stepDelay: UInt64
        let audioManager: AudioManager
        let updateBars: ([SortingBar]) -> Void
        let pause: (UInt64) async -> Void
    }

    /// `currentSpeed` is awaited before every step: it holds a paused sort and gives the speed to go on at.
    /// It is given the step, because Step passes over bookkeeping steps.
    /// `pause` is replaceable so tests can total the pauses instead of sleeping through them.
    static func runSortingAlgorithm(
        type: SortingAlgorithmType,
        bars: [SortingBar],
        animationSpeed: Double,
        audioManager: AudioManager,
        updateBars: @escaping ([SortingBar]) -> Void,
        currentSpeed: ((SortingStep<Int>) async -> Double)? = nil,
        pause: @escaping (UInt64) async -> Void = sleep
    ) async {
        func makeParams(atSpeed speed: Double) -> SortingParams {
            SortingParams(
                stepDelay: stepDelay(forSpeed: speed),
                audioManager: audioManager,
                updateBars: updateBars,
                pause: pause
            )
        }
        var speed = animationSpeed
        var params = makeParams(atSpeed: speed)
        let sortFunction = SortingAlgorithmType.getSortingFunction(for: type)
        var currentBars = bars

        _ = await sortFunction(bars.map(\.value)) { step, _ in
            if let currentSpeed {
                let newSpeed = await currentSpeed(step)
                if newSpeed != speed {
                    speed = newSpeed
                    params = makeParams(atSpeed: speed)
                }
            }
            guard let nextBars = await processSortingStep(step, bars: currentBars, params: params) else {
                return false
            }
            currentBars = nextBars
            return true
        }
    }

    static func sleep(nanoseconds: UInt64) async {
        try? await Task.sleep(nanoseconds: nanoseconds)
    }

    static func stepDelay(forSpeed animationSpeed: Double) -> UInt64 {
        UInt64(Double(Durations.baseDelay) / animationSpeed)
    }

    /// Returns the bars after the step, or nil when the sort should stop (cancelled or completed).
    private static func processSortingStep(
        _ step: SortingStep<Int>,
        bars: [SortingBar],
        params: SortingParams
    ) async -> [SortingBar]? {
        guard !Task.isCancelled else { return nil }

        switch step {
        case .compare(let index1, let index2):
            let highlighted = await setState(.comparing, at: [index1, index2], in: bars, duration: Durations.standardDuration, params: params)
            await playTone(forValue: highlighted[index1].value, params: params)

            // Split the step's pause around the second bar's tone, so sound doesn't slow comparisons down
            if params.audioManager.isAudioEnabled && index1 != index2 {
                let firstHalf = params.stepDelay / 2
                await params.pause(firstHalf)
                await playTone(forValue: highlighted[index2].value, params: params)
                await params.pause(params.stepDelay - firstHalf)
            } else {
                await params.pause(params.stepDelay)
            }

            // A bar compared with itself (Quick Sort's pivot) stays highlighted until a later compare clears it
            guard index1 != index2 else { return highlighted }
            return await setState(.unsorted, at: [index1, index2], in: highlighted, duration: Durations.standardDuration, params: params)

        case .swap(let index1, let index2):
            let swapped = await swapBars(index1, index2, in: bars, params: params)
            await params.pause(params.stepDelay)
            return swapped

        case .merge(let index, let newValue):
            let merging = await setState(.merging, at: [index], in: bars, duration: Durations.shortDuration, params: params)
            await params.pause(params.stepDelay / 3)
            let written = await setValue(newValue, at: index, in: merging, params: params)
            await params.pause(params.stepDelay / 2)
            return await setState(.unsorted, at: [index], in: written, duration: Durations.standardDuration, params: params)

        case .bucket(let index, _):
            let highlighted = await setState(.comparing, at: [index], in: bars, duration: Durations.standardDuration, params: params)
            await playTone(forValue: highlighted[index].value, params: params)
            await params.pause(params.stepDelay)
            return await setState(.unsorted, at: [index], in: highlighted, duration: Durations.standardDuration, params: params)

        case .move(let from, let to):
            let moved = await moveBar(from: from, to: to, in: bars, params: params)
            await playTone(forValue: moved[to].value, params: params)
            await params.pause(params.stepDelay)
            return await setState(.unsorted, at: [to], in: moved, duration: Durations.standardDuration, params: params)

        case .markSorted(let index):
            return await setState(.sorted, at: [index], in: bars, duration: Durations.sortedMarkDuration, params: params)

        case .completed:
            await markAllAsSorted(bars, params: params)
            return nil
        }
    }

    @MainActor
    private static func setState(
        _ state: BarState,
        at indexes: [Int],
        in bars: [SortingBar],
        duration: Double,
        params: SortingParams
    ) -> [SortingBar] {
        var updated = bars
        for index in indexes {
            updated[index].state = state
        }
        withAnimation(.easeInOut(duration: duration)) {
            params.updateBars(updated)
        }
        return updated
    }

    /// `.swap(i, i)` only republishes the bars.
    @MainActor
    private static func swapBars(
        _ index1: Int,
        _ index2: Int,
        in bars: [SortingBar],
        params: SortingParams
    ) -> [SortingBar] {
        var updated = bars
        let animation: Animation
        if index1 == index2 {
            animation = .easeInOut(duration: Durations.shortDuration)
        } else {
            updated.swapAt(index1, index2)
            animation = .spring(response: Durations.standardDuration, dampingFraction: Durations.swapDamping)
        }
        withAnimation(animation) {
            params.updateBars(updated)
        }
        return updated
    }

    /// Lights the bar as it moves. The bars in between slide over to make room.
    @MainActor
    private static func moveBar(
        from: Int,
        to: Int,
        in bars: [SortingBar],
        params: SortingParams
    ) -> [SortingBar] {
        var updated = bars
        var bar = updated.remove(at: from)
        bar.state = .comparing
        updated.insert(bar, at: to)
        withAnimation(.spring(response: Durations.standardDuration, dampingFraction: Durations.swapDamping)) {
            params.updateBars(updated)
        }
        return updated
    }

    @MainActor
    private static func setValue(
        _ value: Int,
        at index: Int,
        in bars: [SortingBar],
        params: SortingParams
    ) -> [SortingBar] {
        var updated = bars
        updated[index].value = value
        withAnimation(.spring(response: Durations.standardDuration, dampingFraction: Durations.mergeDamping)) {
            params.updateBars(updated)
        }
        params.audioManager.playTone(forValue: value)
        return updated
    }

    @MainActor
    private static func markAllAsSorted(_ bars: [SortingBar], params: SortingParams) {
        let sorted = bars.map { bar in
            var copy = bar
            copy.state = .sorted
            return copy
        }
        withAnimation(.easeInOut(duration: Durations.completionDuration)) {
            params.updateBars(sorted)
        }
    }

    @MainActor
    private static func playTone(forValue value: Int, params: SortingParams) {
        params.audioManager.playTone(forValue: value)
    }
}
