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
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            ThemesTab()
                .tabItem { Label("Themes", systemImage: "paintpalette.fill") }
                .tag(0)
            WallpapersTab()
                .tabItem { Label("Wallpapers", systemImage: "photo.fill") }
                .tag(1)
            IconsTab()
                .tabItem { Label("Icons", systemImage: "square.grid.2x2.fill") }
                .tag(2)
            PetTab()
                .tabItem { Label("Pet", systemImage: "pawprint.fill") }
                .tag(3)
            SettingsTab()
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }
                .tag(4)
        }
        .tint(.white)
        .onOpenURL { url in
            if url.host == "pet" {
                selectedTab = 3
            }
        }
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
    @State private var searchText = ""
    @State private var selectedCategory = "All"

    private let columns = [GridItem(.adaptive(minimum: 96), spacing: 14)]

    private var visibleThemes: [Theme] {
        model.allThemes.filter { theme in
            let matchesCategory = selectedCategory == "All" || theme.category == selectedCategory
            let matchesSearch = searchText.isEmpty ||
                theme.name.localizedCaseInsensitiveContains(searchText)
            return matchesCategory && matchesSearch
        }
    }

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

                        VStack(spacing: 8) {
                            ActionButton(title: "Save complete theme to Photos") {
                                model.saveCompleteTheme()
                            }
                            Text("Exports both wallpapers and your selected icons. iOS requires manual setup afterward.")
                                .font(.footnote)
                                .foregroundStyle(.white.opacity(0.72))
                                .multilineTextAlignment(.center)
                        }

                        TextField("Search themes", text: $searchText)
                            .textFieldStyle(.plain)
                            .padding(12)
                            .background(Color.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(Theme.themeCategories, id: \.self) { category in
                                    Button {
                                        selectedCategory = category
                                    } label: {
                                        Text(category)
                                            .font(.subheadline.weight(.semibold))
                                            .padding(.horizontal, 14)
                                            .padding(.vertical, 9)
                                            .background(
                                                selectedCategory == category ? Color.white.opacity(0.24) : Color.white.opacity(0.09),
                                                in: Capsule()
                                            )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }

                        HStack {
                            Text("Theme library")
                                .font(.title3.bold())
                            Spacer()
                            Text("\(visibleThemes.count) styles")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.7))
                        }

                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(visibleThemes) { t in
                                themeCard(t)
                            }
                        }
                        .animation(.easeInOut(duration: 0.18), value: visibleThemes.map(\.id))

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
            VStack(alignment: .leading, spacing: 8) {
                ZStack(alignment: .bottomLeading) {
                    ThemeCoverView(theme: t)
                        .frame(height: 76)
                    Image(systemName: "sparkles")
                        .font(.title3)
                        .foregroundStyle(t.accent)
                        .padding(10)
                    HStack(spacing: -5) {
                        ForEach(["camera.fill", "message.fill", "gearshape.fill"], id: \.self) { symbol in
                            IconView(theme: t, symbol: symbol, size: 30, style: .liquidGlass, glyphScale: 0.4)
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .stroke(Color.white.opacity(0.72), lineWidth: 1)
                                }
                        }
                    }
                    .padding(6)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                    if t.id == model.selectedID {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.white)
                            .padding(8)
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                Text(t.name)
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                Text(t.category)
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.7))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(8)
            .background(Color.white.opacity(0.09), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(t.name), \(t.category)\(t.id == model.selectedID ? ", selected" : "")")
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

                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text("Wallpaper collection")
                                    .font(.headline)
                                Spacer()
                                Text("\(model.allThemes.count) designs")
                                    .font(.caption)
                                    .foregroundStyle(.white.opacity(0.7))
                            }
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    ForEach(model.allThemes) { theme in
                                        Button {
                                            model.selectedID = theme.id
                                        } label: {
                                            VStack(alignment: .leading, spacing: 6) {
                                                ThemeCoverView(theme: theme)
                                                .overlay(alignment: .topTrailing) {
                                                    if theme.id == model.selectedID {
                                                        Image(systemName: "checkmark.circle.fill")
                                                            .foregroundStyle(.white)
                                                            .padding(8)
                                                    }
                                                }
                                                .frame(width: 132, height: 74)
                                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                                Text(theme.name)
                                                    .font(.caption.weight(.semibold))
                                                    .foregroundStyle(.white)
                                                    .lineLimit(1)
                                            }
                                            .frame(width: 132, alignment: .leading)
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                                .padding(.vertical, 2)
                            }
                        }
                        .card()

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
    @State private var selectedCollection = Theme.iconCollections[0].name
    @State private var showSetupGuide = false

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 4)

    private var activeCollection: IconCollection {
        Theme.iconCollections.first { $0.name == selectedCollection } ?? Theme.iconCollections[0]
    }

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
                            .pickerStyle(.menu)

                            SliderRow(title: "Symbol size", value: $model.glyphScale,
                                      range: 0.3...0.62, valueText: "\(Int(model.glyphScale * 100))%")
                        }
                        .card()

                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("Icon pack library")
                                    .font(.headline)
                                Spacer()
                                Text("\(model.selectedSymbols.count) selected")
                                    .font(.caption)
                                    .foregroundStyle(.white.opacity(0.7))
                            }

                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(Theme.iconCollections) { collection in
                                        Button {
                                            selectedCollection = collection.name
                                        } label: {
                                            Text(collection.name)
                                                .font(.caption.weight(.semibold))
                                                .padding(.horizontal, 12)
                                                .padding(.vertical, 8)
                                                .background(
                                                    selectedCollection == collection.name
                                                        ? Color.white.opacity(0.24)
                                                        : Color.white.opacity(0.09),
                                                    in: Capsule()
                                                )
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }

                            Text("Choose icons in \(activeCollection.name)")
                                .font(.subheadline.weight(.semibold))
                                .padding(.top, 2)
                            LazyVGrid(columns: columns, spacing: 12) {
                                ForEach(activeCollection.symbols, id: \.self) { symbol in
                                    symbolCell(symbol)
                                }
                            }

                            ActionButton(title: "Add \(activeCollection.name) collection") {
                                model.addIconCollection(activeCollection)
                            }
                            ActionButton(title: "Icon setup guide") {
                                showSetupGuide = true
                            }
                        }
                        .card()

                        VStack(alignment: .leading, spacing: 12) {
                            Text("Your saved icon pack")
                                .font(.headline)
                            Text("Save the selected \(model.selectedSymbols.count) images to Photos, then follow the setup guide to assign them with Shortcuts.")
                                .font(.subheadline)
                                .foregroundStyle(.white.opacity(0.78))
                            ActionButton(title: "Save \(model.selectedSymbols.count) icons") {
                                model.saveIcons()
                            }
                            .disabled(model.selectedSymbols.isEmpty)
                        }
                        .card()
                    }
                    .padding()
                }
            }
            .navigationTitle("Icons")
            .sheet(isPresented: $showSetupGuide) {
                IconSetupWizardView()
            }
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

// MARK: - Digital pet

struct PetTab: View {
    @EnvironmentObject var model: AppModel
    @State private var nameUpdateTask: Task<Void, Never>?

    var body: some View {
        NavigationStack {
            ZStack {
                ThemeBackground(theme: model.theme)
                ScrollView {
                    VStack(spacing: 18) {
                        VStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(model.theme.accent.opacity(0.17))
                                    .frame(width: 148, height: 148)
                                Circle()
                                    .stroke(model.theme.accent.opacity(0.45), lineWidth: 1)
                                    .frame(width: 148, height: 148)
                                Image(systemName: "pawprint.fill")
                                    .font(.system(size: 64, weight: .medium))
                                    .foregroundStyle(model.theme.accent)
                            }
                            Text(model.petName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                 ? "Your Theme Pet" : model.petName)
                                .font(.title2.bold())
                            Text(model.petMood)
                                .font(.subheadline)
                                .foregroundStyle(.white.opacity(0.75))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 22)
                        .background(Color.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 24))

                        VStack(alignment: .leading, spacing: 14) {
                            Text("Give your pet a name")
                                .font(.headline)
                            TextField("Pet name", text: $model.petName)
                                .textFieldStyle(.roundedBorder)
                                .textInputAutocapitalization(.words)

                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text("Happiness")
                                    Spacer()
                                    Text("\(model.petHappiness)%")
                                }
                                ProgressView(value: Double(model.petHappiness), total: 100)
                                    .tint(model.theme.accent)
                            }
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text("Energy")
                                    Spacer()
                                    Text("\(model.petEnergy)%")
                                }
                                ProgressView(value: Double(model.petEnergy), total: 100)
                                    .tint(.mint)
                            }
                        }
                        .card()

                        HStack(spacing: 12) {
                            ActionButton(title: "Feed a snack") { model.feedPet() }
                            ActionButton(title: "Play together") { model.playWithPet() }
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Label("Take \(model.petName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "your pet" : model.petName) with you",
                                  systemImage: "square.grid.2x2")
                                .font(.headline)
                            Text("Add the Theme Pet widget to your Home Screen or Lock Screen. It updates with your pet’s mood and the colors of your selected theme.")
                                .font(.subheadline)
                                .foregroundStyle(.white.opacity(0.78))
                        }
                        .card()
                    }
                    .padding()
                }
            }
            .navigationTitle("Theme Pet")
            .onChange(of: model.petName) { _ in
                nameUpdateTask?.cancel()
                nameUpdateTask = Task { @MainActor in
                    try? await Task.sleep(nanoseconds: 500_000_000)
                    guard !Task.isCancelled else { return }
                    model.refreshWidget()
                }
            }
            .onDisappear { model.refreshWidget() }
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
                    NavigationLink("Icon setup guide") { IconSetupWizardView() }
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

// MARK: - Icon setup wizard

private struct IconSetupStep: Identifiable {
    let number: Int
    let title: String
    let detail: String
    let symbol: String
    var id: Int { number }
}

struct IconSetupWizardView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dismiss) private var dismiss
    @State private var currentStep = 0

    private let steps = [
        IconSetupStep(
            number: 1,
            title: "Choose your icon pack",
            detail: "Open the Icons tab, browse a collection, and select the icons you want. Tap Save icons to add the finished designs to Photos.",
            symbol: "square.grid.2x2.fill"
        ),
        IconSetupStep(
            number: 2,
            title: "Create an app shortcut",
            detail: "Open Apple’s Shortcuts app, tap +, choose Add Action, search for Open App, and select the app you want to customize.",
            symbol: "arrow.triangle.branch"
        ),
        IconSetupStep(
            number: 3,
            title: "Add the custom icon",
            detail: "Open the shortcut’s details, choose Add to Home Screen, tap the icon preview, choose Photo, and select the matching image from Photos. Give it a name, then tap Add.",
            symbol: "plus.square.on.square"
        ),
        IconSetupStep(
            number: 4,
            title: "Finish your Home Screen",
            detail: "To hide the original icon, choose Remove from Home Screen—not Delete App. You can also save a matching wallpaper from the Wallpapers tab. iOS requires Shortcuts for custom app icons.",
            symbol: "checkmark.circle.fill"
        )
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                ThemeBackground(theme: model.theme)
                VStack(spacing: 22) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Step \(currentStep + 1) of \(steps.count)")
                                .font(.subheadline.weight(.semibold))
                            Spacer()
                            Text("\(model.selectedSymbols.count) icons selected")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.7))
                        }
                        ProgressView(value: Double(currentStep + 1), total: Double(steps.count))
                            .tint(model.theme.accent)
                    }
                    .padding(.top)

                    Spacer(minLength: 12)

                    VStack(spacing: 18) {
                        Image(systemName: steps[currentStep].symbol)
                            .font(.system(size: 44, weight: .medium))
                            .foregroundStyle(model.theme.accent)
                            .frame(width: 92, height: 92)
                            .background(model.theme.accent.opacity(0.15), in: Circle())
                        Text(steps[currentStep].title)
                            .font(.title2.bold())
                            .multilineTextAlignment(.center)
                        Text(steps[currentStep].detail)
                            .font(.body)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(.white.opacity(0.82))
                    }
                    .padding(22)
                    .frame(maxWidth: .infinity)
                    .background(Color.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 24))

                    Spacer(minLength: 12)

                    HStack(spacing: 14) {
                        Button("Back") {
                            currentStep = max(0, currentStep - 1)
                        }
                        .buttonStyle(.bordered)
                        .disabled(currentStep == 0)

                        ActionButton(title: currentStep == steps.count - 1 ? "Done" : "Next step") {
                            if currentStep == steps.count - 1 {
                                dismiss()
                            } else {
                                currentStep += 1
                            }
                        }
                    }
                    .padding(.bottom)
                }
                .padding()
            }
            .navigationTitle("Icon setup")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }
}
