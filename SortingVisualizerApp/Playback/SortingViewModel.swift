//
//  SortingViewModel.swift
//  SortingVisualizerApp
//
//  Created for Sorting Visualizer App
//

import Foundation
import SwiftUI

@MainActor
class SortingViewModel: ObservableObject {
    @Published var bars: [SortingBar] = []
    @Published var isSorting: Bool = false
    /// A sort was paused by Pause or Step: Start resumes it, Step runs one more operation, Randomize discards it.
    @Published private(set) var isPaused: Bool = false
    /// What the current or last sort has done so far. Reset when a sort starts, kept after it finishes.
    @Published private(set) var counts = OperationCounts()
    /// Every spark thrown so far in this finish. Empty when there is nothing to draw.
    @Published private(set) var sparkBursts: [SparkBurst] = []
    private(set) var isPlayingFireworks = false
    @Published var settings: SavedSettings {
        didSet {
            guard settings != oldValue else { return }
            store?.save(settings)
            applySound()
            if settings.algorithm != oldValue.algorithm { restoreInput() }
            if !settings.theme.hasFireworks { clearSparks() }
        }
    }

    var sound: SoundSetting {
        get { settings.sound }
        set { settings.sound = newValue }
    }
    /// Changes the look at once, and the sound from the next tone. A running sort carries on.
    var theme: Theme {
        get { settings.theme }
        set { settings.theme = newValue }
    }
    /// Picking another algorithm puts back the array the last sort started from, so both sort the same input.
    var selectedAlgorithm: SortingAlgorithmType {
        get { settings.algorithm }
        set { settings.algorithm = newValue }
    }

    /// The sort is paused at its next step with no step granted, so its bars won't change until Step or Start.
    var isHoldingBeforeNextStep: Bool { gate.isHolding }

    /// The value a bar of full height stands for: the tallest in the array the sort started from, not on screen.
    var tallestValue: Int {
        (input.isEmpty ? bars : input).map(\.value).max() ?? AppConstants.BarGeneration.maxHeight
    }

    // MARK: - Private properties
    private(set) var sortingTask: Task<Void, Never>?
    /// The array the current or last sort started from.
    private var input: [SortingBar] = []
    private var lastSortFinished = false
    private var gate = StepGate() {
        didSet {
            if isPaused != gate.isPaused { isPaused = gate.isPaused }
        }
    }
    private var animationSpeed: Double = AppConstants.Animation.minAnimationSpeed
    private let audioManager: AudioManager
    private let store: SettingsStore?
    private let reducesMotion: @MainActor () -> Bool
    private let pause: (UInt64) async -> Void

    /// Without a store, nothing is remembered. `pause` is the wait between a sort's steps.
    init(
        audioManager: AudioManager = AudioManager(),
        store: SettingsStore? = nil,
        reducesMotion: @escaping @MainActor () -> Bool = { UIAccessibility.isReduceMotionEnabled },
        pause: @escaping (UInt64) async -> Void = SortingAnimator.sleep
    ) {
        self.audioManager = audioManager
        self.store = store
        self.reducesMotion = reducesMotion
        self.pause = pause
        settings = store?.load() ?? SavedSettings()
        applySound()
    }

    private func applySound() {
        audioManager.setSound(settings.sound)
        audioManager.setInstrument(settings.theme.instrument)
    }
    
    // MARK: - Public methods
    func randomizeArray(size: Int, isUniformDistribution: Bool = false) {
        // Stop any ongoing sorting
        stopSorting()
        
        var newBars: [SortingBar] = []
        
        // Define height parameters
        let minHeight = AppConstants.BarGeneration.minHeight
        let maxHeight = AppConstants.BarGeneration.maxHeight
        
        // Calculate the range of heights
        let heightRange = maxHeight - minHeight
        
        // Generate heights based on the distribution type
        var heights: [Int] = []
        
        // Uniform distribution - evenly spaced heights
        if isUniformDistribution {
            // Multiply before dividing so the last bar lands exactly on maxHeight
            for i in 0..<size {
                let offset = size > 1 ? i * heightRange / (size - 1) : 0
                heights.append(minHeight + offset)
            }
            
            // Shuffle the heights for final randomization
            heights.shuffle()
        } else {
            // Random distribution - completely random heights within the range
            for _ in 0..<size {
                let randomHeight = Int.random(in: minHeight...maxHeight)
                heights.append(randomHeight)
            }
        }
        
        // Create bars with the generated heights
        for height in heights {
            newBars.append(SortingBar(value: height))
        }
        
        // Update the bars array
        withAnimation {
            bars = newBars
        }
        input = newBars
        lastSortFinished = false
    }
    
    /// Resumes a paused sort at this speed, or starts a new one.
    func startSorting(animationSpeed: Double) {
        self.animationSpeed = animationSpeed
        if isPaused {
            gate.resume()
            isSorting = true
            return
        }

        beginSort(animationSpeed: animationSpeed)
        isSorting = true
    }

    /// Discards any sort and puts back the array the last sort started from.
    func restoreInput() {
        stopSorting()
        lastSortFinished = false
        guard !input.isEmpty else { return }
        withAnimation {
            bars = input
        }
    }

    /// Sets the speed a sort runs at from its next step, whether it is running, paused or not started.
    func changeSpeed(to animationSpeed: Double) {
        self.animationSpeed = animationSpeed
    }

    /// Runs one operation of a paused sort, or starts a sort and holds it after its first operation.
    func stepSorting(animationSpeed: Double) {
        guard !isSorting else { return }
        self.animationSpeed = animationSpeed
        if sortingTask == nil {
            beginSort(animationSpeed: animationSpeed)
        }
        gate.grantStep()
    }

    /// Starts from the array the last sort started from if that sort finished, or else from the bars on screen.
    private func beginSort(animationSpeed: Double) {
        stopSorting()
        counts = OperationCounts()
        if lastSortFinished {
            lastSortFinished = false
            withAnimation {
                bars = input
            }
        } else {
            input = bars
        }

        // Start a new sorting task based on selected algorithm
        // The completion sweep runs inside this task so stopSorting() cancels it too.
        sortingTask = Task { [weak self, selectedAlgorithm, bars, audioManager, pause] in
            await SortingAnimator.runSortingAlgorithm(
                type: selectedAlgorithm,
                bars: bars,
                animationSpeed: animationSpeed,
                audioManager: audioManager,
                updateBars: { updatedBars in
                    // A cancelled sort still finishes its step: don't let it overwrite Randomize
                    guard !Task.isCancelled else { return }
                    self?.bars = updatedBars
                },
                currentSpeed: { step in await self?.admit(step) ?? animationSpeed },
                pause: pause
            )
            guard !Task.isCancelled else { return }
            self?.playSweepIfSteppedToTheEnd()
            await self?.playCompletionAnimation()
            guard !Task.isCancelled else { return }
            self?.lastSortFinished = true
            self?.isSorting = false
            self?.gate = StepGate()
            self?.sortingTask = nil
        }
    }

    /// Holds the sort before its next step, keeping the bars as they are, until Start resumes it.
    /// During the fireworks there is nothing left to hold, so it ends them.
    func pauseSorting() {
        guard !isPlayingFireworks else { return endFireworks() }
        guard isSorting, sortingTask != nil else { return }
        isSorting = false
        gate.pause()
    }

    /// Finishes the sort now instead of when the last spark is gone. Does nothing at any other time.
    func endFireworks() {
        guard isPlayingFireworks else { return }
        clearSparks()
    }

    private func clearSparks() {
        isPlayingFireworks = false
        if !sparkBursts.isEmpty { sparkBursts = [] }
    }

    /// Discards the sort, running or paused.
    func stopSorting() {
        sortingTask?.cancel()
        sortingTask = nil
        isSorting = false
        gate = StepGate()
        clearSparks()

        // Reset all bars to unsorted state (immutable)
        bars = bars.map { bar in
            var copy = bar
            copy.state = .unsorted
            return copy
        }
    }
    
    /// Waits for the step to be let through, counts it, and returns the speed to run it at.
    private func admit(_ step: SortingStep<Int>) async -> Double {
        await waitWhilePaused(isBookkeeping: step.isBookkeeping)
        if !Task.isCancelled {
            counts = counts.adding(step)
        }
        return animationSpeed
    }

    /// Returns at once unless the sort is paused. Then it waits for Start, or for Step to let one step through.
    private func waitWhilePaused(isBookkeeping: Bool = false) async {
        while !gate.takeStep(isBookkeeping: isBookkeeping) && !Task.isCancelled {
            try? await Task.sleep(nanoseconds: AppConstants.Animation.pausePollInterval)
        }
    }

    /// Stepping onto the sort's last step plays the completion sweep, rather than holding before it.
    private func playSweepIfSteppedToTheEnd() {
        guard gate.isPaused, gate.isBeingStepped else { return }
        gate.resume()
        isSorting = true
    }

    /// Highlights bars in order from shortest to tallest, at top speed whatever speed the sort ran at
    private func playCompletionAnimation() async {
        // First, reset all bars to "sorted" state
        withAnimation(.easeInOut(duration: AppConstants.Animation.standardDuration)) {
            for i in 0..<bars.count {
                bars[i].state = .sorted
            }
        }
        
        let barDelay = SortingAnimator.stepDelay(forSpeed: AppConstants.Animation.maxAnimationSpeed)
        let sortedIndices = bars.indices.sorted { bars[$0].value < bars[$1].value }
        
        // Highlight each bar in sequence from shortest to tallest
        for index in sortedIndices {
            await waitWhilePaused()

            // Stop may have replaced the bars while this task slept
            guard !Task.isCancelled else { return }

            // Flash the bar
            withAnimation(.easeInOut(duration: AppConstants.Animation.shortDuration)) {
                bars[index].state = .completed
            }
            audioManager.playTone(forValue: bars[index].value)
            throwSparks(offBarAt: index)

            // Wait before highlighting the next bar
            try? await Task.sleep(nanoseconds: barDelay)
            guard !Task.isCancelled else { return }
            
            // Set back to sorted state
            withAnimation(.easeInOut(duration: AppConstants.Animation.shortDuration)) {
                bars[index].state = .sorted
            }
        }
        
        // Final pause to appreciate the completed sort
        await waitWhilePaused()
        guard theme.hasFireworks else {
            try? await Task.sleep(nanoseconds: barDelay * 2)
            return
        }
        try? await Task.sleep(nanoseconds: AppConstants.Animation.chordDelay)
        await waitWhilePaused()
        guard !Task.isCancelled else { return }
        await playFireworks()
    }

    private func throwSparks(offBarAt index: Int) {
        guard theme.hasFireworks, !reducesMotion() else { return }
        let value = bars[index].value
        sparkBursts.append(.offBar(at: index, value: value, hue: theme.sparkHue(forValue: value), start: .now))
    }

    /// Plays the closing chord, and holds the finish until the last spark is gone or someone ends it.
    private func playFireworks() async {
        audioManager.playClosingChord()
        guard !reducesMotion() else { return }

        let fireworks = SparkBurst.fireworks(over: bars.map(\.value), hues: theme.fireworkHues, start: .now)
        let end = fireworks.map(\.end).max() ?? .now
        sparkBursts += fireworks
        isPlayingFireworks = true
        while isPlayingFireworks, Date.now < end, !Task.isCancelled {
            try? await Task.sleep(nanoseconds: AppConstants.Animation.pausePollInterval)
        }
        // A stopped sort has already cleared its own, and these could be the next one's
        guard !Task.isCancelled else { return }
        clearSparks()
    }
    
    deinit {
        audioManager.cleanup()
    }
} 
