import SwiftUI
import Combine

@MainActor
final class BrowseViewModel: ObservableObject {
    @Published var featured: [MediaItem] = []
    @Published var categories: [MediaCategory] = []
    @Published var isLoading = false
    @Published var selectedItem: MediaItem?
    @Published var heroIndex = 0

    private var heroTimer: AnyCancellable?
    private let library = MediaLibraryService.shared

    func load() async {
        isLoading = true
        async let featuredResult = library.fetchFeatured()
        async let categoriesResult = library.fetchCategories()
        featured = await featuredResult
        categories = await categoriesResult
        isLoading = false
        startHeroRotation()
    }

    func select(_ item: MediaItem) {
        selectedItem = item
    }

    private func startHeroRotation() {
        heroTimer?.cancel()
        guard !featured.isEmpty else { return }
        heroTimer = Timer.publish(every: 5, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self else { return }
                withAnimation(.easeInOut(duration: 0.8)) {
                    self.heroIndex = (self.heroIndex + 1) % self.featured.count
                }
            }
    }
}
