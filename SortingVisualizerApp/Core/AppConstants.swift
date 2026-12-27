import Foundation
import SwiftUI

/// Global constants for the Sorting Visualizer App
/// These constants are accessible across the entire application
enum AppConstants {
    // MARK: - Animation Constants
    enum Animation {
        /// Pause per step at 1x speed (nanoseconds): 0.5 second
        static let baseDelay: UInt64 = 500_000_000
        
        /// Highlighting, un-highlighting and swapping bars
        static let standardDuration: Double = 0.3
        
        /// Quick transitions: a bar being merged, an in-place update, each bar of the completion sweep
        static let shortDuration: Double = 0.2
        
        /// The red flash on each bar during the completion sweep
        static let completedFlashDuration: Double = 0.1
        
        /// Marking the last bars sorted when a sort completes
        static let completionDuration: Double = 1.0
        
        /// Marking a single bar as sorted
        static let sortedMarkDuration: Double = 0.5
        
        /// The controls making way for the slim strip when a sort starts, and coming back
        static let controlsDuration: Double = 0.5
        
        /// Spring damping when two bars swap places
        static let swapDamping: Double = 0.7
        
        /// Spring damping when a merge changes a bar's height
        static let mergeDamping: Double = 0.6
        
        /// How often a paused sort checks whether Start has resumed it (nanoseconds)
        static let pausePollInterval: UInt64 = 20_000_000

        /// From the end of the sweep to the chord and the first firework (nanoseconds)
        static let chordDelay: UInt64 = 80_000_000

        /// Slowest speed: one step every baseDelay
        static let minAnimationSpeed: Double = 1.0
        
        /// Fastest speed: one step every baseDelay / 20 (25 ms)
        static let maxAnimationSpeed: Double = 20.0
    }
    
    // MARK: - Audio Constants
    enum Audio {
        /// How long a tone lasts (seconds), at every speed: at high speed tones overlap
        static let shortTone: Float = 0.03
        static let mediumTone: Float = 0.1
        static let longTone: Float = 0.3

        /// How much sound to hand the hardware at a time (seconds)
        static let bufferDuration: TimeInterval = 0.005

        /// Peak level of all an instrument's tones together, out of 1
        static let sineVolume: Float = 0.5
        static let eightBitVolume: Float = 0.39
        static let marimbaVolume: Float = 0.99

        /// Most tones that sound at once; more are dropped
        static let maxTones: Int = 64

        /// Longest fade-in and fade-out (seconds); a short tone fades over a quarter of its length each way
        static let maxFadeDuration: Float = 0.01
        
        /// The closing chord: C4, E4, G4, C5, E5 and C6 (Hz), each starting a moment after the last (seconds)
        static let chordNotes: [Float] = [261.63, 329.63, 392, 523.25, 659.26, 1046.5]
        static let chordNoteGap: Float = 0.035

        /// Pitch of the shortest bar (Hz)
        static let baseFrequency: Float = 233.0

        /// Pitch of the tallest bar (Hz)
        static let maxFrequency: Float = 1325.0
    }
    
    // MARK: - Bar Generation Constants
    enum BarGeneration {
        /// Minimum height for bars
        static let minHeight: Int = 10
        
        /// Maximum height
        static let maxHeight: Int = 500

        /// Sizes the array size slider allows
        static let arraySizeRange: ClosedRange<Double> = 10...100
    }
    
    // MARK: - UI Constants
    enum UI {
        /// Standard corner radius for UI elements
        static let cornerRadius: CGFloat = 8
    }
    
    // MARK: - Default Values
    enum DefaultValues {
        /// Default size of the array to be sorted
        static let arraySize: Double = 25
        
        /// Default animation speed
        static let animationSpeed: Double = 12.0
        
        /// Default distribution type (uniform or not)
        static let isUniformDistribution: Bool = false

        /// Theme when the app opens
        static let theme: Theme = .rainbow

        /// Sound when the app opens
        static let sound: SoundSetting = .medium

        /// Algorithm when the app opens
        static let algorithm: SortingAlgorithmType = .bubble
    }
} 