import SwiftUI

@MainActor
final class DetailViewModel: ObservableObject {
    @Published var item: MediaItem
    @Published var related: [MediaItem] = []
    @Published var isPlaybackActive = false

    private let library = MediaLibraryService.shared

    init(item: MediaItem) {
        self.item = item
    }

    func load() async {
        let categories = await library.fetchCategories()
        let sameGenre = categories
            .filter { $0.genre == item.genre }
            .flatMap { $0.items }
            .filter { $0.id != item.id }
        related = Array(sameGenre.prefix(8))
    }

    func startPlayback() {
        isPlaybackActive = true
    }
}
