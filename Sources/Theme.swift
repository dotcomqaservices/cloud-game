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

enum WallpaperMotif: String, Codable {
    case glow
    case aurora
    case bloom
    case orbit
    case dunes
    case grid
    case clouds
    case waves
    case prism
}

struct Theme: Identifiable, Codable, Equatable {
    let id: String
    let name: String
    let wallpaperHex: [UInt32]
    let iconHex: [UInt32]
    let accentHex: UInt32
    let categoryName: String?
    let motif: WallpaperMotif?
    let wallpaperAssetName: String?

    init(
        _ id: String,
        _ name: String,
        wallpaper: [UInt32],
        icon: [UInt32],
        accent: UInt32,
        category: String? = nil,
        motif: WallpaperMotif? = nil,
        wallpaperAsset: String? = nil
    ) {
        self.id = id
        self.name = name
        self.wallpaperHex = wallpaper
        self.iconHex = icon
        self.accentHex = accent
        self.categoryName = category
        self.motif = motif
        self.wallpaperAssetName = wallpaperAsset
    }

    var wallpaper: [Color] { wallpaperHex.map { Color(hex: $0) } }
    var iconColors: [Color] { iconHex.map { Color(hex: $0) } }
    var accent: Color { Color(hex: accentHex) }
    var wallpaperMotif: WallpaperMotif { motif ?? .glow }
    var isCustom: Bool { id.hasPrefix("custom-") }
    var category: String {
        if isCustom { return "Custom" }
        if let categoryName { return categoryName }
        switch id {
        case "midnight", "graphite": return "Dark"
        case "forest", "mint", "sage": return "Nature"
        case "ocean", "glacier", "sky": return "Cool"
        default: return "Warm"
        }
    }

    static let builtIn: [Theme] = [
        Theme("canopy-rush", "Canopy Rush",
              wallpaper: [0x8DD65C, 0x267B53, 0x0B2B24],
              icon: [0x9AE36C, 0x238563], accent: 0xE8FFD2,
              category: "Nature", motif: .glow, wallpaperAsset: "NatureCanopy"),
        Theme("alpine-tide", "Alpine Tide",
              wallpaper: [0x55D8E5, 0x2584B9, 0x132A55],
              icon: [0x54E3E8, 0x3277D0], accent: 0xE9FCFF,
              category: "Nature", motif: .waves, wallpaperAsset: "AlpineTide"),
        Theme("wildflower-pop", "Wildflower Pop",
              wallpaper: [0xFFC340, 0xF27C43, 0x346A43],
              icon: [0xFF9D49, 0x7950C7], accent: 0xFFF5D9,
              category: "Nature", motif: .bloom, wallpaperAsset: "WildflowerPop"),
        Theme("mossfall", "Mossfall",
              wallpaper: [0x55B66F, 0x197766, 0x0C3030],
              icon: [0x6BD593, 0x247E73], accent: 0xE5FFF0,
              category: "Nature", motif: .clouds, wallpaperAsset: "Mossfall"),
        Theme("blue-coast", "Blue Coast",
              wallpaper: [0x52D8DA, 0x1E80C2, 0x122C55],
              icon: [0x48DDE0, 0x3E6DCC], accent: 0xE6FDFF,
              category: "Nature", motif: .waves, wallpaperAsset: "BlueCoast"),
        Theme("fern-after-rain", "Fern After Rain",
              wallpaper: [0x9DD85D, 0x397C4B, 0x0D281F],
              icon: [0xB2E877, 0x317E58], accent: 0xF1FFCF,
              category: "Nature", motif: .bloom, wallpaperAsset: "FernAfterRain"),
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
              icon: [0xA8C892, 0x4C775A], accent: 0xF0F8E7),
        Theme("petal-hour", "Petal Hour",
              wallpaper: [0xF8D9E4, 0xCB86A4, 0x54314C],
              icon: [0xF0AFC8, 0xA8567D], accent: 0xFFF0F5,
              category: "Floral", motif: .bloom),
        Theme("skyline-aurora", "Skyline Aurora",
              wallpaper: [0x172B4D, 0x237B91, 0x372D72],
              icon: [0x4DD8D0, 0x7765D8], accent: 0xC6FFF5,
              category: "Cosmic", motif: .aurora),
        Theme("paper-cloud", "Paper Clouds",
              wallpaper: [0xF4EFFF, 0xB8C6E8, 0x636F9A],
              icon: [0xD6C5F5, 0x8096C9], accent: 0xFFFFFF,
              category: "Pastel", motif: .clouds),
        Theme("dune-silk", "Dune Silk",
              wallpaper: [0xF4D7A1, 0xC48657, 0x573B3A],
              icon: [0xF2C477, 0xA75E42], accent: 0xFFF2D5,
              category: "Desert", motif: .dunes),
        Theme("deep-orbit", "Deep Orbit",
              wallpaper: [0x182044, 0x3D3B78, 0x090D25],
              icon: [0x7079D8, 0x2C3976], accent: 0xD7D8FF,
              category: "Cosmic", motif: .orbit),
        Theme("prism-play", "Prism Play",
              wallpaper: [0xF3A5DA, 0x7F77E8, 0x37B9C8],
              icon: [0xEC8CCF, 0x625CDD], accent: 0xFFF1FB,
              category: "Geometric", motif: .prism),
        Theme("lagoon-glass", "Lagoon Glass",
              wallpaper: [0x8DE5D3, 0x318FA5, 0x183B65],
              icon: [0x7AE1D7, 0x367EA8], accent: 0xE2FFFA,
              category: "Cool", motif: .waves),
        Theme("meadow-mosaic", "Meadow Mosaic",
              wallpaper: [0xCBE98D, 0x5EAD78, 0x28534D],
              icon: [0xB5DC75, 0x428B69], accent: 0xF4FFD9,
              category: "Nature", motif: .grid),
        Theme("velvet-comet", "Velvet Comet",
              wallpaper: [0x593967, 0xAD4E81, 0x1E193A],
              icon: [0xD67CB1, 0x693F9B], accent: 0xFFE5F5,
              category: "Dark", motif: .orbit),
        Theme("candy-studio", "Candy Studio",
              wallpaper: [0xFFD1DA, 0xF69CB9, 0x855EA7],
              icon: [0xFFB2CA, 0xC275B4], accent: 0xFFF4F7,
              category: "Pastel", motif: .prism),
        Theme("emberline", "Emberline",
              wallpaper: [0xF5A047, 0xD14F48, 0x42233D],
              icon: [0xFFC15B, 0xC64651], accent: 0xFFF1D8,
              category: "Warm", motif: .grid),
        Theme("blue-hour", "Blue Hour",
              wallpaper: [0xA6C8F0, 0x506FAB, 0x1E315D],
              icon: [0x9FCBF7, 0x45669F], accent: 0xE7F4FF,
              category: "Cool", motif: .clouds),
        Theme("botanical-ink", "Botanical Ink",
              wallpaper: [0x708477, 0x354A46, 0x121F25],
              icon: [0x9BB89A, 0x435F56], accent: 0xE8F4D9,
              category: "Nature", motif: .bloom),
        Theme("neon-terrace", "Neon Terrace",
              wallpaper: [0x171A32, 0x40356D, 0x0C1124],
              icon: [0x6BE6DF, 0xD263F1], accent: 0xD2FFF8,
              category: "Dark", motif: .grid),
        Theme("garden-bloom", "Garden Bloom",
              wallpaper: [0xF6D8E6, 0xD884A2, 0x4C2F3F],
              icon: [0xF3AAC8, 0xA94A77], accent: 0xFFF0F6,
              category: "Photo", motif: .bloom, wallpaperAsset: "GardenBloom"),
        Theme("tidal-glass", "Tidal Glass",
              wallpaper: [0x53CECE, 0x187B9D, 0x14365D],
              icon: [0x55DDE0, 0x167FA3], accent: 0xEAFFFC,
              category: "Photo", motif: .waves, wallpaperAsset: "TidalGlass"),
        Theme("dune-afterglow", "Dune Afterglow",
              wallpaper: [0xFFCC80, 0xC36A3C, 0x292344],
              icon: [0xF4AD5B, 0xA64E3F], accent: 0xFFF2DB,
              category: "Photo", motif: .dunes, wallpaperAsset: "DuneAfterglow"),
        Theme("fogwood", "Fogwood",
              wallpaper: [0x819C83, 0x385B50, 0x101F20],
              icon: [0xA6C6A4, 0x416A5B], accent: 0xEFF9E8,
              category: "Photo", motif: .clouds, wallpaperAsset: "Fogwood"),
        Theme("celestial-ink", "Celestial Ink",
              wallpaper: [0x172345, 0x1B607A, 0x0A1022],
              icon: [0x5C74CB, 0x24A0BC], accent: 0xE1E9FF,
              category: "Photo", motif: .orbit, wallpaperAsset: "CelestialInk"),
        Theme("obsidian-veil", "Obsidian Veil",
              wallpaper: [0x332D33, 0x15161B, 0x050608],
              icon: [0xC49969, 0x43414D], accent: 0xEAD8C2,
              category: "Photo", motif: .glow, wallpaperAsset: "ObsidianVeil")
    ]

    static let symbolCatalog = [
        "phone.fill", "message.fill", "camera.fill", "photo.fill",
        "safari.fill", "music.note", "map.fill", "calendar",
        "envelope.fill", "gearshape.fill", "play.rectangle.fill", "bag.fill",
        "house.fill", "heart.fill", "star.fill", "bell.fill",
        "clock.fill", "cart.fill", "book.fill", "gamecontroller.fill",
        "creditcard.fill", "mic.fill", "globe", "folder.fill",
        "person.2.fill", "bubble.left.and.bubble.right.fill", "video.fill",
        "paintpalette.fill", "pencil.tip.crop.circle", "magnifyingglass", "lock.fill",
        "airplane", "car.fill", "tram.fill", "location.fill",
        "sun.max.fill", "moon.fill", "leaf.fill", "drop.fill",
        "book.closed.fill", "graduationcap.fill", "briefcase.fill", "chart.bar.fill",
        "fork.knife", "cup.and.saucer.fill", "bed.double.fill", "figure.walk",
        "sparkles", "cloud.fill", "camera.macro", "tent.fill",
        "iphone.gen3", "ipad.gen2", "headphones", "tv.fill",
        "lightbulb.fill", "alarm.fill", "wallet.pass.fill", "building.2.fill"
    ]

    static let defaultSymbols = Array(symbolCatalog.prefix(12))

    static let themeCategories = [
        "All", "Nature", "Photo", "Warm", "Cool", "Dark", "Pastel",
        "Floral", "Cosmic", "Desert", "Geometric", "Custom"
    ]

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
        ]),
        IconCollection(name: "Travel", symbols: [
            "airplane", "car.fill", "tram.fill", "location.fill", "tent.fill", "map.fill"
        ]),
        IconCollection(name: "Nature", symbols: [
            "leaf.fill", "sun.max.fill", "moon.fill", "drop.fill", "cloud.fill", "sparkles"
        ]),
        IconCollection(name: "Work", symbols: [
            "briefcase.fill", "chart.bar.fill", "calendar", "envelope.fill", "folder.fill", "globe"
        ]),
        IconCollection(name: "Wellness", symbols: [
            "figure.walk", "bed.double.fill", "cup.and.saucer.fill", "heart.fill", "sun.max.fill", "moon.fill"
        ]),
        IconCollection(name: "Digital", symbols: [
            "iphone.gen3", "ipad.gen2", "headphones", "tv.fill", "creditcard.fill", "globe"
        ]),
        IconCollection(name: "Home", symbols: [
            "house.fill", "lightbulb.fill", "bed.double.fill", "cup.and.saucer.fill", "person.2.fill", "tv.fill"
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
    case photo = "Photo"
    case gradient = "Gradient"
    case solid = "Solid"
    case circles = "Circles"
    var id: String { rawValue }
}

enum IconStyle: String, CaseIterable, Identifiable, Equatable {
    case liquidGlass = "Liquid Glass"
    case photo = "Photo"
    var id: String { rawValue }
}
