import SwiftUI

struct BrowseView: View {
    @StateObject private var vm = BrowseViewModel()
    @State private var selectedItem: MediaItem?
    @State private var showDetail = false

    var body: some View {
        NavigationStack {
            Group {
                if vm.isLoading {
                    ProgressView("Loading CinemaScape…")
                } else {
                    ScrollView(.vertical) {
                        VStack(alignment: .leading, spacing: 60) {
                            heroBanner
                            categoryRows
                        }
                        .padding(.bottom, 80)
                    }
                }
            }
            .navigationTitle("CinemaScape")
            .task { await vm.load() }
            .navigationDestination(isPresented: $showDetail) {
                if let item = selectedItem {
                    DetailView(item: item)
                }
            }
        }
    }

    @ViewBuilder
    private var heroBanner: some View {
        if !vm.featured.isEmpty {
            TabView(selection: $vm.heroIndex) {
                ForEach(Array(vm.featured.enumerated()), id: \.element.id) { index, item in
                    LargeMediaCardView(item: item) {
                        selectedItem = item
                        showDetail = true
                    }
                    .frame(height: 500)
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .frame(height: 500)
            .padding(.horizontal, 60)
        }
    }

    private var categoryRows: some View {
        ForEach(vm.categories) { category in
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    if let genre = category.genre {
                        Image(systemName: genre.systemImage)
                            .foregroundStyle(genreColor(genre))
                    }
                    Text(category.title)
                        .font(.title2.weight(.bold))
                    Text("·  \(category.subtitle)")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 60)

                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(spacing: 20) {
                        ForEach(category.items) { item in
                            MediaCardView(item: item) {
                                selectedItem = item
                                showDetail = true
                            }
                        }
                    }
                    .padding(.horizontal, 60)
                    .padding(.vertical, 16)
                }
            }
        }
    }

    private func genreColor(_ genre: MediaGenre) -> Color {
        let (r, g, b) = genre.accentColors
        return Color(red: r, green: g, blue: b)
    }
}
