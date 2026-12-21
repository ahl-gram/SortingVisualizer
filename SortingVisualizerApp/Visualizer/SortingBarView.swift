//
//  SortingBarView.swift
//  SortingVisualizerApp
//
//  Created for Sorting Visualizer App
//

import SwiftUI

struct SortingBarView: View {
    let value: Int
    let height: CGFloat
    let state: BarState
    let width: CGFloat
    
    var body: some View {
        Rectangle()
            .fill(gradientForState(state))
            .frame(width: width, height: height)
            .shadow(color: shadowForState(state), radius: state == .comparing ? 3 : 0)
            .overlay(
                Rectangle()
                    .stroke(Color.black.opacity(0.3), lineWidth: 0.5)
            )
            .animation(.easeInOut(duration: state == .completed ? AppConstants.Animation.completedFlashDuration : AppConstants.Animation.standardDuration), value: state)
            .accessibilityLabel("Value \(value), \(state.accessibilityDescription)")
    }
    
    func gradientForState(_ state: BarState) -> LinearGradient {
        switch state {
        case .unsorted: 
            return LinearGradient(
                gradient: Gradient(colors: [Color.white.opacity(0.9), Color.white]),
                startPoint: .leading,
                endPoint: .trailing
            )
        case .comparing: 
            return LinearGradient(
                gradient: Gradient(colors: [Color.green.opacity(0.8), Color.green]),
                startPoint: .leading,
                endPoint: .trailing
            )
        case .sorted: 
            return LinearGradient(
                gradient: Gradient(colors: [Color(red: 0, green: 0.7, blue: 0.9), Color(red: 0.3, green: 0.8, blue: 1.0)]),
                startPoint: .leading,
                endPoint: .trailing
            )
        case .merging:
            return LinearGradient(
                gradient: Gradient(colors: [Color.purple.opacity(0.7), Color.purple]),
                startPoint: .leading,
                endPoint: .trailing
            )
        case .completed:
            return LinearGradient(
                gradient: Gradient(colors: [Color(red: 1.0, green: 0.2, blue: 0.2), Color(red: 1.0, green: 0.2, blue: 0.2)]),
                startPoint: .leading,
                endPoint: .trailing
            )
        }
    }
    
    func shadowForState(_ state: BarState) -> Color {
        switch state {
        case .unsorted: return Color.clear
        case .comparing: return Color.green.opacity(0.7)
        case .sorted: return Color.cyan.opacity(0.3)
        case .merging: return Color.purple.opacity(0.7)
        case .completed: return Color.red.opacity(0.7)
        }
    }
}

private extension BarState {
    var accessibilityDescription: String {
        switch self {
        case .unsorted: "unsorted"
        case .comparing: "being compared"
        case .merging: "being merged"
        case .sorted, .completed: "sorted"
        }
    }
}

#Preview {
    HStack {
        SortingBarView(value: 50, height: 50, state: .unsorted, width: 10)
        SortingBarView(value: 100, height: 100, state: .comparing, width: 15)
        SortingBarView(value: 150, height: 150, state: .sorted, width: 20)
        SortingBarView(value: 120, height: 120, state: .merging, width: 15)
        SortingBarView(value: 80, height: 80, state: .completed, width: 15)
    }
    .background(Color.black)
} 