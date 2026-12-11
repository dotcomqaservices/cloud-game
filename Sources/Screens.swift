import SwiftUI

// MARK: - Shared UI

struct ActionButton: View {
    let title: String
    let action: () -> Void
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color.white.opacity(isEnabled ? 0.2 : 0.08), in: Capsule())
        }
    }
}

struct SliderRow: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let valueText: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title)
                Spacer()
                Text(valueText).foregroundColor(Color.white.opacity(0.7))
            }
            .font(.subheadline)
            Slider(value: $value, in: range)
        }
    }
}

extension View {
    func card() -> some View {
        self
            .padding()
            .background(Color.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

// MARK: - Root

struct RootView: View {
    @EnvironmentObject var model: AppModel

    var body: some View {
        TabView {
            ThemesTab()
                .tabItem { Label("Themes", systemImage: "paintpalette.fill") }
            WallpapersTab()
                .tabItem { Label("Wallpapers", systemImage: "photo.fill") }
            IconsTab()
                .tabItem { Label("Icons", systemImage: "square.grid.2x2.fill") }
            SettingsTab()
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }
        }
        .tint(.white)
        .alert("Dotcom Themes", isPresented: Binding(
            get: { model.message != nil },
            set: { if !$0 { model.message = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(model.message ?? "")
        }
    }
}

// MARK: - Themes tab

struct ThemesTab: View {
    @EnvironmentObject var model: AppModel
    @State private var showBuilder = false

    private let columns = [GridItem(.adaptive(minimum: 96), spacing: 14)]

    var body: some View {
        NavigationStack {
            ZStack {
                ThemeBackground(theme: model.theme)
                ScrollView {
                    VStack(spacing: 20) {
                        HStack(spacing: 16) {
                            PreviewScreen(theme: model.theme, mode: .lock, scale: 0.38)
                            PreviewScreen(theme: model.theme, mode: .home, scale: 0.38)
                        }

                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(model.allThemes) { t in
                                themeCard(t)
                            }
                        }

                        ActionButton(title: "Create custom theme") { showBuilder = true }

                        if !model.customThemes.isEmpty {
                            Text("Touch and hold a custom theme to delete it.")
                                .font(.footnote)
                                .foregroundColor(Color.white.opacity(0.7))
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Dotcom Themes")
            .sheet(isPresented: $showBuilder) {
                ThemeBuilderView(base: model.theme)
                    .environmentObject(model)
            }
        }
    }

    private func themeCard(_ t: Theme) -> some View {
        Button {
            model.selectedID = t.id
        } label: {
            VStack(spacing: 6) {
                Circle()
                    .fill(LinearGradient(colors: t.wallpaper, startPoint: .top, endPoint: .bottom))
                    .frame(width: 56, height: 56)
                    .overlay(Circle().stroke(Color.white.opacity(0.4), lineWidth: 1))
                    .overlay(Circle().stroke(Color.white, lineWidth: t.id == model.selectedID ? 3 : 0))
                Text(t.name)
                    .font(.caption)
                    .foregroundColor(.white)
                    .lineLimit(1)
            }
        }
        .contextMenu {
            if t.isCustom {
                Button(role: .destructive) {
                    model.deleteCustom(t)
                } label: {
                    Label("Delete theme", systemImage: "trash")
                }
            }
        }
    }
}

// MARK: - Custom theme builder

struct ThemeBuilderView: View {
    @EnvironmentObject var model: AppModel
    @Environment(\.dismiss) private var dismiss

    @State private var name = "My Theme"
    @State private var top: Color
    @State private var middle: Color
    @State private var bottom: Color
    @State private var iconA: Color
    @State private var iconB: Color
    @State private var accent: Color

    init(base: Theme) {
        _top = State(initialValue: base.wallpaper[0])
        _middle = State(initialValue: base.wallpaper[1])
        _bottom = State(initialValue: base.wallpaper[2])
        _iconA = State(initialValue: base.iconColors[0])
        _iconB = State(initialValue: base.iconColors[1])
        _accent = State(initialValue: base.accent)
    }

    private func makeTheme(id: String) -> Theme {
        Theme(id, name.trimmingCharacters(in: .whitespaces),
              wallpaper: [top.hexValue, middle.hexValue, bottom.hexValue],
              icon: [iconA.hexValue, iconB.hexValue],
              accent: accent.hexValue)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Name") {
                    TextField("Theme name", text: $name)
                }
                Section("Preview") {
                    HStack {
                        Spacer()
                        PreviewScreen(theme: makeTheme(id: "draft"), mode: .lock, scale: 0.3)
                        PreviewScreen(theme: makeTheme(id: "draft"), mode: .home, scale: 0.3)
                        Spacer()
                    }
                }
                Section("Wallpaper colors") {
                    ColorPicker("Top", selection: $top, supportsOpacity: false)
                    ColorPicker("Middle", selection: $middle, supportsOpacity: false)
                    ColorPicker("Bottom", selection: $bottom, supportsOpacity: false)
                }
                Section("Icon colors") {
                    ColorPicker("Start", selection: $iconA, supportsOpacity: false)
                    ColorPicker("End", selection: $iconB, supportsOpacity: false)
                }
                Section("Glow and circles") {
                    ColorPicker("Accent", selection: $accent, supportsOpacity: false)
                }
            }
            .navigationTitle("New theme")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        model.addCustom(makeTheme(id: "custom-" + UUID().uuidString))
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}

// MARK: - Wallpapers tab

struct WallpapersTab: View {
    @EnvironmentObject var model: AppModel
    @State private var mode = PreviewMode.lock

    var body: some View {
        NavigationStack {
            ZStack {
                ThemeBackground(theme: model.theme)
                ScrollView {
                    VStack(spacing: 18) {
                        Picker("Preview", selection: $mode) {
                            ForEach(PreviewMode.allCases) { m in
                                Text(m.rawValue).tag(m)
                            }
                        }
                        .pickerStyle(.segmented)

                        PreviewScreen(theme: model.theme, mode: mode, scale: 0.5)

                        VStack(alignment: .leading, spacing: 14) {
                            Picker("Style", selection: $model.wallpaperStyle) {
                                ForEach(WallpaperStyle.allCases) { s in
                                    Text(s.rawValue).tag(s)
                                }
                            }
                            .pickerStyle(.segmented)

                            SliderRow(title: "Lock screen darkness", value: $model.lockDim,
                                      range: 0...0.6, valueText: "\(Int(model.lockDim * 100))%")
                            SliderRow(title: "Home screen darkness", value: $model.homeDim,
                                      range: 0...0.6, valueText: "\(Int(model.homeDim * 100))%")
                            SliderRow(title: "Glow softness", value: $model.softness,
                                      range: 0...60, valueText: "\(Int(model.softness))")
                                .disabled(model.wallpaperStyle == .solid)
                        }
                        .card()

                        ActionButton(title: mode == .lock ? "Save lock wallpaper" : "Save home wallpaper") {
                            model.saveWallpapers([mode == .home])
                        }
                        ActionButton(title: "Save both wallpapers") {
                            model.saveWallpapers([false, true])
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Wallpapers")
        }
    }
}

// MARK: - Icons tab

struct IconsTab: View {
    @EnvironmentObject var model: AppModel

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 4)

    var body: some View {
        NavigationStack {
            ZStack {
                ThemeBackground(theme: model.theme)
                ScrollView {
                    VStack(spacing: 18) {
                        PreviewScreen(theme: model.theme, mode: .home, scale: 0.5)

                        VStack(alignment: .leading, spacing: 14) {
                            Picker("Icon style", selection: $model.iconStyle) {
                                ForEach(IconStyle.allCases) { s in
                                    Text(s.rawValue).tag(s)
                                }
                            }
                            .pickerStyle(.segmented)

                            SliderRow(title: "Symbol size", value: $model.glyphScale,
                                      range: 0.3...0.62, valueText: "\(Int(model.glyphScale * 100))%")
                        }
                        .card()

                        VStack(alignment: .leading, spacing: 12) {
                            Text("Choose icons to save")
                                .font(.headline)
                            LazyVGrid(columns: columns, spacing: 12) {
                                ForEach(Theme.symbolCatalog, id: \.self) { symbol in
                                    symbolCell(symbol)
                                }
                            }
                        }
                        .card()

                        ActionButton(title: "Save \(model.selectedSymbols.count) icons") {
                            model.saveIcons()
                        }
                        .disabled(model.selectedSymbols.isEmpty)
                    }
                    .padding()
                }
            }
            .navigationTitle("Icons")
        }
    }

    private func symbolCell(_ symbol: String) -> some View {
        let selected = model.selectedSymbols.contains(symbol)
        return Button {
            model.toggleSymbol(symbol)
        } label: {
            IconView(theme: model.theme, symbol: symbol, size: 64,
                     style: model.iconStyle, glyphScale: CGFloat(model.glyphScale))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .opacity(selected ? 1 : 0.35)
                .overlay(alignment: .topTrailing) {
                    if selected {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.white)
                            .background(Circle().fill(Color.green))
                            .offset(x: 4, y: -4)
                    }
                }
        }
    }
}

// MARK: - Settings tab

struct SettingsTab: View {
    @EnvironmentObject var model: AppModel
    @State private var confirmReset = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    NavigationLink("How to apply") { HelpView() }
                }
                Section {
                    Button("Reset wallpaper and icon options", role: .destructive) {
                        confirmReset = true
                    }
                }
                Section("About") {
                    LabeledContent("Version",
                                   value: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                    Text("iOS does not let apps change system icons, the lock screen or menus directly. Dotcom Themes makes the wallpapers and icons, and you apply them yourself.")
                        .font(.footnote)
                }
            }
            .scrollContentBackground(.hidden)
            .background(ThemeBackground(theme: model.theme))
            .navigationTitle("Settings")
            .confirmationDialog("Reset all options?", isPresented: $confirmReset, titleVisibility: .visible) {
                Button("Reset", role: .destructive) { model.resetOptions() }
            }
        }
    }
}

// MARK: - Help

struct HelpView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                section("Wallpapers",
                        "On the Wallpapers tab, tap a save button. Then press and hold your lock screen, tap Customize, and choose the image from Photos. Do the same on the home screen with the home wallpaper.")
                section("Icons",
                        "On the Icons tab, choose the icons and tap Save. Open the Shortcuts app and tap +. Add the Open App action and choose the app. Tap the shortcut name, then Add to Home Screen. Tap the icon, choose Choose Photo, and pick one of the saved icons. Name it and tap Add.")
                section("Hide the original icon",
                        "Press and hold the original app icon, tap Remove App, then Remove from Home Screen. The app stays in App Library.")
                section("Limits",
                        "Custom icons open their app through Shortcuts, so a quick banner can appear.")
            }
            .padding()
        }
        .navigationTitle("How to apply")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func section(_ title: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.headline)
            Text(text)
        }
    }
}
