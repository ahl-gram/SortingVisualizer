//
//  HapticManager.swift
//  SortingVisualizerApp
//
//  Created for Sorting Visualizer App
//

import UIKit

/// Centralized manager for haptic feedback throughout the app
class HapticManager {
    static let shared = HapticManager()
    
    private init() {}
    
    // MARK: - Button Haptic Feedback
    
    /// Triggers a light impact haptic for button taps
    func buttonTap() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.prepare()
        generator.impactOccurred()
    }
    
    /// Triggers a medium impact haptic for more significant actions
    func mediumImpact() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.prepare()
        generator.impactOccurred()
    }
}
