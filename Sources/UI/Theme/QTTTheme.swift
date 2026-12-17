import SwiftUI
import Combine

public struct QTTAccentOption: Identifiable {
    public let id: String
    public let name: String
    public let hex: String
    public var color: Color { Color(qttHex: hex) }
}

/// 1-to-1 pixel-accurate port of YouTTheme.java (Android qTT 0.6.0).
public enum QTTTheme {
    public static let brandPinkHex = "#FC3E84"
    public static let brandPink = Color(qttHex: "#FC3E84")
    public static let onPinkInk = Color(qttHex: "#161823")

    public static let accentSwatches: [QTTAccentOption] = [
        QTTAccentOption(id: "qtt",    name: "qTT Pink",  hex: "#FC3E84"),
        QTTAccentOption(id: "tt",     name: "TikTok",    hex: "#FE2C55"),
        QTTAccentOption(id: "green",  name: "Мятный",    hex: "#34C759"),
        QTTAccentOption(id: "purple", name: "Фиолет",    hex: "#9B51E0"),
        QTTAccentOption(id: "orange", name: "Оранж",     hex: "#F2994A"),
        QTTAccentOption(id: "rose",   name: "Розовый",   hex: "#EC4899"),
        QTTAccentOption(id: "sky",    name: "Небесный",  hex: "#38A5F0"),
        QTTAccentOption(id: "gray",   name: "Графит",    hex: "#8E8E93")
    ]

    // Exact hex values from YouTTheme.Palette:
    // Light page: #F3F3F5, card: #FFFFFF, iconMuted: #A7A7A7, text: #161823, dragPill: #D5D5DA
    // Dark  page: #000000, card: #161618, iconMuted: #8E8E93, text: #F5F5F7, dragPill: #3A3A3E
    public static func pageBackground(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(qttHex: "#000000") : Color(qttHex: "#F3F3F5")
    }

    public static func cardBackground(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(qttHex: "#161618") : Color(qttHex: "#FFFFFF")
    }

    public static func primaryText(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(qttHex: "#F5F5F7") : Color(qttHex: "#161823")
    }

    public static func secondaryText(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(qttHex: "#8E8E93") : Color(qttHex: "#86878B")
    }

    public static func iconMuted(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(qttHex: "#8E8E93") : Color(qttHex: "#A7A7A7")
    }

    public static func switchOff(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(qttHex: "#34343A") : Color(qttHex: "#DCDEE3")
    }

    public static func dragPill(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(qttHex: "#3A3A3E") : Color(qttHex: "#D5D5DA")
    }
}

public extension Color {
    init(qttHex hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&int)
        let r, g, b: UInt64
        if cleaned.count == 6 {
            (r, g, b) = ((int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        } else {
            (r, g, b) = (0xFC, 0x3E, 0x84)
        }
        self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: 1)
    }
}

public final class QTTSettingsStore: ObservableObject {
    public static let shared = QTTSettingsStore()

    @Published public var tick: Int = 0
    private var observer: Any?

    private init() {
        observer = NotificationCenter.default.addObserver(
            forName: NSNotification.Name.QTTPrefsDidChange,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.tick += 1
        }
    }

    public var accentHex: String {
        get { QTTPrefs.shared().string(forKey: "ui_accent_hex", defaultValue: QTTTheme.brandPinkHex) }
        set { QTTPrefs.shared().setString(newValue, forKey: "ui_accent_hex"); tick += 1 }
    }

    public var accentColor: Color { Color(qttHex: accentHex) }

    public var preferredColorScheme: ColorScheme? {
        switch QTTPrefs.shared().integer(forKey: "ui_dark_override", defaultValue: 0) {
        case 1: return .dark
        case 2: return .light
        default: return nil
        }
    }

    public func boolBinding(_ key: String, default def: Bool = false) -> Binding<Bool> {
        Binding(
            get: { QTTPrefs.shared().bool(forKey: key, defaultValue: def) },
            set: { QTTPrefs.shared().setBool($0, forKey: key); self.tick += 1 }
        )
    }

    public func stringBinding(_ key: String, default def: String = "") -> Binding<String> {
        Binding(
            get: { QTTPrefs.shared().string(forKey: key, defaultValue: def) },
            set: { QTTPrefs.shared().setString($0, forKey: key); self.tick += 1 }
        )
    }

    public func intBinding(_ key: String, default def: Int = 0) -> Binding<Int> {
        Binding(
            get: { QTTPrefs.shared().integer(forKey: key, defaultValue: def) },
            set: { QTTPrefs.shared().setInteger($0, forKey: key); self.tick += 1 }
        )
    }

    public func doubleBinding(_ key: String, default def: Double = 1.0) -> Binding<Double> {
        Binding(
            get: { QTTPrefs.shared().double(forKey: key, defaultValue: def) },
            set: { QTTPrefs.shared().setDouble($0, forKey: key); self.tick += 1 }
        )
    }
}
