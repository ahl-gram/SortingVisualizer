import SwiftUI

struct ControlPanelLayout: View {
    @Binding var arraySize: Double
    @Binding var animationSpeed: Double
    @Binding var sound: SoundSetting
    @Binding var isUniformDistribution: Bool
    @Binding var selectedAlgorithm: SortingAlgorithmType
    var onRandomize: () -> Void
    var onStartSorting: () -> Void
    var onPauseSorting: () -> Void
    var onStepSorting: () -> Void
    var isSorting: Bool
    var isPaused: Bool
    
    private func hapticRandomize() {
        HapticManager.shared.mediumImpact()
        onRandomize()
    }
    
    private func hapticStartSorting() {
        HapticManager.shared.mediumImpact()
        onStartSorting()
    }
    
    private func hapticPauseSorting() {
        HapticManager.shared.mediumImpact()
        onPauseSorting()
    }

    private func hapticStepSorting() {
        HapticManager.shared.buttonTap()
        onStepSorting()
    }
    
    var body: some View {
        GeometryReader { geometry in
          GlassEffectContainer(spacing: 20.0) {
            VStack(spacing: 5) {
                HStack(alignment: .top, spacing: 10) {
                    // Left column - algorithm picker, description, and buttons
                    VStack(alignment: .leading) {
                        // Algorithm Picker - Dropdown style
                        HStack {
                            Text("Algorithm:")
                                .opacity(isSorting ? 0.5 : 1)
                            Spacer()
                            
                            // Create a custom picker display to show selected algorithm in blue
                            Menu {
                                ForEach(SortingAlgorithmType.allCases.sorted(by: { $0.rawValue < $1.rawValue })) { algorithm in
                                    Button(action: {
                                        selectedAlgorithm = algorithm
                                        HapticManager.shared.buttonTap()
                                    }) {
                                        Text(algorithm.rawValue)
                                        if selectedAlgorithm == algorithm {
                                            Spacer()
                                            Image(systemName: "checkmark")
                                        }
                                    }
                                }
                            } label: {
                                HStack {
                                    Text(selectedAlgorithm.rawValue)
                                        .foregroundColor(.blue)
                                    Spacer()
                                    Image(systemName: "chevron.down")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                                .frame(width: 180)
                                .padding(.vertical, 3)
                                .padding(.horizontal, 8)
                                .glassEffect(.regular.interactive(), in: .rect(cornerRadius: AppConstants.UI.cornerRadius))
                            }
                            // The menu opens upward, and iOS would flip it to Z to A
                            .menuOrder(.fixed)
                            .disabled(isSorting)
                            .opacity(isSorting ? 0.5 : 1)
                            .accessibilityLabel("Algorithm Selector")
                        }
                        .padding(.bottom, 2)
                        
                        // Algorithm Description
                        ScrollView {
                            Text(selectedAlgorithm.description)
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                                .padding(.bottom, 3)
                                .accessibilityLabel("Algorithm Description")
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .frame(maxHeight: .infinity)
                        .accessibilityLabel("Scrollable Algorithm Description")
                        
                        // Randomize, Step and Start/Pause Buttons
                        HStack(spacing: 10) {
                            // Randomize Button
                            Button(action: hapticRandomize) {
                                Text("Randomize")
                                    .padding(.vertical, 8)
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(DimmingGlassButtonStyle())
                            .disabled(isSorting)
                            .accessibilityLabel("Randomize Button")

                            Button(action: hapticStepSorting) {
                                Text("Step")
                                    .padding(.vertical, 8)
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(DimmingGlassButtonStyle())
                            .disabled(isSorting)
                            .accessibilityLabel("Step Button")

                            // Start/Pause Sorting Button
                            if isSorting {
                                Button(action: hapticPauseSorting) {
                                    Text("Pause")
                                        .padding(.vertical, 8)
                                        .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(.glass)
                                .tint(.red)
                                .accessibilityLabel("Pause Button")
                            } else {
                                Button(action: hapticStartSorting) {
                                    Text(isPaused ? "Resume" : "Start")
                                        .padding(.vertical, 8)
                                        .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(.glassProminent)
                                .accessibilityLabel(isPaused ? "Resume Button" : "Start Button")
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                    
                    // Right column - sliders and audio toggle
                    VStack(alignment: .leading) {
                        // Array Size Slider
                        HStack {
                            Image(systemName: "chart.bar.fill")
                                .frame(width: 28)
                                .accessibilityHidden(true)
                                .opacity(isSorting ? 0.5 : 1)
                            Slider(value: $arraySize, in: AppConstants.BarGeneration.arraySizeRange, step: 1)
                                .accessibilityLabel("Array Size Slider")
                                .disabled(isSorting)
                                .opacity(isSorting ? 0.5 : 1)
                            Text("\(Int(arraySize))")
                                .frame(width: 40, alignment: .trailing)
                                .opacity(isSorting ? 0.5 : 1)
                        }
                        .padding(.bottom, geometry.size.height/16)
                        
                        // Animation Speed Slider
                        HStack {
                            Image(systemName: "hare.fill")
                                .frame(width: 28)
                                .accessibilityHidden(true)
                            Slider(value: $animationSpeed, in: AppConstants.Animation.minAnimationSpeed...AppConstants.Animation.maxAnimationSpeed, step: 1)
                                .accessibilityLabel("Animation Speed Slider")
                            Text("\(Int(animationSpeed))x")
                                .frame(width: 40, alignment: .trailing)
                        }
                        .padding(.bottom, geometry.size.height/16)
                        
                        // Sound: off, or how long each tone lasts
                        HStack {
                            Image(systemName: "speaker.wave.2.fill")
                                .frame(width: 28)
                                .accessibilityHidden(true)
                            Picker("Sound", selection: $sound) {
                                ForEach(SoundSetting.allCases) { setting in
                                    Text(setting.rawValue).tag(setting)
                                }
                            }
                            .pickerStyle(.segmented)
                            .accessibilityLabel("Sound")
                        }
                        .padding(.bottom, geometry.size.height/16)

                        // Distribution Toggle
                        Toggle(isOn: $isUniformDistribution) {
                            Text("Uniform Distribution")
                                .padding(.trailing, 15)
                                .opacity(isSorting ? 0.5 : 1)
                        }
                        .disabled(isSorting)
                        .accessibilityLabel("Distribution Toggle")
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(.vertical, 6)
            .padding(.horizontal, 8)
            .glassEffect(.regular, in: .rect(cornerRadius: 10))
            .frame(width: geometry.size.width, height: geometry.size.height)
          }
        }
    }
}

// Preview wrapper
struct ControlPanelPreviewWrapper: View {
    @State private var arraySize: Double = AppConstants.DefaultValues.arraySize
    @State private var animationSpeed: Double = AppConstants.DefaultValues.animationSpeed
    @State private var isUniformDistribution: Bool = AppConstants.DefaultValues.isUniformDistribution
    @State private var sound: SoundSetting = AppConstants.DefaultValues.sound
    @State private var selectedAlgorithm: SortingAlgorithmType = .bubble
    var width: CGFloat
    var height: CGFloat

    var body: some View {
        ControlPanelLayout(
            arraySize: $arraySize,
            animationSpeed: $animationSpeed,
            sound: $sound,
            isUniformDistribution: $isUniformDistribution,
            selectedAlgorithm: $selectedAlgorithm,
            onRandomize: {},
            onStartSorting: {},
            onPauseSorting: {},
            onStepSorting: {},
            isSorting: false,
            isPaused: false
        )
        .frame(width: width, height: height)
        .padding()
    }
}

#Preview("Landscape") {
    ControlPanelPreviewWrapper(width: 700, height: 200)
}
