# Sorting Visualizer

SwiftUI iOS hobby app that animates 18 sorting algorithms as bars, with optional tones and haptics. No dependencies and no network. It saves its settings on the device, and nothing else. Bundle ID `com.route12b.SortingVisualizerApp`.

## Specs

**`specs/` holds the design decisions, and they are normative.** Where this file and a spec disagree, the spec is right. Each spec is required reading before the work its row names. A changed decision edits the spec that owns it, in a pull request (`specs/conventions.md`).

| spec | what it holds | read it before |
|---|---|---|
| `specs/product-direction.md` | the goal, the two audiences, the recognizable core taken from the original, where the app falls short of that core, credit and licensing | any change to what the app does, looks like or sounds like |
| `specs/sound.md` | the tone and each theme's instrument, what makes a tone, pitch, tones running together | any change to audio |
| `specs/look-and-feel.md` | the polished iOS look, SF Symbols as the icon system, themes, the completion moment, screen space, accessibility | any change to an appearance or a motion |
| `specs/features.md` | each feature and its status, from Step to showcase mode and recorded playback | starting a feature |
| `specs/versioning.md` | how the version and build numbers go up, milestones, and what the `build-N` and `vX.Y.Z` tags mean | bumping a version, planning a release, or changing a lane |
| `specs/the-original.md` | what The Sound of Sorting does, from its page, and what its page doesn't say | any claim about the original, and any feature drawn from it |
| `specs/conventions.md` | the status markers (Ruled, Provisional, Proposed, Required), how a decision changes, where a rule lives | adding or changing a decision |

## Build and test (from the repo root)

```sh
xcodebuild -project SortingVisualizerApp.xcodeproj -scheme SortingVisualizerApp \
  -destination 'platform=iOS Simulator,name=iPhone 17,OS=26.5' test
```

There are no UI tests: the template launch tests checked nothing beyond launching and were removed.

- Pin `OS=` in the destination. Bare `name=iPhone 17` resolved to a non-26 runtime and refused to run tests.
- The app and tests build with **zero warnings**; keep it that way. An incremental build hides warnings in files it doesn't recompile, so check with `clean build-for-testing`.

## Constraints

- **iOS 26.0 minimum** because of Liquid Glass (`.glassEffect`, `GlassEffectContainer`, `.buttonStyle(.glass)`). The pbxproj is authoritative if it and the README ever disagree.
- App target is **iPhone-only, landscape-only**.
- **`PrivacyInfo.xcprivacy` declares why the app uses `UserDefaults`** (CA92.1: only this app reads it). Apple requires a reason for each API on its "required reason" list, so using another one means adding it there.
- The project uses synchronized folders: a new `.swift` file under `SortingVisualizerApp/` is picked up without a pbxproj edit.

## Architecture: a three-stage pipeline

**Folders** (by feature, under `SortingVisualizerApp/`): `App/` (entry point, `ContentView`, the title bar, About), `Algorithms/` (the sorts, their registry and `SortingStep`), `Playback/` (view model, animator, step gate, counts, `SortingBar`), `Sound/` (`AudioManager`, `ToneMixer`, the instruments and their waves, `SoundSetting`), `Finish/` (sparks and fireworks), `Settings/` (what is remembered between launches), `Themes/` (each theme's bar colors and instrument, About's color key, the theme button), `Visualizer/` (bars and their layout, counters, control panel, slim strip), `Core/` (constants, haptics and safe-area insets: only what several folders share).

1. **Algorithms** (`Algorithms/*.swift`): each is an `enum` with a pure generic `static func sort(array:onStep:) async -> [T]` that emits `SortingStep` values (`Algorithms/SortingStep.swift`). No UI imports.
2. **`Playback/SortingAnimator.swift`** turns each step into bar state changes, animations, pauses and tones. Each step takes the current bars and returns new ones (`nil` = stop). Its `pause` parameter defaults to `Task.sleep`; tests pass a recorder to total the pauses without a clock.
3. **`Playback/SortingViewModel.swift`** (`@MainActor`) owns `bars`, the `AudioManager`, and one sorting `Task` that runs the algorithm and then the completion sweep, so `stopSorting()` cancels both. The Pause button calls `pauseSorting()`: the task waits before its next step (the animator's `currentSpeed` closure) until Start resumes it; the speed slider stays enabled during a sort and `changeSpeed(to:)` applies a new speed from the next step. The view model keeps the array the last sort started from: Start or Step after a finished sort replays it, and picking another algorithm (`selectedAlgorithm`'s `didSet`) restores it, so algorithms can be compared on the same input. Each step is counted as it is let through (`admit`), into `counts` (`Playback/OperationCounts.swift`, which holds the counting rules), reset when a sort starts; Randomize calls `stopSorting()` and discards it. Pausing and Step go through `Playback/StepGate.swift`: Step (`stepSorting`) lets one step through a paused sort, or starts a sort held after its first step, and stepping onto the last step plays the completion sweep. The animator passes each step to `currentSpeed`, because Step passes over bookkeeping steps (`.markSorted`, `.completed`: `SortingStep.isBookkeeping`) instead of spending a tap on them. Updates from a cancelled task are dropped, since it still finishes its step. The sweep always runs at top speed, but Pause still holds it. In Rainbow and Neon it throws sparks (`sparkBursts`), then a chord and fireworks play inside the same task, so `isSorting` stays true until they are over. A tap or Pause ends the fireworks early (`endFireworks()`), and the sort still counts as finished. A `Spark`'s place is a function of its age, so nothing is published for each frame. The sweep must check `Task.isCancelled` after every sleep (`try? await Task.sleep` swallows cancellation), because `stopSorting()` can replace `bars` mid-sweep. `ContentView` is the UI: while `isSorting`, which includes the sweep, `SlimStrip` takes the place of `TitleBar` and `ControlPanelLayout`, so the panel only ever shows with no sort running and has no Pause button. `BarLayout` works out where each bar stands and how tall it is. The view model's `settings` (`SavedSettings`) holds every choice the controls make, and each change is saved through its `SettingsStore`. The view model's `theme` picks the instrument; `Theme.barStyle` turns a bar's state and value into its colors, and no other code names a bar color.

`Algorithms/SortingAlgorithmType.swift` is the registry: enum case, display name, description, and the `getSortingFunction` switch.

## The step contract (where the bugs hide)

- `onStep` returning `false` means the sort was cancelled (`stopSorting()`, as Randomize does): the algorithm must return without another call. Check every `onStep` result except the final `.completed`, and have recursive helpers return `false`/`nil` so their callers stop too.
- Emit `.completed` **exactly once**, including on the `n <= 1` early return. It triggers `markAllAsSorted` and the completion sweep.
- **The animator ignores the array passed to the callback** (`{ step, _ in ... }`) and rebuilds the picture from steps alone. Any value write that is not a swap or a move must be reported as `.merge(index, newValue)`, or the bars drift out of sync with the real array.
- `.markSorted(i)` means the bar is in its final place, and each theme shows it (blue in Classic; `specs/look-and-feel.md`). Emit it only once no later step compares, moves or writes that bar, because any of those takes the mark away again. A sort that can't tell until the end marks them all then, or emits none: `.completed` marks every bar.
- `.swap(i, i)` only republishes the bars. It writes no value.
- `.move(from, to)` takes a bar out and puts it back at `to`, and the bars in between slide over (Cube Sort filing a bar into its bucket). Making room is only drawing: the step counts as one access, like `.bucket`.
- `.bucket(index, bucketIndex)` highlights a bar during distribution (radix and bucket sort).
- `.compare(i, j)` highlights and sounds the bars at those positions now. A sort that swaps a bar left as it compares must report the bar's current position, not where it started.
- `.compare(i, i)` leaves the bar highlighted instead of resetting it (QuickSort uses it to mark the pivot). Only a later compare that includes that bar clears it, so use it only when one is guaranteed to follow. An early Cube Sort lit whole chunks this way.

## Adding an algorithm

1. New file in `Algorithms/` following the contract above.
2. `SortingAlgorithmType`: add the case, its `description`, and its `getSortingFunction` mapping. The tests pick up the new case automatically. The picker sorts by name, so the order of cases doesn't matter.
3. Add it to the list in `README.md`. The About page counts the cases itself, so `AboutViewTests` will fail on purpose: update the expected count there.

## Tests

`SortingVisualizerAppTests/SortingAlgorithmTests.swift` runs every `SortingAlgorithmType` case through `getSortingFunction` on seeded inputs (`TestInputs.swift`) and checks the contract above: sorted output, `.completed` once and last, indices in bounds, bars marked sorted only in their final place and left alone afterwards, and steps that replay (swaps, moves and merges only, as `SortingAnimator` draws them) to the returned array. Insertion, Shell, Gnome, Tim and Cube Sort must also keep comparing the bar they are placing. A new enum case is covered automatically. Bogo Sort only gets arrays of 4 or fewer elements.

- A trap inside an algorithm crashes the whole test process, and Xcode blames every test running at that moment. Find the real culprit in the simulator crash report (`~/Library/Logs/DiagnosticReports/SortingVisualizerApp-*.ips`).
- `StopSignalTests` stops each run at every step in turn and checks no call follows.
- **A test's result never depends on how fast the Mac is.** A full run loads the Mac heavily, and a test that needs something to happen within a set time fails there with nothing wrong in the app. So a test never sleeps for a fixed time and never checks how long something took. Where the app would sleep, record the pause instead of waiting through it (`pause`, on the animator and the view model). Where there is nothing to record, wait for a condition with a deadline (`waitUntil`); the deadline is only there to catch a hang, so make it generous. To show a paused or stepped sort holds still, wait for `isHoldingBeforeNextStep`: the sort has asked for its next step and been refused, so nothing can move. To show a stopped sort does nothing more, await its task (`sortingTask`) under the suite's `.timeLimit`.
- `StepGateTests` pin the gate: a granted step lets exactly one step through, and when the sort counts as held. `StepTests` check that Step before a sort starts it and holds after one comparison, that each Step runs one operation and holds, that every tap shows a comparison, swap or write, that stepping to the end plays the sweep and finishes, and that Step does nothing while a sort runs.
- `OperationCountsTests` pin the counting rules. `CountersTests` check that a finished sort's counts equal the counts of every step the algorithm reports, through a pause and resume too, that starting a sort resets them, and that the sort's name joins them when it is given.
- `BarLayoutTests` pin the bars' widths, spacing and heights for the space they have.
- `ReplayInputTests` check that Start and Step after a finished sort replay its input, that picking another algorithm restores it (discarding a paused sort), and that Randomize's new array is what the next sort starts from.
- `BarScaleTests` step Merge, Bucket and both Radix Sorts through an array where they write over the tallest bar before writing it back, and check the bars' scale (`tallestValue`) never moves: a scale taken from the bars on screen would resize every bar. They also check `BarsView` draws to the scale it is handed.
- `LiveSpeedTests` start a sort at the slowest speed, speed it up from inside its first pause, and check that the first step paused at the slow speed and every later one at the fast. The pauses are recorded, not slept: the view model's `pause` goes to the animator. The sweep still sleeps.
- `PauseResumeTests` (Bubble Sort at top speed): a paused sort holds still, a resumed one never compares a bar already marked sorted, Randomize discards it, and a resumed run picks up a new speed.
- `SortingViewModelTests` (top speed, 20 already-sorted bars) cover `stopSorting()` during the completion sweep.
- `SortingAnimatorTests` also check that sound doesn't change how long steps pause (Bogo Sort excluded: its runs are random). They run each algorithm through `runSortingAlgorithm` at zero delay and check every published bars array: no bar added or lost, swaps move bars rather than values, at most 2 bars `.comparing` and 1 `.merging` at once, and at most 2 updates after a cancel. The cancel is made from inside an update, so nothing depends on timing.
- `ToneTests` pin which steps make a sound (`specs/sound.md`: compares, buckets, moves and merges, each at its bar's value) and the pitch of the shortest and tallest bars. The tones are recorded by a subclass of `AudioManager`, not played.
- `ToneMixerTests` measure the mixed samples: overlapping tones all sound, each at its share of the volume; the total never passes the sine's volume; and no two neighboring samples jump further than the highest tone's own wave, because a jump is a click. That covers tones starting, ending, piling up and being switched off. Past `maxTones`, new tones are dropped, never cut off.
- `InstrumentTests` measure each `Instrument` the same way: what its wave is made of, that all three are equally loud (within 1 dB, measured as broadcasters do), that none passes its own volume, and that each starts, ends and is cut off silently. The jump limit covers sine and marimba only: a square wave's edges are too steep to tell from a click. The mixer runs on the audio thread, so a wave that takes long sums is worked out beforehand (`SquareWave`).
- **Tests make no sound.** The simulator plays through the Mac's speakers, and even an audio output starting can click. `AudioManager` starts its engine only with the first tone, so a test with sound off starts none. The app opens with sound on, so **every test that makes a `SortingViewModel` passes it `AudioManager.muted()`** (`MutedAudio.swift`), as does any test that plays tones: the same code, rendering offline instead of to the audio hardware.
- `SoundSettingTests` check the app opens on Medium, that a choice reaches the audio, and that a tone lasts as long as its setting says.
- `AudioManagerTests` check the session category is `.ambient`, that a tone restarts an engine the system stopped, and, on samples rendered offline, that quick tones sound together and that turning sound off fades them out. What those are for (other apps' music keeps playing; sound survives a phone call) only shows on a real device.
- `FinishTests` check how a sort ends in each theme: sparks off every bar, one chord, five bursts, and every way to end them early. With Reduce Motion there are no sparks. **A test that lets a sort finish picks Classic** unless it is about the fireworks, which add over 2 seconds. `SparkTests` pin the sparks' flight and that every burst is on screen and above the bar beneath it, whatever the bars. `ClosingChordTests` measure the chord.
- `BarFlashTests` draw a real bar in a window and read its color: a bar lit again while its last flash still fades is white, not tinted (`BarStyle.whiteness`).
- `BarMotionTests` draw four bars in a window and follow one: a bar that changes color in the same step still slides and grows. A bar's color has its own timing (`Theme.fadeDuration`), and `.geometryGroup()` in `SortingBarView` keeps that off its place and height.
- `RememberedSettingsTests` check that every setting comes back, that a setting this version can't use falls back to its default alone, and the names settings are saved under: renaming a key or a raw value (`Theme`, `SoundSetting`, `SortingAlgorithmType`) loses people's choices. **Tests never touch the app's real settings**: a `SortingViewModel` remembers nothing unless it is given a store, and these tests give it a throwaway one.
- `AboutViewTests` pin the About text built from `AppConstants` and `OperationCounts` to its wording, and what About says each bar color means in each theme.
- `ThemeTests` pin each theme's bar colors, instrument and fades (Classic's are what the app always had), that a theme picked during a sort changes the sound and leaves the sort running, and that the color key covers every `BarState` once.

## Release

fastlane lanes ported from VibeExchange: `fastlane beta` uploads to TestFlight with the next build number and tags the commit `build-N` (no commit); `fastlane release build:N` submits a tested build for review (manual release). Steps, checks and gotchas: `docs/RELEASING.md`. `fastlane tag_release` tags the released version `vX.Y.Z`. Version rules, milestones and tags are in `specs/versioning.md`.
