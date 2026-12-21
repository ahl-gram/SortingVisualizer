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
    /// A sort was paused by Stop: Start resumes it, Randomize discards it.
    @Published private(set) var isPaused: Bool = false
    @Published var isAudioEnabled: Bool = AppConstants.DefaultValues.isAudioEnabled {
        didSet {
            audioManager.setAudioEnabled(isAudioEnabled)
        }
    }
    @Published var selectedAlgorithm: SortingAlgorithmType = .bubble
    
    // MARK: - Private properties
    private var sortingTask: Task<Void, Never>?
    private var animationSpeed: Double = AppConstants.Animation.minAnimationSpeed
    private let audioManager = AudioManager()
    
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
    }
    
    /// Resumes a paused sort at this speed, or starts a new one.
    func startSorting(animationSpeed: Double) {
        self.animationSpeed = animationSpeed
        if isPaused {
            isPaused = false
            isSorting = true
            return
        }

        stopSorting()
        isSorting = true

        // Start a new sorting task based on selected algorithm
        // The completion sweep runs inside this task so stopSorting() cancels it too.
        sortingTask = Task { [weak self, selectedAlgorithm, bars, audioManager] in
            await SortingAnimator.runSortingAlgorithm(
                type: selectedAlgorithm,
                bars: bars,
                animationSpeed: animationSpeed,
                audioManager: audioManager,
                updateBars: { updatedBars in
                    // A cancelled sort still finishes its step: don't let it overwrite Stop or Randomize
                    guard !Task.isCancelled else { return }
                    self?.bars = updatedBars
                },
                currentSpeed: { await self?.speedOnceRunning() ?? animationSpeed }
            )
            guard !Task.isCancelled else { return }
            await self?.playCompletionAnimation()
            guard !Task.isCancelled else { return }
            self?.isSorting = false
            self?.isPaused = false
            self?.sortingTask = nil
        }
    }
    
    /// Holds the sort before its next step, keeping the bars as they are, until Start resumes it.
    func pauseSorting() {
        guard isSorting, sortingTask != nil else { return }
        isSorting = false
        isPaused = true
    }

    /// Discards the sort, running or paused.
    func stopSorting() {
        sortingTask?.cancel()
        sortingTask = nil
        isSorting = false
        isPaused = false

        // Reset all bars to unsorted state (immutable)
        bars = bars.map { bar in
            var copy = bar
            copy.state = .unsorted
            return copy
        }
    }
    
    /// Waits while the sort is paused, then returns the speed to run at.
    private func speedOnceRunning() async -> Double {
        while isPaused && !Task.isCancelled {
            try? await Task.sleep(nanoseconds: AppConstants.Animation.pausePollInterval)
        }
        return animationSpeed
    }

    /// Highlights bars in order from shortest to tallest with a sequential animation
    private func playCompletionAnimation() async {
        // First, reset all bars to "sorted" state
        withAnimation(.easeInOut(duration: AppConstants.Animation.standardDuration)) {
            for i in 0..<bars.count {
                bars[i].state = .sorted
            }
        }
        
        let sortedIndices = bars.indices.sorted { bars[$0].value < bars[$1].value }
        
        // Highlight each bar in sequence from shortest to tallest
        for index in sortedIndices {
            let baseDelay = SortingAnimator.stepDelay(forSpeed: await speedOnceRunning())
            let toneDuration = AudioManager.toneDuration(fitting: baseDelay)

            // Stop may have replaced the bars while this task slept
            guard !Task.isCancelled else { return }

            // Flash the bar red
            withAnimation(.easeInOut(duration: AppConstants.Animation.shortDuration)) {
                bars[index].state = .completed
            }
            audioManager.playTone(forValue: bars[index].value, duration: toneDuration)
            
            // Wait before highlighting the next bar
            try? await Task.sleep(nanoseconds: baseDelay)
            guard !Task.isCancelled else { return }
            
            // Set back to sorted state
            withAnimation(.easeInOut(duration: AppConstants.Animation.shortDuration)) {
                bars[index].state = .sorted
            }
        }
        
        // Final pause to appreciate the completed sort
        try? await Task.sleep(nanoseconds: SortingAnimator.stepDelay(forSpeed: await speedOnceRunning()) * 2)
    }
    
    deinit {
        audioManager.cleanup()
    }
} 
