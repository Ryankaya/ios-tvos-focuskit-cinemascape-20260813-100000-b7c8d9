import SwiftUI

struct MediaCardView: View {
    let item: MediaItem
    var onSelect: () -> Void = {}

    @FocusState private var isFocused: Bool

    private var cardWidth: CGFloat { 320 }
    private var cardHeight: CGFloat { 180 }

    var body: some View {
        Button(action: onSelect) {
            ZStack(alignment: .bottomLeading) {
                artworkCanvas
                    .frame(width: cardWidth, height: cardHeight)
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                VStack(alignment: .leading, spacing: 4) {
                    Text(item.title)
                        .font(.callout.weight(.bold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    HStack(spacing: 8) {
                        Text(item.genre.rawValue)
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.7))
                        Text("★ \(item.formattedRating)")
                            .font(.caption)
                            .foregroundStyle(.yellow)
                        Text(item.formattedDuration)
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.6))
                    }
                }
                .padding(12)
                .background(
                    LinearGradient(
                        colors: [.clear, .black.opacity(0.85)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            }
        }
        .buttonStyle(FocusableCardButtonStyle())
        .frame(width: cardWidth, height: cardHeight)
        .focused($isFocused)
        .scaleEffect(isFocused ? 1.08 : 1.0)
        .shadow(color: glowColor.opacity(isFocused ? 0.7 : 0), radius: isFocused ? 20 : 0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isFocused)
        .zIndex(isFocused ? 1 : 0)
    }

    private var artworkCanvas: some View {
        Canvas { ctx, size in
            let (r, g, b) = item.genre.accentColors
            let seed = item.colorSeed

            // Background gradient
            let bg = GraphicsContext.Shading.linearGradient(
                Gradient(stops: [
                    .init(color: Color(red: r * 0.5, green: g * 0.3, blue: b * 0.6), location: 0),
                    .init(color: Color(red: r * 0.2, green: g * 0.1, blue: b * 0.3), location: 1)
                ]),
                startPoint: .zero,
                endPoint: CGPoint(x: size.width, y: size.height)
            )
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: bg)

            // Abstract geometric shapes based on seed
            for i in 0..<4 {
                let angle = Double(seed * 37 + i * 91) / 360.0 * .pi * 2
                let cx = size.width * (0.3 + 0.4 * abs(sin(angle + Double(i))))
                let cy = size.height * (0.2 + 0.6 * abs(cos(angle + Double(i))))
                let radius = 20.0 + Double((seed + i * 13) % 40)
                let color = Color(red: r, green: g, blue: b)
                    .opacity(0.3 - Double(i) * 0.06)
                ctx.fill(
                    Path(ellipseIn: CGRect(x: cx - radius, y: cy - radius,
                                           width: radius * 2, height: radius * 2)),
                    with: .color(color)
                )
            }

            // Genre icon overlay (text-based stand-in)
            var titleText = AttributedString(item.genre.rawValue.prefix(2).uppercased())
            titleText.font = .systemFont(ofSize: 52, weight: .black)
            titleText.foregroundColor = UIColor(red: r, green: g, blue: b, alpha: 0.15)
            ctx.draw(Text(titleText), at: CGPoint(x: size.width * 0.5, y: size.height * 0.45))
        }
    }

    private var glowColor: Color {
        let (r, g, b) = item.genre.accentColors
        return Color(red: r, green: g, blue: b)
    }
}

struct FocusableCardButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.85 : 1.0)
    }
}

struct LargeMediaCardView: View {
    let item: MediaItem
    var onSelect: () -> Void = {}

    @FocusState private var isFocused: Bool

    var body: some View {
        Button(action: onSelect) {
            ZStack(alignment: .bottomLeading) {
                Canvas { ctx, size in
                    let (r, g, b) = item.genre.accentColors
                    let seed = item.colorSeed

                    let bg = GraphicsContext.Shading.linearGradient(
                        Gradient(stops: [
                            .init(color: Color(red: r * 0.6, green: g * 0.4, blue: b * 0.7), location: 0),
                            .init(color: Color(red: r * 0.1, green: g * 0.05, blue: b * 0.2), location: 1)
                        ]),
                        startPoint: .zero,
                        endPoint: CGPoint(x: size.width, y: size.height)
                    )
                    ctx.fill(Path(CGRect(origin: .zero, size: size)), with: bg)

                    for i in 0..<6 {
                        let angle = Double(seed * 37 + i * 61) / 360.0 * .pi * 2
                        let cx = size.width * (0.2 + 0.6 * abs(sin(angle + Double(i))))
                        let cy = size.height * (0.1 + 0.8 * abs(cos(angle + Double(i))))
                        let radius = 40.0 + Double((seed + i * 17) % 80)
                        ctx.fill(
                            Path(ellipseIn: CGRect(x: cx - radius, y: cy - radius,
                                                    width: radius * 2, height: radius * 2)),
                            with: .color(Color(red: r, green: g, blue: b).opacity(0.25 - Double(i) * 0.03))
                        )
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 16))

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Label(item.genre.rawValue, systemImage: item.genre.systemImage)
                            .font(.caption.weight(.semibold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(.white.opacity(0.15))
                            .clipShape(Capsule())
                        Spacer()
                        Text("★ \(item.formattedRating)")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.yellow)
                    }
                    Text(item.title)
                        .font(.title.weight(.heavy))
                        .foregroundStyle(.white)
                    Text(item.synopsis)
                        .font(.callout)
                        .foregroundStyle(.white.opacity(0.75))
                        .lineLimit(2)
                    HStack(spacing: 16) {
                        Text("\(item.year)")
                        Text(item.formattedDuration)
                    }
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.6))
                }
                .padding(32)
                .background(
                    LinearGradient(
                        colors: [.clear, .black.opacity(0.9)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            }
        }
        .buttonStyle(FocusableCardButtonStyle())
        .focused($isFocused)
        .scaleEffect(isFocused ? 1.03 : 1.0)
        .shadow(color: .black.opacity(isFocused ? 0.5 : 0), radius: isFocused ? 30 : 0)
        .animation(.spring(response: 0.35, dampingFraction: 0.75), value: isFocused)
    }
}
