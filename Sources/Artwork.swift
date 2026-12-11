import SwiftUI
import UIKit
import Photos

// MARK: - Background

struct ThemeBackground: View {
    let theme: Theme

    var body: some View {
        LinearGradient(colors: theme.wallpaper, startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
    }
}

// MARK: - Artwork (rendered to images, so no environment objects here)

struct WallpaperView: View {
    let theme: Theme
    let style: WallpaperStyle
    let dim: Double
    let softness: Double

    var body: some View {
        ZStack {
            switch style {
            case .solid:
                theme.wallpaper[1]
            case .gradient:
                LinearGradient(colors: theme.wallpaper, startPoint: .top, endPoint: .bottom)
                Circle()
                    .fill(theme.accent.opacity(0.16))
                    .frame(width: 420, height: 420)
                    .offset(x: 150, y: -250)
                    .blur(radius: CGFloat(softness))
                Circle()
                    .fill(theme.accent.opacity(0.10))
                    .frame(width: 520, height: 520)
                    .offset(x: -170, y: 280)
                    .blur(radius: CGFloat(softness) * 1.3)
            case .circles:
                LinearGradient(colors: theme.wallpaper, startPoint: .top, endPoint: .bottom)
                ZStack {
                    ForEach(0..<6, id: \.self) { i in
                        Circle()
                            .stroke(theme.accent.opacity(0.24 - Double(i) * 0.03), lineWidth: 3)
                            .frame(width: 160 + CGFloat(i) * 130, height: 160 + CGFloat(i) * 130)
                    }
                }
                .offset(y: 180)
                .blur(radius: CGFloat(softness) / 8)
            }
            Color.black.opacity(dim)
        }
        .frame(width: 430, height: 932)
        .clipped()
    }
}

struct IconView: View {
    let theme: Theme
    let symbol: String
    let size: CGFloat
    let style: IconStyle
    let glyphScale: CGFloat

    private var glyph: some View {
        Image(systemName: symbol)
            .font(.system(size: size * glyphScale, weight: .semibold))
            .foregroundColor(.white)
    }

    var body: some View {
        ZStack {
            LinearGradient(colors: theme.iconColors, startPoint: .topLeading, endPoint: .bottomTrailing)
            switch style {
            case .plain:
                glyph
            case .circle:
                Circle()
                    .fill(Color.white.opacity(0.18))
                    .frame(width: size * 0.74, height: size * 0.74)
                glyph
            case .tile:
                RoundedRectangle(cornerRadius: size * 0.2, style: .continuous)
                    .fill(Color.white.opacity(0.18))
                    .frame(width: size * 0.68, height: size * 0.68)
                glyph
            }
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Preview (uses the live options)

struct PreviewScreen: View {
    @EnvironmentObject var model: AppModel
    let theme: Theme
    let mode: PreviewMode
    let scale: CGFloat

    private let columns = Array(repeating: GridItem(.fixed(78), spacing: 24), count: 4)

    var body: some View {
        screen
            .scaleEffect(scale)
            .frame(width: 430 * scale, height: 932 * scale)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(Color.white.opacity(0.35), lineWidth: 2)
            )
    }

    private var screen: some View {
        ZStack(alignment: .top) {
            WallpaperView(
                theme: theme,
                style: model.wallpaperStyle,
                dim: mode == .home ? model.homeDim : model.lockDim,
                softness: model.softness
            )
            content
        }
        .frame(width: 430, height: 932)
    }

    @ViewBuilder
    private var content: some View {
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
                ForEach(Array(model.selectedSymbols.prefix(20)), id: \.self) { symbol in
                    IconView(theme: theme, symbol: symbol, size: 78,
                             style: model.iconStyle, glyphScale: CGFloat(model.glyphScale))
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
            }
            .padding(.top, 110)
        }
    }
}

// MARK: - Rendering and saving

@MainActor
enum Renderer {
    static func image<V: View>(_ view: V, scale: CGFloat) -> UIImage? {
        let renderer = ImageRenderer(content: view)
        renderer.scale = scale
        return renderer.uiImage
    }

    static func wallpaper(_ model: AppModel, home: Bool) -> UIImage? {
        image(
            WallpaperView(
                theme: model.theme,
                style: model.wallpaperStyle,
                dim: home ? model.homeDim : model.lockDim,
                softness: model.softness
            ),
            scale: 3
        )
    }

    static func icons(_ model: AppModel) -> [UIImage] {
        model.selectedSymbols.compactMap { symbol in
            image(
                IconView(theme: model.theme, symbol: symbol, size: 256,
                         style: model.iconStyle, glyphScale: CGFloat(model.glyphScale)),
                scale: 4
            )
        }
    }
}

enum PhotoSaver {
    static func save(_ images: [UIImage]) async -> String {
        guard !images.isEmpty else { return "Nothing to save." }
        let status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        guard status == .authorized || status == .limited else {
            return "Photos access was denied. Allow it in Settings > Dotcom Themes > Photos."
        }
        do {
            try await PHPhotoLibrary.shared().performChanges {
                for image in images {
                    _ = PHAssetChangeRequest.creationRequestForAsset(from: image)
                }
            }
            return "Saved \(images.count) image\(images.count == 1 ? "" : "s") to Photos."
        } catch {
            return "Could not save: \(error.localizedDescription)"
        }
    }
}
