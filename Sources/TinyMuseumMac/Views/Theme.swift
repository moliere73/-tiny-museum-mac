import AppKit
import SwiftUI

enum MuseumTheme {
    static let purple = Color(hex: "8B7CFF")
    static let orange = Color(hex: "FF7043")
    static let mint = Color(hex: "BDF3D6")
    static let yellow = Color(hex: "FFE66D")
    static let ink = Color(nsColor: .labelColor)
    static let paper = Color(nsColor: .windowBackgroundColor)
}

extension Color {
    init(hex: String) {
        let clean = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: clean).scanHexInt64(&value)
        let red = Double((value >> 16) & 0xFF) / 255
        let green = Double((value >> 8) & 0xFF) / 255
        let blue = Double(value & 0xFF) / 255
        self.init(red: red, green: green, blue: blue)
    }
}

struct ExhibitLabel: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(14)
            .background(Color(nsColor: .textBackgroundColor))
            .overlay(Rectangle().stroke(MuseumTheme.ink.opacity(0.35), lineWidth: 1))
    }
}

extension View {
    func exhibitLabel() -> some View { modifier(ExhibitLabel()) }
}
