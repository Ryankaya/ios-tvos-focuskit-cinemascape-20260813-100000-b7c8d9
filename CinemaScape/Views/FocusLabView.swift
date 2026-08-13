import SwiftUI

// FocusLabView is the educational showcase of tvOS UIFocusSystem APIs.
// It demonstrates @FocusState, .focusable(), .focusSection(), onMoveCommand,
// onPlayPauseCommand, and onExitCommand in interactive demos.
struct FocusLabView: View {
    @StateObject private var vm = FocusLabViewModel()

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            // Left sidebar: demo picker
            sidebarPanel
                .frame(width: 380)
                .focusSection()

            Divider()

            // Right: active demo
            demoPanel
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .focusSection()
        }
        .ignoresSafeArea(.container, edges: .bottom)
    }

    // MARK: - Sidebar

    private var sidebarPanel: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Focus Lab")
                .font(.largeTitle.weight(.heavy))
                .padding(40)

            Text("tvOS UIFocusSystem Demos")
                .font(.callout)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 40)
                .padding(.bottom, 24)

            Divider().padding(.horizontal, 40)

            ForEach(FocusDemoMode.allCases) { mode in
                ModeRow(mode: mode, isSelected: vm.mode == mode) {
                    vm.mode = mode
                }
            }

            Spacer()

            VStack(alignment: .leading, spacing: 8) {
                Text("Last Remote Input")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Text(vm.lastCommand)
                    .font(.callout)
                    .foregroundStyle(.primary)
                    .lineLimit(1)
            }
            .padding(40)
        }
    }

    // MARK: - Demo Panel

    @ViewBuilder
    private var demoPanel: some View {
        switch vm.mode {
        case .cardGrid:   cardGridDemo
        case .focusGuide: focusGuideDemo
        case .focusAnimation: focusAnimationDemo
        case .remoteInput: remoteInputDemo
        }
    }

    // MARK: - Demo 1: Card Grid with @FocusState

    private var cardGridDemo: some View {
        VStack(alignment: .leading, spacing: 32) {
            demoHeader(
                title: "Card Grid + @FocusState",
                description: vm.mode.description
            )

            Text(vm.focusedCardIndex.map { "Focused: Card #\($0 + 1)" } ?? "No card focused")
                .font(.callout)
                .foregroundStyle(.secondary)

            LazyVGrid(
                columns: Array(repeating: GridItem(.fixed(260)), count: 4),
                spacing: 24
            ) {
                ForEach(0..<8, id: \.self) { i in
                    FocusableCard(index: i, focusedIndex: $vm.focusedCardIndex)
                }
            }

            Spacer()
        }
        .padding(60)
    }

    // MARK: - Demo 2: Focus Guide

    private var focusGuideDemo: some View {
        VStack(alignment: .leading, spacing: 32) {
            demoHeader(
                title: "Focus Guide / Section",
                description: vm.mode.description
            )

            HStack(alignment: .top, spacing: 40) {
                // Left group
                VStack(spacing: 16) {
                    Text("Left Section")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                    ForEach(0..<3) { i in
                        FocusSectionButton(label: "Left \(i + 1)", color: .blue)
                    }
                }
                .focusSection()
                .padding(24)
                .background(.blue.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 16))

                // Gap — focus guide would redirect here
                VStack {
                    Image(systemName: "arrow.right.and.line.vertical.and.arrow.left")
                        .font(.title)
                        .foregroundStyle(.secondary)
                    Text("Focus\nSection\nGap")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(width: 80)
                .padding(.top, 60)

                // Right group
                VStack(spacing: 16) {
                    Text("Right Section")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                    ForEach(0..<3) { i in
                        FocusSectionButton(label: "Right \(i + 1)", color: .purple)
                    }
                }
                .focusSection()
                .padding(24)
                .background(.purple.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }

            VStack(alignment: .leading, spacing: 8) {
                Label("How it works", systemImage: "info.circle")
                    .font(.callout.weight(.semibold))
                Text(".focusSection() marks each group so the Siri Remote can jump between them. Without it, directional navigation would skip over the empty gap and get stuck.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(20)
            .background(.secondary.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            Spacer()
        }
        .padding(60)
    }

    // MARK: - Demo 3: Focus Animations

    private var focusAnimationDemo: some View {
        VStack(alignment: .leading, spacing: 32) {
            demoHeader(
                title: "Focus Animations",
                description: vm.mode.description
            )

            HStack(spacing: 32) {
                ForEach(AnimationStyle.allCases) { style in
                    AnimatedFocusCard(style: style)
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Label("Implementation note", systemImage: "swift")
                    .font(.callout.weight(.semibold))
                Text("Each card uses @FocusState + .onChange(of:) to trigger scale, glow, border, and shadow animations. The spring animation parameters match Apple's native tvOS UI response curve.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(20)
            .background(.secondary.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            Spacer()
        }
        .padding(60)
    }

    // MARK: - Demo 4: Remote Input

    private var remoteInputDemo: some View {
        VStack(alignment: .leading, spacing: 32) {
            demoHeader(
                title: "Siri Remote Input",
                description: vm.mode.description
            )

            HStack(alignment: .top, spacing: 40) {
                // Command log
                VStack(alignment: .leading, spacing: 12) {
                    Text("Command Log")
                        .font(.headline)
                        .foregroundStyle(.secondary)

                    if vm.commandLog.isEmpty {
                        Text("Press Siri Remote buttons to see events here")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    } else {
                        ScrollView {
                            VStack(alignment: .leading, spacing: 6) {
                                ForEach(vm.commandLog, id: \.self) { entry in
                                    Text(entry)
                                        .font(.system(.caption, design: .monospaced))
                                        .foregroundStyle(.primary)
                                }
                            }
                        }
                        .frame(height: 280)
                    }
                }
                .frame(width: 380)
                .padding(20)
                .background(.secondary.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 12))

                // Interactive capture zone
                RemoteInputCaptureView(onCommand: vm.logCommand)
            }

            Spacer()
        }
        .padding(60)
    }

    // MARK: - Shared Components

    private func demoHeader(title: String, description: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.title.weight(.bold))
            Text(description)
                .font(.callout)
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - Supporting Views

struct ModeRow: View {
    let mode: FocusDemoMode
    let isSelected: Bool
    let action: () -> Void
    @FocusState private var isFocused: Bool

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: mode.systemImage)
                    .frame(width: 28)
                Text(mode.rawValue)
                    .font(.callout)
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 40)
            .padding(.vertical, 16)
            .background(isSelected ? Color.accentColor.opacity(0.15) : Color.clear)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .focused($isFocused)
        .scaleEffect(isFocused ? 1.02 : 1.0)
        .animation(.spring(response: 0.25, dampingFraction: 0.7), value: isFocused)
    }
}

struct FocusableCard: View {
    let index: Int
    @Binding var focusedIndex: Int?
    @FocusState private var isFocused: Bool

    private let colors: [Color] = [.blue, .purple, .pink, .orange, .green, .teal, .indigo, .red]

    var body: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(colors[index % colors.count].gradient)
            .frame(height: 140)
            .overlay(
                VStack(spacing: 8) {
                    Image(systemName: isFocused ? "star.fill" : "circle")
                        .font(.title2)
                        .foregroundStyle(.white)
                    Text("Card \(index + 1)")
                        .font(.callout.weight(.semibold))
                        .foregroundStyle(.white)
                }
            )
            .scaleEffect(isFocused ? 1.10 : 1.0)
            .shadow(color: colors[index % colors.count].opacity(isFocused ? 0.8 : 0), radius: isFocused ? 20 : 0)
            .animation(.spring(response: 0.28, dampingFraction: 0.68), value: isFocused)
            .focusable()
            .focused($isFocused)
            .onChange(of: isFocused) { focused in
                if focused { focusedIndex = index }
            }
    }
}

struct FocusSectionButton: View {
    let label: String
    let color: Color
    @FocusState private var isFocused: Bool

    var body: some View {
        Button(label) {}
            .font(.callout.weight(.semibold))
            .padding(.horizontal, 32)
            .padding(.vertical, 14)
            .background(isFocused ? color : color.opacity(0.2))
            .foregroundStyle(isFocused ? .white : color)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .scaleEffect(isFocused ? 1.06 : 1.0)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: isFocused)
            .focused($isFocused)
    }
}

enum AnimationStyle: String, CaseIterable, Identifiable {
    case scale = "Scale"
    case glow = "Glow"
    case border = "Border"
    case morph = "Morph"

    var id: String { rawValue }
    var accentColor: Color {
        switch self {
        case .scale: return .blue
        case .glow: return .purple
        case .border: return .orange
        case .morph: return .green
        }
    }
}

struct AnimatedFocusCard: View {
    let style: AnimationStyle
    @FocusState private var isFocused: Bool

    var body: some View {
        Button(style.rawValue) {}
            .font(.title3.weight(.bold))
            .frame(width: 220, height: 160)
            .background(background)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .overlay(border)
            .shadow(color: style.accentColor.opacity(isFocused ? glowOpacity : 0), radius: isFocused ? glowRadius : 0)
            .scaleEffect(isFocused ? scaleFactor : 1.0)
            .animation(.spring(response: 0.28, dampingFraction: 0.68), value: isFocused)
            .focused($isFocused)
    }

    @ViewBuilder
    private var background: some View {
        switch style {
        case .scale:
            style.accentColor.opacity(isFocused ? 1.0 : 0.3)
        case .glow:
            style.accentColor.opacity(0.3)
        case .border:
            Color.clear
        case .morph:
            style.accentColor.opacity(isFocused ? 0.9 : 0.15)
        }
    }

    @ViewBuilder
    private var border: some View {
        switch style {
        case .border:
            RoundedRectangle(cornerRadius: cornerRadius)
                .strokeBorder(style.accentColor, lineWidth: isFocused ? 4 : 1)
        default:
            EmptyView()
        }
    }

    private var scaleFactor: CGFloat {
        switch style {
        case .scale: return 1.15
        default: return 1.06
        }
    }

    private var cornerRadius: CGFloat {
        style == .morph && isFocused ? 40 : 12
    }

    private var glowOpacity: Double { style == .glow ? 0.9 : 0.4 }
    private var glowRadius: CGFloat { style == .glow ? 30 : 12 }
}

struct RemoteInputCaptureView: View {
    let onCommand: (String) -> Void
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(spacing: 20) {
            Text(isFocused ? "CAPTURING INPUT" : "Select to capture")
                .font(.headline)
                .foregroundStyle(isFocused ? .green : .secondary)

            Image(systemName: isFocused ? "appletv.remote.gen4.fill" : "appletv.remote.gen4")
                .font(.system(size: 60))
                .foregroundStyle(isFocused ? .green : .secondary)
                .scaleEffect(isFocused ? 1.1 : 1.0)
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isFocused)

            Text("Click to focus, then use\nSiri Remote buttons")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(width: 260, height: 320)
        .background(.secondary.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(isFocused ? Color.green : Color.clear, lineWidth: 3)
        )
        .focusable()
        .focused($isFocused)
        .onMoveCommand { dir in
            let dirName: String
            switch dir {
            case .up: dirName = "↑ Up"
            case .down: dirName = "↓ Down"
            case .left: dirName = "← Left"
            case .right: dirName = "→ Right"
            @unknown default: dirName = "Unknown"
            }
            onCommand("Move: \(dirName)")
        }
        .onPlayPauseCommand {
            onCommand("Play/Pause button")
        }
        .onExitCommand {
            onCommand("Exit/Menu button")
        }
    }
}
