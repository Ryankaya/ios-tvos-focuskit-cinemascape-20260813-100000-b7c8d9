import SwiftUI
import AVKit

struct DetailView: View {
    let item: MediaItem
    @StateObject private var vm: DetailViewModel
    @State private var showPlayer = false
    @FocusState private var focusedAction: DetailAction?

    enum DetailAction: Hashable {
        case play, addToList, like
    }

    init(item: MediaItem) {
        self.item = item
        _vm = StateObject(wrappedValue: DetailViewModel(item: item))
    }

    var body: some View {
        ZStack {
            backgroundArtwork
            ScrollView(.vertical) {
                VStack(alignment: .leading, spacing: 0) {
                    heroSection
                    Divider().padding(.horizontal, 80).padding(.vertical, 40)
                    if !vm.related.isEmpty {
                        relatedSection
                    }
                }
                .padding(.bottom, 80)
            }
        }
        .ignoresSafeArea()
        .task { await vm.load() }
        .fullScreenCover(isPresented: $showPlayer) {
            PlayerView(item: item)
        }
    }

    private var backgroundArtwork: some View {
        Canvas { ctx, size in
            let (r, g, b) = item.genre.accentColors
            let seed = item.colorSeed
            let bg = GraphicsContext.Shading.linearGradient(
                Gradient(stops: [
                    .init(color: Color(red: r * 0.3, green: g * 0.15, blue: b * 0.4), location: 0),
                    .init(color: Color(red: 0.05, green: 0.05, blue: 0.1), location: 0.5)
                ]),
                startPoint: .zero,
                endPoint: CGPoint(x: size.width, y: size.height)
            )
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: bg)
            for i in 0..<8 {
                let angle = Double(seed * 41 + i * 73) / 360.0 * .pi * 2
                let cx = size.width * (0.1 + 0.8 * abs(sin(angle)))
                let cy = size.height * (0.05 + 0.4 * abs(cos(angle)))
                let radius = 80.0 + Double((seed + i * 23) % 120)
                ctx.fill(
                    Path(ellipseIn: CGRect(x: cx - radius, y: cy - radius,
                                            width: radius * 2, height: radius * 2)),
                    with: .color(Color(red: r, green: g, blue: b).opacity(0.1))
                )
            }
        }
        .ignoresSafeArea()
    }

    private var heroSection: some View {
        HStack(alignment: .top, spacing: 60) {
            // Artwork thumbnail
            Canvas { ctx, size in
                let (r, g, b) = item.genre.accentColors
                let seed = item.colorSeed
                let bg = GraphicsContext.Shading.linearGradient(
                    Gradient(colors: [
                        Color(red: r * 0.7, green: g * 0.5, blue: b * 0.8),
                        Color(red: r * 0.2, green: g * 0.1, blue: b * 0.3)
                    ]),
                    startPoint: .zero,
                    endPoint: CGPoint(x: size.width, y: size.height)
                )
                ctx.fill(Path(CGRect(origin: .zero, size: size)), with: bg)
                for i in 0..<5 {
                    let angle = Double(seed * 31 + i * 59) / 360.0 * .pi * 2
                    let cx = size.width * (0.2 + 0.6 * abs(sin(angle)))
                    let cy = size.height * (0.2 + 0.6 * abs(cos(angle)))
                    let radius = 30.0 + Double((seed + i * 19) % 50)
                    ctx.fill(
                        Path(ellipseIn: CGRect(x: cx - radius, y: cy - radius,
                                                width: radius * 2, height: radius * 2)),
                        with: .color(Color(red: r, green: g, blue: b).opacity(0.4))
                    )
                }
                var titleText = AttributedString(item.genre.rawValue.prefix(3).uppercased())
                titleText.font = .systemFont(ofSize: 60, weight: .black)
                titleText.foregroundColor = UIColor.white.withAlphaComponent(0.2)
                ctx.draw(Text(titleText), at: CGPoint(x: size.width / 2, y: size.height / 2))
            }
            .frame(width: 280, height: 420)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .shadow(radius: 30)

            // Metadata + actions
            VStack(alignment: .leading, spacing: 24) {
                Spacer().frame(height: 60)

                HStack(spacing: 12) {
                    Label(item.genre.rawValue, systemImage: item.genre.systemImage)
                        .font(.callout.weight(.semibold))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                        .background(genreColor.opacity(0.3))
                        .clipShape(Capsule())
                    Text("\(item.year)")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                    Text(item.formattedDuration)
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }

                Text(item.title)
                    .font(.largeTitle.weight(.heavy))
                    .foregroundStyle(.white)

                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .foregroundStyle(.yellow)
                    Text(item.formattedRating)
                        .font(.title3.weight(.bold))
                        .foregroundStyle(.white)
                    Text("/ 10")
                        .foregroundStyle(.secondary)
                }

                Text(item.synopsis)
                    .font(.body)
                    .foregroundStyle(.white.opacity(0.8))
                    .lineSpacing(6)
                    .frame(maxWidth: 600)

                HStack(spacing: 20) {
                    actionButton(
                        label: "Play",
                        icon: "play.fill",
                        isPrimary: true,
                        action: .play
                    ) {
                        showPlayer = true
                    }
                    actionButton(
                        label: "Add to List",
                        icon: "plus",
                        isPrimary: false,
                        action: .addToList
                    ) {}
                    actionButton(
                        label: "Like",
                        icon: "heart.fill",
                        isPrimary: false,
                        action: .like
                    ) {}
                }
                .padding(.top, 8)

                // Focus state indicator
                if let focused = focusedAction {
                    Text("Focused: \(String(describing: focused))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.top, 8)
                }
            }
        }
        .padding(.horizontal, 80)
        .padding(.top, 60)
        .padding(.bottom, 40)
    }

    private func actionButton(
        label: String,
        icon: String,
        isPrimary: Bool,
        action: DetailAction,
        perform: @escaping () -> Void
    ) -> some View {
        Button(action: perform) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                Text(label)
                    .fontWeight(.semibold)
            }
            .font(.callout)
            .padding(.horizontal, 28)
            .padding(.vertical, 14)
            .background(isPrimary ? genreColor : Color.white.opacity(0.15))
            .foregroundStyle(isPrimary ? .white : .white)
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .focused($focusedAction, equals: action)
        .scaleEffect(focusedAction == action ? 1.06 : 1.0)
        .shadow(color: genreColor.opacity(focusedAction == action && isPrimary ? 0.8 : 0),
                radius: 16)
        .animation(.spring(response: 0.25, dampingFraction: 0.7), value: focusedAction)
    }

    private var relatedSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("More \(item.genre.rawValue)")
                .font(.title2.weight(.bold))
                .padding(.horizontal, 80)

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 20) {
                    ForEach(vm.related) { related in
                        NavigationLink(value: related) {
                            MediaCardView(item: related) {}
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 80)
                .padding(.vertical, 16)
            }
        }
        .navigationDestination(for: MediaItem.self) { related in
            DetailView(item: related)
        }
    }

    private var genreColor: Color {
        let (r, g, b) = item.genre.accentColors
        return Color(red: r, green: g, blue: b)
    }
}
