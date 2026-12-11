import SwiftUI
import UIKit

// MARK: - Color helpers

extension Color {
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }

    var hexValue: UInt32 {
        var r: CGFloat = 0
        var g: CGFloat = 0
        var b: CGFloat = 0
        var a: CGFloat = 0
        UIColor(self).getRed(&r, green: &g, blue: &b, alpha: &a)
        func byte(_ v: CGFloat) -> UInt32 {
            UInt32((min(max(v, 0), 1) * 255).rounded())
        }
        return (byte(r) << 16) | (byte(g) << 8) | byte(b)
    }
}

// MARK: - Theme

struct Theme: Identifiable, Codable, Equatable {
    let id: String
    let name: String
    let wallpaperHex: [UInt32]
    let iconHex: [UInt32]
    let accentHex: UInt32

    init(_ id: String, _ name: String, wallpaper: [UInt32], icon: [UInt32], accent: UInt32) {
        self.id = id
        self.name = name
        self.wallpaperHex = wallpaper
        self.iconHex = icon
        self.accentHex = accent
    }

    var wallpaper: [Color] { wallpaperHex.map { Color(hex: $0) } }
    var iconColors: [Color] { iconHex.map { Color(hex: $0) } }
    var accent: Color { Color(hex: accentHex) }
    var isCustom: Bool { id.hasPrefix("custom-") }

    static let builtIn: [Theme] = [
        Theme("maroon", "Qatar Maroon",
              wallpaper: [0x8A1538, 0x4B0B20, 0x1A0309],
              icon: [0xB3204B, 0x6E0F2B], accent: 0xF2E3E8),
        Theme("midnight", "Midnight",
              wallpaper: [0x2C5364, 0x203A43, 0x0F2027],
              icon: [0x3A6D82, 0x1B3541], accent: 0xBFE3F2),
        Theme("gold", "Desert Gold",
              wallpaper: [0xC8963E, 0x7A4B1E, 0x2B1708],
              icon: [0xE0B25A, 0x8F5A22], accent: 0xFFF1D0),
        Theme("ocean", "Ocean",
              wallpaper: [0x0B6FA4, 0x064163, 0x021B2E],
              icon: [0x1A8FCB, 0x0A4D75], accent: 0xCDEEFF),
        Theme("forest", "Forest",
              wallpaper: [0x2F7F5F, 0x134E3A, 0x07201A],
              icon: [0x3FA07A, 0x17563F], accent: 0xD6F5E6),
        Theme("sunset", "Sunset",
              wallpaper: [0xE8503A, 0x9B1F5C, 0x2B0B3B],
              icon: [0xF0684F, 0xA3265F], accent: 0xFFE0D6)
    ]

    static let symbolCatalog = [
        "phone.fill", "message.fill", "camera.fill", "photo.fill",
        "safari.fill", "music.note", "map.fill", "calendar",
        "envelope.fill", "gearshape.fill", "play.rectangle.fill", "bag.fill",
        "house.fill", "heart.fill", "star.fill", "bell.fill",
        "clock.fill", "cart.fill", "book.fill", "gamecontroller.fill",
        "creditcard.fill", "mic.fill", "globe", "folder.fill"
    ]

    static let defaultSymbols = Array(symbolCatalog.prefix(12))
}

// MARK: - Options

enum PreviewMode: String, CaseIterable, Identifiable {
    case lock = "Lock Screen"
    case home = "Home Screen"
    var id: String { rawValue }
}

enum WallpaperStyle: String, CaseIterable, Identifiable {
    case gradient = "Gradient"
    case solid = "Solid"
    case circles = "Circles"
    var id: String { rawValue }
}

enum IconStyle: String, CaseIterable, Identifiable {
    case plain = "Plain"
    case circle = "Circle"
    case tile = "Tile"
    var id: String { rawValue }
}
