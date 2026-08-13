import Foundation

struct MediaItem: Identifiable, Codable, Hashable {
    let id: UUID
    let title: String
    let synopsis: String
    let year: Int
    let duration: Int
    let genre: MediaGenre
    let rating: Double
    let colorSeed: Int
    let streamURL: URL?

    var formattedDuration: String {
        let h = duration / 60
        let m = duration % 60
        return h > 0 ? "\(h)h \(m)m" : "\(m)m"
    }

    var formattedRating: String {
        String(format: "%.1f", rating)
    }

    static func == (lhs: MediaItem, rhs: MediaItem) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

enum MediaGenre: String, Codable, CaseIterable, Identifiable {
    case action = "Action"
    case drama = "Drama"
    case sciFi = "Sci-Fi"
    case comedy = "Comedy"
    case thriller = "Thriller"
    case documentary = "Documentary"
    case animation = "Animation"
    case fantasy = "Fantasy"

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .action: return "bolt.fill"
        case .drama: return "theatermasks.fill"
        case .sciFi: return "star.fill"
        case .comedy: return "face.smiling.fill"
        case .thriller: return "eye.fill"
        case .documentary: return "film.fill"
        case .animation: return "paintbrush.fill"
        case .fantasy: return "wand.and.stars"
        }
    }

    var accentColors: (Double, Double, Double) {
        switch self {
        case .action: return (0.9, 0.2, 0.2)
        case .drama: return (0.4, 0.3, 0.8)
        case .sciFi: return (0.1, 0.6, 0.9)
        case .comedy: return (0.9, 0.7, 0.1)
        case .thriller: return (0.3, 0.3, 0.3)
        case .documentary: return (0.2, 0.7, 0.4)
        case .animation: return (0.9, 0.4, 0.7)
        case .fantasy: return (0.5, 0.2, 0.8)
        }
    }
}

struct MediaCategory: Identifiable {
    let id: UUID
    let title: String
    let genre: MediaGenre?
    let items: [MediaItem]

    var subtitle: String {
        "\(items.count) titles"
    }
}
