# Sorting Visualizer

SwiftUI iOS hobby app that animates 12 sorting algorithms as bars, with optional tones and haptics. No dependencies, no persistence, no network. Bundle ID `com.route12b.SortingVisualizerApp`.

## Build and test (from the repo root)

```sh
# Unit tests only (fast)
xcodebuild -project SortingVisualizerApp/SortingVisualizerApp.xcodeproj -scheme SortingVisualizerApp \
  -destination 'platform=iOS Simulator,name=iPhone 17,OS=26.5' test -only-testing:SortingVisualizerAppTests

# Full suite: same command without -only-testing (UI launch tests add ~3 min)
```

- Pin `OS=` in the destination. Bare `name=iPhone 17` resolved to a non-26 runtime and refused to run tests.
- Builds with warnings that are errors in Swift 6: inout `bars` captured in `MainActor.run` (`SortingAnimator.swift`) and a weak/strong `self` capture (`SortingViewModel.swift`). Stay in Swift 5 language mode unless you fix those first.

## Constraints

- **iOS 26.0 minimum** because of Liquid Glass (`.glassEffect`, `GlassEffectContainer`, `.buttonStyle(.glass)`). The pbxproj is authoritative if it and the README ever disagree.
- App target is **iPhone-only, landscape-only**.
- The project uses synchronized folders: a new `.swift` file under `SortingVisualizerApp/SortingVisualizerApp/` is picked up without a pbxproj edit.

## Architecture: a three-stage pipeline

1. **Algorithms** (`SortingAlgorithms/*.swift`): each is an `enum` with a pure generic `static func sort(array:onStep:) async -> [T]` that emits `SortingStep` values (`Models/SortingStep.swift`). No UI imports.
2. **`Utils/SortingAnimator.swift`** turns each step into bar state changes, animations, delays, and tones.
3. **`ViewModels/SortingViewModel.swift`** owns `bars`, the `AudioManager`, and one sorting `Task` that runs the algorithm and then the completion sweep, so `stopSorting()` cancels both. The sweep must check `Task.isCancelled` after every sleep (`try? await Task.sleep` swallows cancellation), because Stop can replace `bars` mid-sweep. `ContentView` / `ControlPanelLayout` are the UI.

`SortingAlgorithmType.swift` is the registry: enum case, display name, description, and the `getSortingFunction` switch.

## The step contract (where the bugs hide)

- `onStep` returning `false` means Stop was tapped: the algorithm must return without another call. Check every `onStep` result except the final `.completed`, and have recursive helpers return `false`/`nil` so their callers stop too.
- Emit `.completed` **exactly once**, including on the `n <= 1` early return. It triggers `markAllAsSorted` and the completion sweep.
- **The animator ignores the array passed to the callback** (`{ step, _ in ... }`) and rebuilds the picture from steps alone. Any value write that is not a swap must be reported as `.merge(index, newValue)`, or the bars drift out of sync with the real array.
- `.swap(i, i)` only republishes the bars and plays a tone. It writes no value.
- `.bucket(index, bucketIndex)` highlights a bar during distribution (radix, bucket, time sort).
- `.compare(i, i)` leaves the bar highlighted instead of resetting it (QuickSort uses it to mark the pivot). Only a later compare that includes that bar clears it, so use it only when one is guaranteed to follow. Cube Sort once lit whole chunks this way.

## Adding an algorithm

1. New file in `SortingAlgorithms/` following the contract above.
2. `SortingAlgorithmType`: add the case, its `description`, and its `getSortingFunction` mapping. The tests pick up the new case automatically. The picker sorts by name, so the order of cases doesn't matter.
3. Update the hardcoded count "12 different sorting algorithms" in `Views/AboutView.swift`, and the list in `README.md`.

## Tests

`SortingVisualizerAppTests/SortingAlgorithmTests.swift` runs every `SortingAlgorithmType` case through `getSortingFunction` on seeded inputs (`TestInputs.swift`) and checks the contract above: sorted output, `.completed` once and last, indices in bounds, and steps that replay (swaps and merges only, as `SortingAnimator` draws them) to the returned array. A new enum case is covered automatically. Bogo Sort only gets arrays of 4 or fewer elements.

- A trap inside an algorithm crashes the whole test process, and Xcode blames every test running at that moment. Find the real culprit in the simulator crash report (`~/Library/Logs/DiagnosticReports/SortingVisualizerApp-*.ips`).
- `StopSignalTests` stops each run at every step in turn and checks no call follows.
- `SortingViewModelTests` are timing-based (top speed, 20 already-sorted bars, about 1 s each) and cover Stop during the completion sweep.
- `SortingAnimatorTests` run each algorithm through `runSortingAlgorithm` at zero delay and check every published bars array: no bar added or lost, swaps move bars rather than values, at most 2 bars `.comparing` and 1 `.merging` at once, and at most 2 updates after a cancel. The cancel is made from inside an update, so nothing depends on timing.

## Release

No release automation in the repo, so releases go through Xcode. Build-number bumps are their own commits ("bump build"). This app is not wired to the fastlane / App Store Connect API key setup that BaseConverter and VibeExchange use.
