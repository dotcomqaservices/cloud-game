import SwiftUI
import WidgetKit

@MainActor
final class AppModel: ObservableObject {
    @Published var selectedID: String {
        didSet {
            UserDefaults.standard.set(selectedID, forKey: "selectedID")
            syncWidgetSnapshot()
        }
    }
    @Published var customThemes: [Theme] {
        didSet {
            if let data = try? JSONEncoder().encode(customThemes) {
                UserDefaults.standard.set(data, forKey: "customThemes")
            }
            syncWidgetSnapshot()
        }
    }
    @Published var wallpaperStyle: WallpaperStyle {
        didSet { UserDefaults.standard.set(wallpaperStyle.rawValue, forKey: "wallpaperStyle") }
    }
    @Published var lockDim: Double {
        didSet { UserDefaults.standard.set(lockDim, forKey: "lockDim") }
    }
    @Published var homeDim: Double {
        didSet { UserDefaults.standard.set(homeDim, forKey: "homeDim") }
    }
    @Published var softness: Double {
        didSet { UserDefaults.standard.set(softness, forKey: "softness") }
    }
    @Published var iconStyle: IconStyle {
        didSet { UserDefaults.standard.set(iconStyle.rawValue, forKey: "iconStyle") }
    }
    @Published var glyphScale: Double {
        didSet { UserDefaults.standard.set(glyphScale, forKey: "glyphScale") }
    }
    @Published var selectedSymbols: [String] {
        didSet { UserDefaults.standard.set(selectedSymbols, forKey: "selectedSymbols") }
    }
    @Published var petName: String {
        didSet { UserDefaults.standard.set(petName, forKey: "petName") }
    }
    @Published var petHappiness: Int {
        didSet {
            UserDefaults.standard.set(petHappiness, forKey: "petHappiness")
            syncWidgetSnapshot()
        }
    }
    @Published var petEnergy: Int {
        didSet {
            UserDefaults.standard.set(petEnergy, forKey: "petEnergy")
            syncWidgetSnapshot()
        }
    }
    @Published var message: String?

    init() {
        let d = UserDefaults.standard
        selectedID = d.string(forKey: "selectedID") ?? Theme.builtIn[0].id
        if let data = d.data(forKey: "customThemes"),
           let list = try? JSONDecoder().decode([Theme].self, from: data) {
            customThemes = list
        } else {
            customThemes = []
        }
        wallpaperStyle = WallpaperStyle(rawValue: d.string(forKey: "wallpaperStyle") ?? "") ?? .photo
        lockDim = d.object(forKey: "lockDim") as? Double ?? 0
        homeDim = d.object(forKey: "homeDim") as? Double ?? 0.25
        softness = d.object(forKey: "softness") as? Double ?? 30
        iconStyle = IconStyle(rawValue: d.string(forKey: "iconStyle") ?? "") ?? .liquidGlass
        glyphScale = d.object(forKey: "glyphScale") as? Double ?? 0.46
        selectedSymbols = d.stringArray(forKey: "selectedSymbols") ?? Theme.defaultSymbols
        petName = d.string(forKey: "petName") ?? "Mochi"
        petHappiness = d.object(forKey: "petHappiness") as? Int ?? 58
        petEnergy = d.object(forKey: "petEnergy") as? Int ?? 76
        syncWidgetSnapshot()
    }

    var allThemes: [Theme] { Theme.builtIn + customThemes }

    var theme: Theme {
        allThemes.first { $0.id == selectedID } ?? Theme.builtIn[0]
    }

    func addCustom(_ theme: Theme) {
        customThemes.append(theme)
        selectedID = theme.id
    }

    func deleteCustom(_ theme: Theme) {
        customThemes.removeAll { $0.id == theme.id }
        if selectedID == theme.id {
            selectedID = Theme.builtIn[0].id
        }
    }

    func toggleSymbol(_ symbol: String) {
        var chosen = Set(selectedSymbols)
        if chosen.contains(symbol) {
            chosen.remove(symbol)
        } else {
            chosen.insert(symbol)
        }
        selectedSymbols = Theme.symbolCatalog.filter { chosen.contains($0) }
    }

    func addIconCollection(_ collection: IconCollection) {
        let chosen = Set(selectedSymbols).union(collection.symbols)
        selectedSymbols = Theme.symbolCatalog.filter { chosen.contains($0) }
    }

    var petMood: String {
        if petEnergy < 25 { return "Sleepy" }
        if petHappiness >= 82 { return "Thriving" }
        if petHappiness < 35 { return "Needs a little love" }
        return "Happy"
    }

    func feedPet() {
        petHappiness = min(100, petHappiness + 12)
        petEnergy = min(100, petEnergy + 6)
        message = "\(petName) enjoyed a snack."
    }

    func playWithPet() {
        guard petEnergy >= 12 else {
            message = "\(petName) is sleepy. Give them a little rest."
            return
        }
        petHappiness = min(100, petHappiness + 15)
        petEnergy = max(0, petEnergy - 12)
        message = "\(petName) had fun playing with you."
    }

    func refreshWidget() {
        syncWidgetSnapshot()
    }

    func resetOptions() {
        wallpaperStyle = .photo
        lockDim = 0
        homeDim = 0.25
        softness = 30
        iconStyle = .liquidGlass
        glyphScale = 0.46
        selectedSymbols = Theme.defaultSymbols
    }

    /// `which` holds one entry per wallpaper to save: false = lock screen, true = home screen.
    func saveWallpapers(_ which: [Bool]) {
        Task {
            let images = which.compactMap { Renderer.wallpaper(self, home: $0) }
            message = await PhotoSaver.save(images)
        }
    }

    func saveIcons() {
        Task {
            let images = Renderer.icons(self)
            message = await PhotoSaver.save(images)
        }
    }

    func saveCompleteTheme() {
        Task {
            let wallpapers = [
                Renderer.wallpaper(self, home: false),
                Renderer.wallpaper(self, home: true)
            ].compactMap { $0 }
            let images = wallpapers + Renderer.icons(self)
            let result = await PhotoSaver.save(images)
            if result.hasPrefix("Saved ") {
                message = "\(result)\nNext: set the wallpapers from Photos and assign icons with Shortcuts."
            } else {
                message = result
            }
        }
    }

    private func syncWidgetSnapshot() {
        let currentTheme = theme
        let snapshot = AppSnapshot(
            themeName: currentTheme.name,
            wallpaperColors: currentTheme.wallpaperHex,
            accentColor: currentTheme.accentHex,
            petName: petName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Mochi" : petName,
            petMood: petMood,
            petHappiness: petHappiness,
            petEnergy: petEnergy
        )
        guard let data = try? JSONEncoder().encode(snapshot),
              let defaults = UserDefaults(suiteName: AppSnapshot.appGroupIdentifier) else {
            return
        }
        defaults.set(data, forKey: AppSnapshot.storageKey)
        WidgetCenter.shared.reloadAllTimelines()
    }
}
