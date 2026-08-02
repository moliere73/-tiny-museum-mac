import SwiftData
import SwiftUI

struct GalleryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \MuseumItem.createdAt, order: .reverse) private var items: [MuseumItem]
    @State private var searchText = ""
    @State private var showingAddItem = false

    private let columns = [GridItem(.adaptive(minimum: 190), spacing: 22)]

    private var filteredItems: [MuseumItem] {
        guard !searchText.isEmpty else { return items }
        return items.filter {
            $0.name.localizedCaseInsensitiveContains(searchText)
                || $0.memory.localizedCaseInsensitiveContains(searchText)
                || $0.location.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    MuseumHeader(
                        eyebrow: "YOUR THINGS",
                        title: "Look closer at the ordinary.",
                        subtitle: "Objects become exhibits. Memories become labels."
                    )

                    if filteredItems.isEmpty {
                        ContentUnavailableView {
                            Label("No exhibits yet", systemImage: "shippingbox")
                        } description: {
                            Text("Add something near you.")
                        } actions: {
                            Button("Add Object") { showingAddItem = true }
                                .buttonStyle(.borderedProminent)
                        }
                        .frame(maxWidth: .infinity, minHeight: 300)
                    } else {
                        LazyVGrid(columns: columns, spacing: 24) {
                            ForEach(filteredItems) { item in
                                NavigationLink(value: item) {
                                    ObjectCard(item: item)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(34)
            }
            .background(MuseumTheme.paper)
            .navigationDestination(for: MuseumItem.self) { item in
                ObjectDetailView(item: item)
            }
            .searchable(text: $searchText, prompt: "Search the museum")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { showingAddItem = true } label: {
                        Label("Add Object", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddItem) {
                AddObjectView()
            }
        }
    }
}

struct MuseumHeader: View {
    let eyebrow: String
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            Text(eyebrow)
                .font(.caption.monospaced().bold())
                .tracking(2)
                .foregroundStyle(MuseumTheme.orange)
            Text(title)
                .font(.system(size: 48, weight: .black, design: .rounded))
                .frame(maxWidth: 720, alignment: .leading)
            Text(subtitle)
                .font(.title3)
                .foregroundStyle(.secondary)
        }
    }
}

struct ObjectCard: View {
    let item: MuseumItem

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ZStack {
                Color(hex: item.colorHex)
                Text(item.emoji).font(.system(size: 68))
            }
            .frame(height: 145)
            .overlay(Rectangle().stroke(MuseumTheme.ink, lineWidth: 1.5))

            Text(item.name)
                .font(.title3.bold())
                .foregroundStyle(MuseumTheme.ink)
            Text(item.memory.isEmpty ? "No story yet." : item.memory)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)
            if !item.location.isEmpty {
                Label(item.location, systemImage: "mappin")
                    .font(.caption2)
                    .foregroundStyle(MuseumTheme.orange)
            }
        }
        .exhibitLabel()
    }
}

