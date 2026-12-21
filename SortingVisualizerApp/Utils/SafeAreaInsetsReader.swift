//
//  SafeAreaInsetsReader.swift
//  SortingVisualizerApp
//
//  Created for Sorting Visualizer App
//

import SwiftUI

/// Copies the safe area insets (notch, Dynamic Island, home indicator) into a binding.
struct SafeAreaInsetsReader: View {
    @Binding var insets: EdgeInsets
    
    var body: some View {
        GeometryReader { geometry in
            Color.clear
                .onAppear {
                    insets = geometry.safeAreaInsets
                }
                .onChange(of: geometry.safeAreaInsets) { oldInsets, newInsets in
                    insets = newInsets
                }
        }
    }
}
