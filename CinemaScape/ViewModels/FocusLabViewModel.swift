import SwiftUI
import Combine

enum FocusDemoMode: String, CaseIterable, Identifiable {
    case cardGrid = "Card Grid"
    case focusGuide = "Focus Guide"
    case focusAnimation = "Focus Animation"
    case remoteInput = "Remote Input"

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .cardGrid: return "square.grid.3x3.fill"
        case .focusGuide: return "arrow.up.arrow.down"
        case .focusAnimation: return "sparkles"
        case .remoteInput: return "appletv.remote.gen4.fill"
        }
    }

    var description: String {
        switch self {
        case .cardGrid:
            return "Every card is focusable via .focusable() + @FocusState. The Siri Remote D-pad moves focus between cards naturally."
        case .focusGuide:
            return "UIFocusGuide redirects focus movement across gaps. Without it, the remote would skip over empty areas."
        case .focusAnimation:
            return ".onFocusChange() triggers scale, glow, and shadow animations, matching tvOS system UI feel."
        case .remoteInput:
            return "onMoveCommand, onPlayPauseCommand, and onExitCommand handle Siri Remote button presses."
        }
    }
}

@MainActor
final class FocusLabViewModel: ObservableObject {
    @Published var mode: FocusDemoMode = .cardGrid
    @Published var lastCommand: String = "None"
    @Published var commandLog: [String] = []
    @Published var focusedCardIndex: Int? = nil
    @Published var isPulsing = false

    func logCommand(_ cmd: String) {
        let entry = "[\(timestamp())] \(cmd)"
        commandLog.insert(entry, at: 0)
        if commandLog.count > 20 { commandLog.removeLast() }
        lastCommand = cmd
    }

    private func timestamp() -> String {
        let f = DateFormatter()
        f.dateFormat = "HH:mm:ss"
        return f.string(from: Date())
    }
}
