import Foundation
import SwiftData

@Model
final class MuseumItem {
    var id: UUID
    var name: String
    var emoji: String
    var colorHex: String
    var memory: String
    var location: String
    var createdAt: Date

    init(
        name: String,
        emoji: String = "✨",
        colorHex: String = "8B7CFF",
        memory: String = "",
        location: String = ""
    ) {
        self.id = UUID()
        self.name = name
        self.emoji = emoji
        self.colorHex = colorHex
        self.memory = memory
        self.location = location
        self.createdAt = .now
    }
}

@Model
final class DailyEntry {
    var id: UUID
    var date: Date
    var mood: String
    var title: String
    var text: String
    var linkedObjectName: String
    var createdAt: Date

    init(
        date: Date = .now,
        mood: String = "🌤️",
        title: String,
        text: String,
        linkedObjectName: String = ""
    ) {
        self.id = UUID()
        self.date = date
        self.mood = mood
        self.title = title
        self.text = text
        self.linkedObjectName = linkedObjectName
        self.createdAt = .now
    }
}

@Model
final class ExperimentRecord {
    var id: UUID
    var objectName: String
    var objectEmoji: String
    var prompt: String
    var observation: String
    var createdAt: Date

    init(objectName: String, objectEmoji: String, prompt: String, observation: String) {
        self.id = UUID()
        self.objectName = objectName
        self.objectEmoji = objectEmoji
        self.prompt = prompt
        self.observation = observation
        self.createdAt = .now
    }
}

@Model
final class CuratorQuestCompletion {
    var id: UUID
    var dayKey: String
    var quest: String
    var stamp: String
    var completedAt: Date

    init(dayKey: String, quest: String, stamp: String) {
        self.id = UUID()
        self.dayKey = dayKey
        self.quest = quest
        self.stamp = stamp
        self.completedAt = .now
    }
}
