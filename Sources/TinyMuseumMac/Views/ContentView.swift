import SwiftUI

enum MuseumSection: String, CaseIterable, Identifiable {
    case curator = "Curator's Corner"
    case collection = "Collection"
    case dailyNotes = "Daily Notes"
    case experiments = "Experiments"

    var id: Self { self }

    var icon: String {
        switch self {
        case .curator: "wand.and.stars"
        case .collection: "square.grid.2x2"
        case .dailyNotes: "book.pages"
        case .experiments: "sparkles"
        }
    }
}

struct ContentView: View {
    @State private var selection: MuseumSection? = .curator
    @AppStorage("museumAfterDark") private var afterDark = false

    var body: some View {
        NavigationSplitView {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("tiny")
                        .font(.headline)
                        .foregroundStyle(MuseumTheme.orange)
                    Text("MUSEUM")
                        .font(.system(size: 27, weight: .black, design: .rounded))
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 22)

                List(MuseumSection.allCases, selection: $selection) { section in
                    Label(section.rawValue, systemImage: section.icon)
                        .tag(section)
                }
                .listStyle(.sidebar)

                Toggle(isOn: $afterDark) {
                    Label("After Dark", systemImage: afterDark ? "moon.stars.fill" : "moon.stars")
                }
                .toggleStyle(.switch)
                .padding(.horizontal, 18)
                .padding(.top, 10)

                Text("OPEN FOR NOTICING")
                    .font(.caption.bold())
                    .padding(12)
                    .background(MuseumTheme.mint)
                    .overlay(Rectangle().stroke(MuseumTheme.ink.opacity(0.35), lineWidth: 1))
                    .padding(18)
            }
            .background(MuseumTheme.yellow.opacity(0.28))
            .navigationSplitViewColumnWidth(min: 190, ideal: 220)
        } detail: {
            switch selection ?? .collection {
            case .curator:
                CuratorCornerView()
            case .collection:
                GalleryView()
            case .dailyNotes:
                DailyEntriesView()
            case .experiments:
                ExperimentsView()
            }
        }
        .tint(MuseumTheme.purple)
        .preferredColorScheme(afterDark ? .dark : .light)
    }
}

struct SettingsView: View {
    var body: some View {
        Form {
            Section("Storage") {
                Text("Your museum and daily notes stay on this Mac.")
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .frame(width: 440, height: 180)
    }
}
