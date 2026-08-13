import SwiftUI

struct SearchView: View {
    @StateObject private var vm = SearchViewModel()
    @State private var showDetail = false
    @FocusState private var searchFieldFocused: Bool

    var body: some View {
        NavigationStack {
            HStack(alignment: .top, spacing: 60) {
                // Left panel: search input + filters
                leftPanel
                    .frame(width: 420)
                    .focusSection()

                // Right panel: results grid
                rightPanel
                    .focusSection()
            }
            .padding(.horizontal, 80)
            .padding(.top, 40)
            .navigationTitle("Search")
            .navigationDestination(isPresented: $showDetail) {
                if let item = vm.selectedItem {
                    DetailView(item: item)
                }
            }
        }
    }

    private var leftPanel: some View {
        VStack(alignment: .leading, spacing: 24) {
            TextField("Search movies, shows…", text: $vm.query)
                .focused($searchFieldFocused)
                .font(.title3)
                .padding(16)
                .background(Color.secondary.opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 10))

            if vm.isSearching {
                HStack {
                    ProgressView()
                    Text("Searching…")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
            }

            if vm.query.isEmpty {
                suggestionsPanel
            } else if !vm.results.isEmpty {
                Text("\(vm.results.count) results for \"\(vm.query)\"")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            } else if !vm.isSearching {
                Label("No results found", systemImage: "magnifyingglass")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
    }

    private var suggestionsPanel: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Browse by genre")
                .font(.callout.weight(.semibold))
                .foregroundStyle(.secondary)

            ForEach(MediaGenre.allCases) { genre in
                Button {
                    vm.query = genre.rawValue
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: genre.systemImage)
                            .frame(width: 28)
                        Text(genre.rawValue)
                            .font(.callout)
                        Spacer()
                    }
                    .padding(.vertical, 8)
                }
                .buttonStyle(.plain)
            }
        }
    }

    @ViewBuilder
    private var rightPanel: some View {
        if vm.results.isEmpty && vm.query.isEmpty {
            placeholderPanel
        } else if !vm.results.isEmpty {
            resultsGrid
        } else {
            Spacer()
        }
    }

    private var placeholderPanel: some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: "film.stack")
                .font(.system(size: 80))
                .foregroundStyle(.secondary)
            Text("Start typing to search\nCinemaScape's full catalog")
                .font(.title3)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Spacer()
        }
    }

    private var resultsGrid: some View {
        ScrollView(.vertical) {
            LazyVGrid(
                columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())],
                spacing: 24
            ) {
                ForEach(vm.results) { item in
                    MediaCardView(item: item) {
                        vm.select(item)
                        showDetail = true
                    }
                }
            }
            .padding(.vertical, 8)
        }
    }
}
