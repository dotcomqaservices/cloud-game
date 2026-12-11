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
    var category: String {
        if isCustom { return "Custom" }
        switch id {
        case "midnight", "graphite": return "Dark"
        case "forest", "mint", "sage": return "Nature"
        case "ocean", "glacier", "sky": return "Cool"
        default: return "Warm"
        }
    }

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
              icon: [0xF0684F, 0xA3265F], accent: 0xFFE0D6),
        Theme("lavender", "Lavender Haze",
              wallpaper: [0xA78BFA, 0x6D4BC3, 0x2D1E59],
              icon: [0xB9A5FF, 0x7052C7], accent: 0xF0E9FF),
        Theme("rose", "Rosewater",
              wallpaper: [0xF5A6B8, 0xC85B78, 0x54223A],
              icon: [0xF28CA5, 0xB94367], accent: 0xFFE7EC),
        Theme("mint", "Soft Mint",
              wallpaper: [0x83D8B7, 0x328D72, 0x123E39],
              icon: [0x8AE0BD, 0x318D76], accent: 0xE0FFF2),
        Theme("glacier", "Glacier",
              wallpaper: [0xA9E5F4, 0x4C9DB8, 0x173B58],
              icon: [0x9AE7F4, 0x438FAF], accent: 0xE5FAFF),
        Theme("citrus", "Citrus Pop",
              wallpaper: [0xF3D54E, 0xE68A32, 0x7C3D24],
              icon: [0xF5D94D, 0xE57D2D], accent: 0xFFF6CC),
        Theme("graphite", "Graphite",
              wallpaper: [0x68717E, 0x343B46, 0x11151B],
              icon: [0x7D8795, 0x343B46], accent: 0xE4E9F0),
        Theme("lilac", "Lilac Sky",
              wallpaper: [0xD2B8FF, 0x9675D5, 0x46315F],
              icon: [0xD1B1FF, 0x8E6BCC], accent: 0xF5ECFF),
        Theme("cherry", "Cherry Soda",
              wallpaper: [0xFF6B81, 0xC52D5B, 0x4F1839],
              icon: [0xFF7D91, 0xC5265D], accent: 0xFFE9ED),
        Theme("sky", "Open Sky",
              wallpaper: [0x74C9F1, 0x357FB9, 0x172F63],
              icon: [0x71D0F6, 0x3579B7], accent: 0xE1F6FF),
        Theme("ember", "Ember",
              wallpaper: [0xFF8A48, 0xC3422E, 0x3B1824],
              icon: [0xFF9B55, 0xC74232], accent: 0xFFF0D9),
        Theme("sage", "Sage Garden",
              wallpaper: [0x9CBD8A, 0x557955, 0x203B35],
              icon: [0xA8C892, 0x4C775A], accent: 0xF0F8E7)
    ]

    static let symbolCatalog = [
        "phone.fill", "message.fill", "camera.fill", "photo.fill",
        "safari.fill", "music.note", "map.fill", "calendar",
        "envelope.fill", "gearshape.fill", "play.rectangle.fill", "bag.fill",
        "house.fill", "heart.fill", "star.fill", "bell.fill",
        "clock.fill", "cart.fill", "book.fill", "gamecontroller.fill",
        "creditcard.fill", "mic.fill", "globe", "folder.fill",
        "person.2.fill", "bubble.left.and.bubble.right.fill", "video.fill",
        "paintpalette.fill", "pencil.tip.crop.circle", "magnifyingglass", "lock.fill"
    ]

    static let defaultSymbols = Array(symbolCatalog.prefix(12))

    static let themeCategories = ["All", "Warm", "Cool", "Nature", "Dark", "Custom"]

    static let iconCollections: [IconCollection] = [
        IconCollection(name: "Essentials", symbols: defaultSymbols),
        IconCollection(name: "Social", symbols: [
            "message.fill", "phone.fill", "envelope.fill", "person.2.fill",
            "bubble.left.and.bubble.right.fill", "video.fill"
        ]),
        IconCollection(name: "Creative", symbols: [
            "camera.fill", "photo.fill", "paintpalette.fill", "pencil.tip.crop.circle",
            "music.note", "play.rectangle.fill"
        ]),
        IconCollection(name: "Everyday", symbols: [
            "calendar", "clock.fill", "map.fill", "cart.fill",
            "creditcard.fill", "house.fill"
        ]),
        IconCollection(name: "Tools", symbols: [
            "gearshape.fill", "folder.fill", "magnifyingglass", "globe",
            "bell.fill", "lock.fill"
        ])
    ]
}

struct IconCollection: Identifiable {
    let name: String
    let symbols: [String]
    var id: String { name }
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
