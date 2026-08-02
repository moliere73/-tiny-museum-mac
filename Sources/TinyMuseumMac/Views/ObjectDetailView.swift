import SwiftData
import SwiftUI

struct ObjectDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \ExperimentRecord.createdAt, order: .reverse) private var experiments: [ExperimentRecord]
    let item: MuseumItem

    private var matchingExperiments: [ExperimentRecord] {
        experiments.filter { $0.objectName == item.name }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                HStack(alignment: .center, spacing: 38) {
                    ZStack {
                        Color(hex: item.colorHex)
                        Text(item.emoji).font(.system(size: 110))
                    }
                    .frame(width: 260, height: 260)
                    .overlay(Rectangle().stroke(MuseumTheme.ink.opacity(0.35), lineWidth: 1))

                    VStack(alignment: .leading, spacing: 14) {
                        Text("EXHIBIT")
                            .font(.caption.monospaced().bold())
                            .foregroundStyle(MuseumTheme.orange)
                        Text(item.name)
                            .font(.system(size: 48, weight: .black, design: .rounded))
                        Text(item.memory.isEmpty ? "No story yet." : item.memory)
                            .font(.title3)
                        if !item.location.isEmpty {
                            Label(item.location, systemImage: "mappin")
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                if !matchingExperiments.isEmpty {
                    Text("Experiment Notes").font(.title.bold())
                    ForEach(matchingExperiments) { experiment in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(experiment.prompt).foregroundStyle(MuseumTheme.purple)
                            Text(experiment.observation.isEmpty ? "Completed without a note." : experiment.observation)
                            Text(experiment.createdAt, style: .date)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .exhibitLabel()
                    }
                }
            }
            .padding(40)
        }
        .background(MuseumTheme.paper)
        .navigationTitle(item.name)
    }
}
