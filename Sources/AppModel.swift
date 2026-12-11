import SwiftUI

@MainActor
final class AppModel: ObservableObject {
    @Published var selectedID: String {
        didSet { UserDefaults.standard.set(selectedID, forKey: "selectedID") }
    }
    @Published var customThemes: [Theme] {
        didSet {
            if let data = try? JSONEncoder().encode(customThemes) {
                UserDefaults.standard.set(data, forKey: "customThemes")
            }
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
        wallpaperStyle = WallpaperStyle(rawValue: d.string(forKey: "wallpaperStyle") ?? "") ?? .gradient
        lockDim = d.object(forKey: "lockDim") as? Double ?? 0
        homeDim = d.object(forKey: "homeDim") as? Double ?? 0.25
        softness = d.object(forKey: "softness") as? Double ?? 30
        iconStyle = IconStyle(rawValue: d.string(forKey: "iconStyle") ?? "") ?? .plain
        glyphScale = d.object(forKey: "glyphScale") as? Double ?? 0.46
        selectedSymbols = d.stringArray(forKey: "selectedSymbols") ?? Theme.defaultSymbols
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

    func resetOptions() {
        wallpaperStyle = .gradient
        lockDim = 0
        homeDim = 0.25
        softness = 30
        iconStyle = .plain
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
}
