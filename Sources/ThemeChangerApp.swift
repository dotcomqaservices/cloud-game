import SwiftUI
import Photos

// MARK: - Themes

extension Color {
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}

struct Theme: Identifiable {
    let id: String
    let name: String
    let wallpaper: [Color]
    let iconColors: [Color]
    let accent: Color

    init(_ id: String, _ name: String, wallpaper: [UInt32], icon: [UInt32], accent: UInt32) {
        self.id = id
        self.name = name
        self.wallpaper = wallpaper.map { Color(hex: $0) }
        self.iconColors = icon.map { Color(hex: $0) }
        self.accent = Color(hex: accent)
    }

    static let all: [Theme] = [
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

    static let iconSymbols = [
        "phone.fill", "message.fill", "camera.fill", "photo.fill",
        "safari.fill", "music.note", "map.fill", "calendar",
        "envelope.fill", "gearshape.fill", "play.rectangle.fill", "bag.fill"
    ]
}

enum PreviewMode: String, CaseIterable, Identifiable {
    case lock = "Lock Screen"
    case home = "Home Screen"
    var id: String { rawValue }
}

// MARK: - Artwork (also rendered to images)

struct WallpaperView: View {
    let theme: Theme
    let dim: Bool

    var body: some View {
        ZStack {
            LinearGradient(colors: theme.wallpaper, startPoint: .top, endPoint: .bottom)
            Circle()
                .fill(theme.accent.opacity(0.16))
                .frame(width: 420, height: 420)
                .offset(x: 150, y: -250)
                .blur(radius: 30)
            Circle()
                .fill(theme.accent.opacity(0.10))
                .frame(width: 520, height: 520)
                .offset(x: -170, y: 280)
                .blur(radius: 40)
            if dim {
                Color.black.opacity(0.25)
            }
        }
        .frame(width: 430, height: 932)
        .clipped()
    }
}

struct IconView: View {
    let theme: Theme
    let symbol: String
    let size: CGFloat

    var body: some View {
        ZStack {
            LinearGradient(colors: theme.iconColors, startPoint: .topLeading, endPoint: .bottomTrailing)
            Image(systemName: symbol)
                .font(.system(size: size * 0.46, weight: .semibold))
                .foregroundColor(.white)
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Preview

struct PreviewScreen: View {
    let theme: Theme
    let mode: PreviewMode

    private let columns = Array(repeating: GridItem(.fixed(78), spacing: 24), count: 4)

    var body: some View {
        ZStack(alignment: .top) {
            WallpaperView(theme: theme, dim: mode == .home)
            if mode == .lock {
                VStack(spacing: 4) {
                    Text(Date.now, format: .dateTime.weekday(.wide).day().month(.wide))
                        .font(.system(size: 22, weight: .medium))
                    Text(Date.now, format: .dateTime.hour().minute())
                        .font(.system(size: 100, weight: .thin))
                }
                .foregroundColor(.white)
                .padding(.top, 130)
            } else {
                LazyVGrid(columns: columns, spacing: 28) {
                    ForEach(Theme.iconSymbols, id: \.self) { symbol in
                        IconView(theme: theme, symbol: symbol, size: 78)
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }
                }
                .padding(.top, 110)
            }
        }
        .frame(width: 430, height: 932)
    }
}

// MARK: - Saving

enum PhotoSaver {
    static func save(_ images: [UIImage]) async -> String {
        let status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        guard status == .authorized || status == .limited else {
            return "Photos access was denied. Allow it in Settings > Theme Changer > Photos."
        }
        do {
            try await PHPhotoLibrary.shared().performChanges {
                for image in images {
                    _ = PHAssetChangeRequest.creationRequestForAsset(from: image)
                }
            }
            return "Saved \(images.count) images to Photos."
        } catch {
            return "Could not save: \(error.localizedDescription)"
        }
    }
}

// MARK: - App

@main
struct ThemeChangerApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    @AppStorage("themeID") private var themeID = Theme.all[0].id
    @State private var mode = PreviewMode.lock
    @State private var message: String?
    @State private var showHelp = false

    private var theme: Theme {
        Theme.all.first { $0.id == themeID } ?? Theme.all[0]
    }

    var body: some View {
        ZStack {
            LinearGradient(colors: theme.wallpaper, startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            ScrollView {
                VStack(spacing: 20) {
                    Text("Theme Changer")
                        .font(.largeTitle.bold())
                        .foregroundColor(.white)

                    themePicker

                    Picker("Preview", selection: $mode) {
                        ForEach(PreviewMode.allCases) { m in
                            Text(m.rawValue).tag(m)
                        }
                    }
                    .pickerStyle(.segmented)

                    PreviewScreen(theme: theme, mode: mode)
                        .scaleEffect(0.5)
                        .frame(width: 215, height: 466)
                        .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 32, style: .continuous)
                                .stroke(Color.white.opacity(0.35), lineWidth: 2)
                        )

                    actionButton("Save wallpapers (lock + home)") { saveWallpapers() }
                    actionButton("Save icon pack (12 icons)") { saveIcons() }
                    actionButton("How to apply") { showHelp = true }
                }
                .padding()
            }
        }
        .preferredColorScheme(.dark)
        .alert("Theme Changer", isPresented: Binding(
            get: { message != nil },
            set: { if !$0 { message = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(message ?? "")
        }
        .sheet(isPresented: $showHelp) {
            HelpView()
        }
    }

    private var themePicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 16) {
                ForEach(Theme.all) { t in
                    Button {
                        themeID = t.id
                    } label: {
                        VStack(spacing: 6) {
                            Circle()
                                .fill(LinearGradient(colors: t.wallpaper, startPoint: .top, endPoint: .bottom))
                                .frame(width: 54, height: 54)
                                .overlay(Circle().stroke(Color.white.opacity(0.4), lineWidth: 1))
                                .overlay(Circle().stroke(Color.white, lineWidth: t.id == themeID ? 3 : 0))
                            Text(t.name)
                                .font(.caption)
                                .foregroundColor(.white)
                        }
                    }
                }
            }
            .padding(.horizontal, 4)
        }
    }

    private func actionButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color.white.opacity(0.2), in: Capsule())
        }
    }

    @MainActor
    private func render<V: View>(_ view: V, scale: CGFloat) -> UIImage? {
        let renderer = ImageRenderer(content: view)
        renderer.scale = scale
        return renderer.uiImage
    }

    private func saveWallpapers() {
        let current = theme
        Task { @MainActor in
            let images = [false, true].compactMap { dim in
                render(WallpaperView(theme: current, dim: dim), scale: 3)
            }
            message = await PhotoSaver.save(images)
        }
    }

    private func saveIcons() {
        let current = theme
        Task { @MainActor in
            let images = Theme.iconSymbols.compactMap { symbol in
                render(IconView(theme: current, symbol: symbol, size: 256), scale: 4)
            }
            message = await PhotoSaver.save(images)
        }
    }
}

// MARK: - Help

struct HelpView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    section("Wallpapers",
                            "Tap Save wallpapers. Press and hold your lock screen, tap Customize, and choose the lighter image from Photos. For the home screen, use the darker image.")
                    section("Icons",
                            "Open the Shortcuts app and tap +. Add the Open App action and choose the app. Tap the shortcut name, then Add to Home Screen. Tap the icon, choose Choose Photo, and pick one of the saved icons. Name it and tap Add.")
                    section("Hide the original icon",
                            "Press and hold the original app icon, tap Remove App, then Remove from Home Screen. The app stays in App Library.")
                    section("Limits",
                            "iOS does not let apps change system icons, the lock screen or menus directly. Custom icons open their app through Shortcuts, so a quick banner can appear.")
                }
                .padding()
            }
            .navigationTitle("How to apply")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func section(_ title: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.headline)
            Text(text)
        }
    }
}
