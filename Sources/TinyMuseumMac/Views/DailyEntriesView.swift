import SwiftData
import SwiftUI

struct DailyEntriesView: View {
    @Query(sort: \DailyEntry.date, order: .reverse) private var entries: [DailyEntry]
    @State private var showingNewEntry = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    MuseumHeader(
                        eyebrow: "DAILY NOTES",
                        title: "Keep a trace of today.",
                        subtitle: "A mood, a moment, and one thing worth remembering."
                    )

                    if entries.isEmpty {
                        ContentUnavailableView {
                            Label("No daily notes", systemImage: "book.closed")
                        } description: {
                            Text("Write one small thing about today.")
                        } actions: {
                            Button("New Entry") { showingNewEntry = true }
                                .buttonStyle(.borderedProminent)
                        }
                        .frame(maxWidth: .infinity, minHeight: 300)
                    } else {
                        LazyVStack(spacing: 16) {
                            ForEach(entries) { entry in
                                DailyEntryCard(entry: entry)
                            }
                        }
                    }
                }
                .padding(34)
            }
            .background(MuseumTheme.paper)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { showingNewEntry = true } label: {
                        Label("New Entry", systemImage: "square.and.pencil")
                    }
                }
            }
            .sheet(isPresented: $showingNewEntry) {
                NewDailyEntryView()
            }
        }
    }
}

struct DailyEntryCard: View {
    let entry: DailyEntry

    var body: some View {
        HStack(alignment: .top, spacing: 18) {
            Text(entry.mood).font(.system(size: 38))
            VStack(alignment: .leading, spacing: 7) {
                HStack {
                    Text(entry.title).font(.title3.bold())
                    Spacer()
                    Text(entry.date, format: .dateTime.month().day().year())
                        .font(.caption.monospaced())
                        .foregroundStyle(.secondary)
                }
                Text(entry.text).lineLimit(4)
                if !entry.linkedObjectName.isEmpty {
                    Label(entry.linkedObjectName, systemImage: "link")
                        .font(.caption)
                        .foregroundStyle(MuseumTheme.orange)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .exhibitLabel()
    }
}

struct NewDailyEntryView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \MuseumItem.name) private var items: [MuseumItem]
    @State private var date = Date.now
    @State private var mood = "🌤️"
    @State private var title = ""
    @State private var text = ""
    @State private var linkedObjectName = ""

    private let moods = ["☀️", "🌤️", "🌧️", "🌙", "✨", "🌱"]

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("New Daily Note").font(.title2.bold())
                Spacer()
                Button("Cancel") { dismiss() }
                Button("Save") { save() }
                    .buttonStyle(.borderedProminent)
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding()
            Divider()
            Form {
                DatePicker("Date", selection: $date, displayedComponents: .date)
                Picker("Mood", selection: $mood) {
                    ForEach(moods, id: \.self) { Text($0).tag($0) }
                }
                .pickerStyle(.segmented)
                TextField("Title", text: $title)
                TextField("What do you want to remember?", text: $text, axis: .vertical)
                    .lineLimit(7...12)
                Picker("Connected object", selection: $linkedObjectName) {
                    Text("None").tag("")
                    ForEach(items) { item in
                        Text("\(item.emoji) \(item.name)").tag(item.name)
                    }
                }
            }
            .formStyle(.grouped)
        }
        .frame(width: 560, height: 520)
    }

    private func save() {
        modelContext.insert(
            DailyEntry(
                date: date,
                mood: mood,
                title: title.trimmingCharacters(in: .whitespacesAndNewlines),
                text: text,
                linkedObjectName: linkedObjectName
            )
        )
        dismiss()
    }
}

