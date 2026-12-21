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
        
        /// Spring damping when two bars swap places
        static let swapDamping: Double = 0.7
        
        /// Spring damping when a merge changes a bar's height
        static let mergeDamping: Double = 0.6
        
        /// How often a paused sort checks whether Start has resumed it (nanoseconds)
        static let pausePollInterval: UInt64 = 20_000_000

        /// Slowest speed: one step every baseDelay
        static let minAnimationSpeed: Double = 1.0
        
        /// Fastest speed: one step every baseDelay / 20 (25 ms)
        static let maxAnimationSpeed: Double = 20.0
    }
    
    // MARK: - Audio Constants
    enum Audio {
        /// Maximum possible bar value used for normalization (must match BarGeneration.maxHeight)
        static let maxBarValue: Int = BarGeneration.maxHeight
        
        /// Longest tone (seconds); faster speeds shorten tones so each ends before the next
        static let toneDuration: Float = 0.1

        /// Share of the gap before the next tone that a shortened tone fills, leaving room for timing jitter
        static let toneGapFraction: Float = 0.8

        /// Longest fade-in and fade-out (seconds); a short tone fades over a quarter of its length each way
        static let maxFadeDuration: Float = 0.01
        
        /// Bar value whose pitch plays when a bar is marked sorted
        static let sortedToneValue: Int = 200

        /// Bar value whose pitch plays for bucket 0 in Radix and Bucket Sort
        static let bucketToneBase: Int = 100

        /// Added to bucketToneBase per bucket index
        static let bucketToneStep: Int = 10

        /// Base frequency for the tone (Bflat 3 note)
        static let baseFrequency: Float = 233.0

        /// Maximum frequency for the tone (Bflat 5 note)
        static let maxFrequency: Float = 932.0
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

        /// Default status of the audio
        static let isAudioEnabled: Bool = false
    }
} 