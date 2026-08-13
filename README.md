# CinemaScape — tvOS UIFocusSystem Showcase

A production-quality **tvOS** SwiftUI app demonstrating Apple TV's `UIFocusSystem`, `@FocusState`, `.focusSection()`, remote input handling, and AVKit video playback — built with strict MVVM architecture.

## Feature Highlights

### UIFocusSystem (tvOS-exclusive)
- **`@FocusState`** property wrapper: tracks which UI element has focus with type-safe binding, enabling focus-driven animations on every card and button.
- **`.focusable()`** modifier: marks non-interactive views as focus participants so the Siri Remote D-pad can navigate them.
- **`.focusSection()`**: groups related UI elements into discrete focus regions. Without it, the remote's directional movement can skip over layout gaps — the Focus Lab demo shows this live.
- **`onMoveCommand { direction in }`**: captures Siri Remote swipe/D-pad events (up / down / left / right) for custom handling.
- **`onPlayPauseCommand { }`**: responds to the Play/Pause button.
- **`onExitCommand { }`**: intercepts the Menu/Back button before navigation pops the stack.

### Media Browser
- **Hero banner** with `TabView(.page)` auto-rotation using Combine `Timer.publish`.
- Horizontal **genre category rows** built with `LazyHStack` + `ScrollView`.
- **MediaCardView**: custom `Canvas`-rendered artwork (procedural gradients) with `@FocusState` scale + glow spring animation.
- **DetailView**: full-page layout with `NavigationStack` + `navigationDestination(for:)` for related-item drill-down.

### AVKit Video Playback
- `VideoPlayer` wrapping `AVPlayer` with a custom overlay for title and back navigation.
- `onAppear`/`onDisappear` lifecycle management for play/pause.
- `onExitCommand` dismisses the player cleanly from the Siri Remote Menu button.

### Focus Lab (Interactive Demo)
Four interactive demos that teach the Focus Engine in action:
1. **Card Grid** — 8 focusable cards demonstrating `@FocusState` tracking and spring animations.
2. **Focus Guide / Section** — Shows how `.focusSection()` bridges gaps between UI regions.
3. **Focus Animations** — Four animation styles (scale, glow, border morph) all driven by `isFocused` state.
4. **Remote Input** — Live capture of `onMoveCommand`, `onPlayPauseCommand`, `onExitCommand` with a scrolling command log.

## Architecture

Strict **MVVM** throughout:

| Layer | Role |
|-------|------|
| `Models/` | Value types (`MediaItem`, `MediaGenre`, `MediaCategory`) — `Codable`, `Identifiable` |
| `Services/` | `MediaLibraryService` — `actor`-isolated async data provider |
| `ViewModels/` | `@MainActor ObservableObject` classes with `@Published` state |
| `Views/` | SwiftUI views — zero business logic, rendering only |

## Apple Documentation

- [UIFocusSystem — UIKit Focus Engine](https://developer.apple.com/documentation/uikit/focus-based_navigation/adding_focus-based_navigation_to_your_tvos_app)
- [SwiftUI Focus on tvOS — @FocusState & focusSection](https://developer.apple.com/documentation/swiftui/focus-state)
- [AVKit — VideoPlayer on tvOS](https://developer.apple.com/documentation/avkit/videoplayer)
- [onMoveCommand(perform:) — Siri Remote D-pad](https://developer.apple.com/documentation/swiftui/view/onmovecommand(perform:))
- [onPlayPauseCommand(perform:)](https://developer.apple.com/documentation/swiftui/view/onplaypausecommand(perform:))

## Requirements

- Xcode 15+
- tvOS 16.0+ Simulator (or Apple TV device)
- Swift 5.9

## Getting Started

```bash
xcodegen generate      # regenerate project if needed
open CinemaScape.xcodeproj
# Select Apple TV Simulator and Run
```

## Project Structure

```
CinemaScape/
├── App/                      # SwiftUI @main entry point
├── Models/                   # MediaItem, MediaGenre, MediaCategory
├── Services/                 # MediaLibraryService (actor)
├── ViewModels/               # BrowseViewModel, DetailViewModel, SearchViewModel, FocusLabViewModel
└── Views/
    ├── BrowseView.swift       # Hero banner + category rows
    ├── DetailView.swift       # Full-page detail with related items
    ├── FocusLabView.swift     # Interactive focus engine demos
    ├── MediaCardView.swift    # Reusable card with @FocusState animation
    ├── PlayerView.swift       # AVKit VideoPlayer wrapper
    └── SearchView.swift       # Split search panel with genre shortcuts
```
