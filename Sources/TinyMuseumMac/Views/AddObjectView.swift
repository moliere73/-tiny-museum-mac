import AppKit
import SwiftData
import SwiftUI

struct AddObjectView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var name = ""
    @State private var emoji = "✨"
    @State private var color = MuseumTheme.purple
    @State private var memory = ""
    @State private var location = ""

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Add an Exhibit").font(.title2.bold())
                Spacer()
                Button("Cancel") { dismiss() }
                Button("Add") { save() }
                    .buttonStyle(.borderedProminent)
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding()

            Divider()

            Form {
                ZStack {
                    color
                    Text(emoji.isEmpty ? "✨" : emoji).font(.system(size: 72))
                }
                .frame(height: 150)
                .overlay(Rectangle().stroke(MuseumTheme.ink, lineWidth: 1.5))

                TextField("Name", text: $name)
                TextField("Emoji", text: $emoji)
                ColorPicker("Exhibit color", selection: $color, supportsOpacity: false)
                TextField("Memory", text: $memory, axis: .vertical)
                    .lineLimit(3...6)
                TextField("Location", text: $location)
            }
            .formStyle(.grouped)
        }
        .frame(width: 520, height: 570)
    }

    private func save() {
        modelContext.insert(
            MuseumItem(
                name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                emoji: emoji.isEmpty ? "✨" : emoji,
                colorHex: color.hexString,
                memory: memory,
                location: location
            )
        )
        dismiss()
    }
}

private extension Color {
    var hexString: String {
        guard let components = NSColor(self).usingColorSpace(.deviceRGB) else { return "8B7CFF" }
        return String(
            format: "%02X%02X%02X",
            Int(components.redComponent * 255),
            Int(components.greenComponent * 255),
            Int(components.blueComponent * 255)
        )
    }
}
