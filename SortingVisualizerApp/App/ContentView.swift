//
//  ContentView.swift
//  SortingVisualizerApp
//
//  Created by Alexander Lee on 3/13/25.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = SortingViewModel(store: SettingsStore(defaults: .standard))
    @State private var safeAreaInsets: EdgeInsets = EdgeInsets()
    @State private var showAboutView: Bool = false

    /// While a sort runs, a slim strip takes the place of the title and the control panel.
    private var showsStrip: Bool { viewModel.isSorting }

    var body: some View {
        ZStack {
            SafeAreaInsetsReader(insets: $safeAreaInsets)

            Color.black
                .ignoresSafeArea()
                .opacity(showsStrip ? 1 : 0)

            VStack(spacing: 0) {
                if !showsStrip {
                    TitleBar(theme: $viewModel.theme, onShowAbout: {
                        withAnimation(.spring()) {
                            showAboutView = true
                            HapticManager.shared.buttonTap()
                        }
                    })
                    .padding(.top, safeAreaInsets.top > 0 ? 0 : 10)
                    .padding(.bottom, 5)
                    .transition(.move(edge: .top).combined(with: .opacity))

                    Spacer()
                }

                bars

                if showsStrip {
                    SlimStrip(animationSpeed: $viewModel.settings.animationSpeed, theme: $viewModel.theme, onPauseSorting: viewModel.pauseSorting)
                        .padding(.top, 4)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                } else {
                    controlPanel
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .animation(.smooth(duration: AppConstants.Animation.controlsDuration), value: showsStrip)
            .persistentSystemOverlays(showsStrip ? .hidden : .automatic)
            .onAppear(perform: randomize)
            // Also runs on appear: skip it then, since onAppear has just made an array of this size
            .task(id: viewModel.settings.arraySize) {
                guard !viewModel.isSorting, viewModel.bars.count != Int(viewModel.settings.arraySize) else { return }
                try? await Task.sleep(nanoseconds: 100_000_000) // 100ms debounce
                guard !Task.isCancelled else { return }
                randomize()
            }
            .onChange(of: viewModel.settings.animationSpeed) { _, newSpeed in
                viewModel.changeSpeed(to: newSpeed)
            }
            .onChange(of: viewModel.settings.isUniformDistribution) {
                // Don't update during sorting
                guard !viewModel.isSorting else { return }
                randomize()
            }
        }
        .sheet(isPresented: $showAboutView) {
            AboutView(isPresented: $showAboutView, theme: viewModel.theme)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
                .presentationContentInteraction(.scrolls)
        }
    }

    @ViewBuilder
    private var bars: some View {
        if viewModel.bars.isEmpty {
            Text("Press Randomize to start")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.gray.opacity(0.2))
                .padding(.horizontal, 16)
        } else {
            BarsView(
                bars: viewModel.bars,
                tallestValue: viewModel.tallestValue,
                counts: viewModel.counts,
                algorithmName: showsStrip ? viewModel.selectedAlgorithm.rawValue : nil,
                theme: viewModel.theme,
                sparkBursts: viewModel.sparkBursts,
                safeAreaInsets: safeAreaInsets
            )
            .contentShape(.rect)
            .onTapGesture(perform: viewModel.endFireworks)
        }
    }

    /// Touches the bars, so they stand on it.
    private var controlPanel: some View {
        ControlPanelLayout(
            arraySize: $viewModel.settings.arraySize,
            animationSpeed: $viewModel.settings.animationSpeed,
            sound: $viewModel.sound,
            isUniformDistribution: $viewModel.settings.isUniformDistribution,
            selectedAlgorithm: $viewModel.selectedAlgorithm,
            onRandomize: randomize,
            onStartSorting: { viewModel.startSorting(animationSpeed: viewModel.settings.animationSpeed) },
            onStepSorting: { viewModel.stepSorting(animationSpeed: viewModel.settings.animationSpeed) },
            isPaused: viewModel.isPaused
        )
        .padding(.horizontal, 5)
        .padding(.bottom, 5)
        // Set minimum height for the control panel to ensure all controls are visible
        .frame(minHeight: 190)
    }

    private func randomize() {
        viewModel.randomizeArray(
            size: Int(viewModel.settings.arraySize),
            isUniformDistribution: viewModel.settings.isUniformDistribution
        )
    }
}

#Preview("Landscape", traits: .landscapeLeft) {
    ContentView()
}
