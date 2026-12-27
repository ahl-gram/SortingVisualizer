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
    let theme: Theme

    var body: some View {
        let style = theme.barStyle(for: state, value: value)
        let fade = theme.fadeDuration(to: state)
        // Classic's fades and moves have always taken the same time, and every theme moves like Classic
        let moveDuration = Theme.classic.fadeDuration(to: state)

        Rectangle()
            .fill(LinearGradient(colors: [style.leading, style.trailing], startPoint: .leading, endPoint: .trailing))
            .overlay(Color.white.opacity(style.whiteness))
            .shadow(color: style.glow, radius: style.glowRadius)
            .overlay(
                Rectangle()
                    .stroke(Color.black.opacity(0.3), lineWidth: 0.5)
            )
            .animation(fade > 0 ? .easeInOut(duration: fade) : nil, value: state)
            .animation(.easeInOut(duration: AppConstants.Animation.standardDuration), value: theme)
            // Keeps the color's timing off the bar's place and height, which would jump when the color doesn't fade
            .geometryGroup()
            .frame(width: width, height: height)
            .animation(.easeInOut(duration: moveDuration), value: state)
            .accessibilityLabel("Value \(value), \(state.accessibilityDescription)")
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
    VStack(spacing: 20) {
        ForEach(Theme.allCases) { theme in
            HStack(alignment: .bottom) {
                ForEach(Array(BarState.allCases.enumerated()), id: \.offset) { index, state in
                    SortingBarView(value: 100 * (index + 1), height: 20 * CGFloat(index + 1), state: state, width: 15, theme: theme)
                }
            }
        }
    }
    .padding()
    .background(Color.black)
}
