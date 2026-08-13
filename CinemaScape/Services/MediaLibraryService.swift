import Foundation

actor MediaLibraryService {
    static let shared = MediaLibraryService()

    private let catalog: [MediaItem] = MediaLibraryService.generateCatalog()

    func fetchFeatured() async -> [MediaItem] {
        Array(catalog.prefix(6))
    }

    func fetchCategories() async -> [MediaCategory] {
        var categories: [MediaCategory] = [
            MediaCategory(
                id: UUID(),
                title: "Continue Watching",
                genre: nil,
                items: Array(catalog.shuffled().prefix(8))
            )
        ]
        for genre in MediaGenre.allCases {
            let items = catalog.filter { $0.genre == genre }
            if !items.isEmpty {
                categories.append(MediaCategory(
                    id: UUID(),
                    title: genre.rawValue,
                    genre: genre,
                    items: items
                ))
            }
        }
        return categories
    }

    func search(query: String) async -> [MediaItem] {
        guard !query.isEmpty else { return [] }
        let q = query.lowercased()
        return catalog.filter {
            $0.title.lowercased().contains(q) ||
            $0.synopsis.lowercased().contains(q) ||
            $0.genre.rawValue.lowercased().contains(q)
        }
    }

    func fetchItem(id: UUID) async -> MediaItem? {
        catalog.first { $0.id == id }
    }

    private static func generateCatalog() -> [MediaItem] {
        let titles: [(String, MediaGenre, String)] = [
            ("Neon Horizons", .sciFi, "A crew of explorers ventures beyond the known galaxy seeking the origin of a cosmic signal."),
            ("The Last Sonata", .drama, "A legendary pianist faces their final concert amid personal revelations that change everything."),
            ("Thunder Protocol", .action, "Elite operatives race against time to prevent a global communications blackout."),
            ("Silver Lining", .comedy, "A mismatched group of strangers stranded at an airport discover unexpected bonds."),
            ("Crimson Cipher", .thriller, "A retired cryptographer is pulled back into the shadows by an unsolvable code."),
            ("Voices of Eternity", .documentary, "Inside the world's most remote communities, language itself becomes the bridge."),
            ("Starfall Dreams", .animation, "Young Lyra embarks on a journey through a world where stars are living creatures."),
            ("The Iron Veil", .fantasy, "An ancient kingdom hidden beneath a mountain awakens as a young mage breaks the iron seal."),
            ("Quantum Drift", .sciFi, "When time begins fragmenting, one physicist must choose which timeline survives."),
            ("Echoes of August", .drama, "A summer at a family estate uncovers decades of buried truths and hidden love."),
            ("Breakpoint", .action, "A climber stranded at altitude must outwit mercenaries guarding a stolen encryption key."),
            ("The Great Blunder", .comedy, "A hapless inventor accidentally triggers city-wide chaos with his 'revolutionary' machine."),
            ("Midnight Signal", .thriller, "A radio operator picks up a distress call that was transmitted thirty years ago."),
            ("Deep Blue Memory", .documentary, "Marine scientists discover an intelligence beneath the ocean unlike anything known to science."),
            ("Circuit Bloom", .animation, "In a neon-lit megacity, a robot child searches for the meaning of emotion."),
            ("The Warden's Gate", .fantasy, "Three siblings inherit a gatehouse between worlds—and the responsibility that comes with it."),
            ("Axion Rising", .sciFi, "Earth's first AI president must navigate an interstellar treaty that could end humanity."),
            ("Still Water", .drama, "A coastal village mourns its losses while a young archivist uncovers a hidden history."),
            ("Zero Hour", .action, "With thirty minutes until detonation, a lone agent races through an evacuated city."),
            ("Table for Ten", .comedy, "Ten strangers booked at the same restaurant table spend an unforgettable evening together."),
            ("The Glasswork Files", .thriller, "A forensic archivist finds evidence that a closed case was never really solved."),
            ("Roots and Wings", .documentary, "The extraordinary migration of five species photographed across a full calendar year."),
            ("Paper Sky", .animation, "A child's origami creation comes to life and guides a lost bird home across the city."),
            ("Crown of Ash", .fantasy, "A war-scarred knight discovers she carries the last bloodline of a divine covenant."),
        ]

        return titles.enumerated().map { index, entry in
            MediaItem(
                id: UUID(),
                title: entry.0,
                synopsis: entry.2,
                year: 2020 + (index % 5),
                duration: 80 + (index * 7) % 60,
                genre: entry.1,
                rating: 6.5 + Double(index % 35) / 10.0,
                colorSeed: index,
                streamURL: nil
            )
        }
    }
}
