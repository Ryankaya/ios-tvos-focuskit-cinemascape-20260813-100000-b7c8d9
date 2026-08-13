import SwiftUI
import Combine

@MainActor
final class SearchViewModel: ObservableObject {
    @Published var query = ""
    @Published var results: [MediaItem] = []
    @Published var isSearching = false
    @Published var selectedItem: MediaItem?

    private var cancellable: AnyCancellable?
    private let library = MediaLibraryService.shared

    init() {
        cancellable = $query
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
            .removeDuplicates()
            .sink { [weak self] text in
                guard let self = self else { return }
                Task { await self.performSearch(text) }
            }
    }

    private func performSearch(_ text: String) async {
        isSearching = true
        results = await library.search(query: text)
        isSearching = false
    }

    func select(_ item: MediaItem) {
        selectedItem = item
    }
}
