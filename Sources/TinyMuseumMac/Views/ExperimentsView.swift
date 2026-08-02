import SwiftData
import SwiftUI

struct ExperimentsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var items: [MuseumItem]
    @Query(sort: \ExperimentRecord.createdAt, order: .reverse) private var records: [ExperimentRecord]
    @State private var selectedItem: MuseumItem?
    @State private var prompt = ""
    @State private var observation = ""

    private let prompts = [
        "Use it once today.",
        "Notice one detail you usually miss.",
        "Write why you kept it.",
        "Move it to a better place.",
        "Tell someone its story.",
        "Imagine giving it away. What would you miss?",
        "Describe it without naming it.",
        "Photograph it from an unusual angle."
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                MuseumHeader(
                    eyebrow: "EXPERIMENT LAB",
                    title: "Notice one thing differently.",
                    subtitle: "Draw an object and a small prompt."
                )

                if items.isEmpty {
                    ContentUnavailableView("Add an object first", systemImage: "sparkles")
                        .frame(maxWidth: .infinity, minHeight: 280)
                } else if let selectedItem {
                    VStack(spacing: 20) {
                        ZStack {
                            Color(hex: selectedItem.colorHex)
                            Text(selectedItem.emoji).font(.system(size: 74))
                        }
                        .frame(width: 180, height: 180)
                        .overlay(Rectangle().stroke(MuseumTheme.ink.opacity(0.35), lineWidth: 1))

                        Text("For your \(selectedItem.name):")
                            .font(.headline)
                        Text(prompt)
                            .font(.system(size: 34, weight: .black, design: .rounded))
                            .multilineTextAlignment(.center)
                        TextField("What did you notice?", text: $observation, axis: .vertical)
                            .lineLimit(3...7)
                            .textFieldStyle(.roundedBorder)
                            .frame(maxWidth: 600)
                        HStack {
                            Button("Draw Again") { drawExperiment() }
                            Button("Save Experiment") { saveExperiment() }
                                .buttonStyle(.borderedProminent)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(30)
                    .background(MuseumTheme.mint.opacity(0.5))
                } else {
                    Button("Draw an Experiment") { drawExperiment() }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                        .frame(maxWidth: .infinity, minHeight: 240)
                }

                if !records.isEmpty {
                    Text("Recent Experiments").font(.title.bold())
                    ForEach(records.prefix(6)) { record in
                        HStack(alignment: .top, spacing: 14) {
                            Text(record.objectEmoji).font(.title)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(record.prompt).font(.headline)
                                Text(record.observation.isEmpty ? "Completed without a note." : record.observation)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .exhibitLabel()
                    }
                }
            }
            .padding(34)
        }
        .background(MuseumTheme.paper)
    }

    private func drawExperiment() {
        selectedItem = items.randomElement()
        prompt = prompts.randomElement() ?? prompts[0]
        observation = ""
    }

    private func saveExperiment() {
        guard let selectedItem else { return }
        modelContext.insert(
            ExperimentRecord(
                objectName: selectedItem.name,
                objectEmoji: selectedItem.emoji,
                prompt: prompt,
                observation: observation
            )
        )
        self.selectedItem = nil
        prompt = ""
        observation = ""
    }
}

struct CuratorCornerView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \MuseumItem.createdAt, order: .reverse) private var items: [MuseumItem]
    @Query(sort: \DailyEntry.date, order: .reverse) private var entries: [DailyEntry]
    @Query(sort: \CuratorQuestCompletion.completedAt, order: .reverse)
    private var completions: [CuratorQuestCompletion]

    @State private var capsuleTitle = ""
    @State private var capsuleText = ""
    @State private var capsuleEmoji = "🎁"
    @State private var capsuleIsOpen = false

    private let quests: [(text: String, stamp: String)] = [
        ("Find an object with a color you need today.", "🎨"),
        ("Write one sentence about an object you almost lost.", "🗝️"),
        ("Move one object to a place where you will notice it.", "👀"),
        ("Connect today's mood to one exhibit.", "🌤️"),
        ("Choose an object and describe its texture.", "🖐️"),
        ("Thank an object that made today easier.", "💌"),
        ("Find the oldest story in your museum.", "🕰️")
    ]

    private var dayKey: String {
        let parts = Calendar.current.dateComponents([.year, .month, .day], from: .now)
        return "\(parts.year ?? 0)-\(parts.month ?? 0)-\(parts.day ?? 0)"
    }

    private var todayQuest: (text: String, stamp: String) {
        let day = Calendar.current.ordinality(of: .day, in: .year, for: .now) ?? 1
        return quests[day % quests.count]
    }

    private var completedToday: Bool {
        completions.contains { $0.dayKey == dayKey }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 30) {
                MuseumHeader(
                    eyebrow: "CURATOR'S CORNER",
                    title: "Make the museum move.",
                    subtitle: "One quest, one memory, and a growing wall of stamps."
                )

                HStack(alignment: .top, spacing: 24) {
                    questCard
                    memoryCapsule
                }

                if !completions.isEmpty {
                    stampWall
                }
            }
            .padding(34)
        }
        .background(MuseumTheme.paper)
    }

    private var questCard: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Text("TODAY'S QUEST")
                    .font(.caption.monospaced().bold())
                    .tracking(2)
                    .foregroundStyle(MuseumTheme.orange)
                Spacer()
                Text(todayQuest.stamp).font(.largeTitle)
            }
            Text(todayQuest.text)
                .font(.system(size: 28, weight: .black, design: .rounded))
            Spacer()
            Button(completedToday ? "Stamp Collected" : "Complete Quest") {
                completeQuest()
            }
            .buttonStyle(.borderedProminent)
            .disabled(completedToday)
        }
        .padding(24)
        .frame(maxWidth: .infinity, minHeight: 290, alignment: .topLeading)
        .background(MuseumTheme.yellow.opacity(0.3))
        .overlay(Rectangle().stroke(MuseumTheme.ink.opacity(0.35), lineWidth: 1))
    }

    private var memoryCapsule: some View {
        VStack(spacing: 18) {
            Text("MEMORY CAPSULE")
                .font(.caption.monospaced().bold())
                .tracking(2)
                .foregroundStyle(MuseumTheme.purple)
                .frame(maxWidth: .infinity, alignment: .leading)

            if capsuleIsOpen {
                Text(capsuleEmoji).font(.system(size: 48))
                Text(capsuleTitle).font(.title2.bold())
                Text(capsuleText)
                    .foregroundStyle(.secondary)
                    .lineLimit(5)
                    .multilineTextAlignment(.center)
                Button("Open Another") { openCapsule() }
            } else {
                Text("🎁").font(.system(size: 70))
                Text("Open something you once chose to remember.")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                Button("Open Capsule") { openCapsule() }
                    .buttonStyle(.borderedProminent)
                    .disabled(memoryCandidates.isEmpty)
            }
            Spacer()
        }
        .padding(24)
        .frame(maxWidth: .infinity, minHeight: 290, alignment: .top)
        .background(MuseumTheme.mint.opacity(0.3))
        .overlay(Rectangle().stroke(MuseumTheme.ink.opacity(0.35), lineWidth: 1))
    }

    private var stampWall: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Stamp Wall").font(.title.bold())
                Spacer()
                Text("\(completions.count) collected")
                    .font(.caption.monospaced())
                    .foregroundStyle(.secondary)
            }
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 160), spacing: 20)], spacing: 20) {
                ForEach(completions) { completion in
                    VStack(spacing: 7) {
                        Text(completion.stamp).font(.system(size: 43))
                        Text(completion.completedAt, format: .dateTime.month(.abbreviated).day())
                            .font(.caption.bold())
                        Text(completion.quest)
                            .font(.caption2)
                            .lineLimit(2)
                            .minimumScaleFactor(0.75)
                            .multilineTextAlignment(.center)
                    }
                    .frame(width: 140, height: 140)
                    .padding(8)
                    .background(Circle().fill(Color(nsColor: .textBackgroundColor)))
                    .overlay(Circle().strokeBorder(MuseumTheme.orange, style: StrokeStyle(lineWidth: 2, dash: [4])))
                }
            }
        }
    }

    private var memoryCandidates: [(title: String, text: String, emoji: String)] {
        let objectMemories = items
            .filter { !$0.memory.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
            .map { ($0.name, $0.memory, $0.emoji) }
        let dailyMemories = entries
            .filter { !$0.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
            .map { ($0.title, $0.text, $0.mood) }
        return objectMemories + dailyMemories
    }

    private func completeQuest() {
        guard !completedToday else { return }
        modelContext.insert(
            CuratorQuestCompletion(dayKey: dayKey, quest: todayQuest.text, stamp: todayQuest.stamp)
        )
    }

    private func openCapsule() {
        guard let memory = memoryCandidates.randomElement() else { return }
        capsuleTitle = memory.title
        capsuleText = memory.text
        capsuleEmoji = memory.emoji
        capsuleIsOpen = true
    }
}
