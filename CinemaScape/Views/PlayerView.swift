import SwiftUI
import AVKit

struct PlayerView: View {
    let item: MediaItem
    @Environment(\.dismiss) private var dismiss

    private let player: AVPlayer = {
        // In production, supply a real HLS/MP4 URL.
        // Using Apple's sample stream for demo purposes.
        let url = URL(string: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4")!
        return AVPlayer(url: url)
    }()

    var body: some View {
        VideoPlayer(player: player) {
            VStack {
                HStack {
                    Button(action: { dismiss() }) {
                        Label("Back", systemImage: "chevron.left")
                            .padding(12)
                            .background(.ultraThinMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    Spacer()
                    VStack(alignment: .trailing) {
                        Text(item.title)
                            .font(.headline)
                        Text(item.genre.rawValue)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(40)
                Spacer()
            }
        }
        .ignoresSafeArea()
        .onAppear { player.play() }
        .onDisappear { player.pause() }
        .onExitCommand { dismiss() }
    }
}
