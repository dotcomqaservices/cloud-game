import Foundation

struct AppSnapshot: Codable {
    let themeName: String
    let wallpaperColors: [UInt32]
    let accentColor: UInt32
    let petName: String
    let petMood: String
    let petHappiness: Int
    let petEnergy: Int

    static let appGroupIdentifier = "group.com.example.dotcomthemes"
    static let storageKey = "widgetSnapshot"

    static let placeholder = AppSnapshot(
        themeName: "Midnight",
        wallpaperColors: [0x2C5364, 0x203A43, 0x0F2027],
        accentColor: 0xBFE3F2,
        petName: "Mochi",
        petMood: "Happy",
        petHappiness: 58,
        petEnergy: 76
    )

    static func load() -> AppSnapshot {
        guard let data = UserDefaults(suiteName: appGroupIdentifier)?.data(forKey: storageKey),
              let snapshot = try? JSONDecoder().decode(AppSnapshot.self, from: data) else {
            return placeholder
        }
        return snapshot
    }
}
