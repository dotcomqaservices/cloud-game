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
                ThemeArtworkView(theme: theme, softness: softness)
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

struct ThemeCoverView: View {
    let theme: Theme

    var body: some View {
        ThemeArtworkView(theme: theme, softness: 3)
            .clipped()
    }
}

private struct ThemeArtworkView: View {
    let theme: Theme
    let softness: Double

    var body: some View {
        GeometryReader { geometry in
            if let assetName = theme.wallpaperAssetName {
                Image(assetName)
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .overlay {
                        LinearGradient(
                            stops: [
                                .init(color: theme.wallpaper[0].opacity(0.08), location: 0),
                                .init(color: .clear, location: 0.42),
                                .init(color: theme.wallpaper[2].opacity(0.3), location: 1)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    }
                    .clipped()
            } else {
                ZStack {
                    LinearGradient(
                        colors: theme.wallpaper,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    motif(in: geometry.size)
                }
                .clipped()
            }
        }
        .allowsHitTesting(false)
    }

    @ViewBuilder
    private func motif(in size: CGSize) -> some View {
        switch theme.wallpaperMotif {
        case .glow:
            Circle()
                .fill(theme.accent.opacity(0.18))
                .frame(width: size.width * 0.98, height: size.width * 0.98)
                .offset(x: size.width * 0.34, y: -size.height * 0.24)
                .blur(radius: softness)
            Circle()
                .fill(theme.iconColors[0].opacity(0.16))
                .frame(width: size.width * 1.2, height: size.width * 1.2)
                .offset(x: -size.width * 0.42, y: size.height * 0.34)
                .blur(radius: softness * 1.3)

        case .aurora:
            Ellipse()
                .fill(LinearGradient(colors: [theme.accent.opacity(0.44), theme.iconColors[0].opacity(0.08)], startPoint: .leading, endPoint: .trailing))
                .frame(width: size.width * 1.5, height: size.height * 0.34)
                .rotationEffect(.degrees(-22))
                .offset(x: -size.width * 0.06, y: -size.height * 0.18)
                .blur(radius: softness + 8)
            Ellipse()
                .fill(LinearGradient(colors: [theme.iconColors[1].opacity(0.08), theme.accent.opacity(0.32)], startPoint: .leading, endPoint: .trailing))
                .frame(width: size.width * 1.55, height: size.height * 0.28)
                .rotationEffect(.degrees(18))
                .offset(x: size.width * 0.13, y: size.height * 0.02)
                .blur(radius: softness + 12)

        case .bloom:
            ForEach(0..<3, id: \.self) { index in
                ZStack {
                    ForEach(0..<6, id: \.self) { petal in
                        Ellipse()
                            .fill(theme.accent.opacity(0.24))
                            .frame(width: size.width * 0.09, height: size.width * 0.19)
                            .offset(y: -size.width * 0.085)
                            .rotationEffect(.degrees(Double(petal) * 60))
                    }
                    Circle()
                        .fill(theme.iconColors[0].opacity(0.72))
                        .frame(width: size.width * 0.075, height: size.width * 0.075)
                }
                .frame(width: size.width * 0.28, height: size.width * 0.28)
                .position(
                    x: size.width * CGFloat([0.24, 0.78, 0.62][index]),
                    y: size.height * CGFloat([0.22, 0.46, 0.78][index])
                )
                .blur(radius: softness * 0.16)
            }

        case .orbit:
            ZStack {
                ForEach(0..<5, id: \.self) { index in
                    Circle()
                        .stroke(theme.accent.opacity(0.24 - Double(index) * 0.025), lineWidth: max(1, size.width * 0.006))
                        .frame(
                            width: size.width * (0.42 + CGFloat(index) * 0.18),
                            height: size.width * (0.42 + CGFloat(index) * 0.18)
                        )
                }
                Circle()
                    .fill(theme.accent)
                    .frame(width: size.width * 0.07, height: size.width * 0.07)
                    .offset(x: size.width * 0.18, y: -size.width * 0.1)
                Circle()
                    .fill(theme.iconColors[0])
                    .frame(width: size.width * 0.035, height: size.width * 0.035)
                    .offset(x: -size.width * 0.16, y: size.width * 0.12)
            }
            .offset(x: size.width * 0.1, y: size.height * 0.03)
            .blur(radius: softness * 0.12)

        case .dunes:
            Ellipse()
                .fill(theme.accent.opacity(0.24))
                .frame(width: size.width * 1.65, height: size.height * 0.42)
                .rotationEffect(.degrees(-8))
                .offset(x: -size.width * 0.2, y: size.height * 0.31)
            Ellipse()
                .fill(theme.iconColors[0].opacity(0.35))
                .frame(width: size.width * 1.7, height: size.height * 0.38)
                .rotationEffect(.degrees(9))
                .offset(x: size.width * 0.24, y: size.height * 0.43)
            Ellipse()
                .fill(theme.iconColors[1].opacity(0.42))
                .frame(width: size.width * 1.75, height: size.height * 0.34)
                .rotationEffect(.degrees(-5))
                .offset(x: -size.width * 0.12, y: size.height * 0.54)

        case .grid:
            Canvas { context, canvasSize in
                var path = Path()
                let spacing = max(18, canvasSize.width / 9)
                stride(from: 0, through: canvasSize.width, by: spacing).forEach { x in
                    path.move(to: CGPoint(x: x, y: 0))
                    path.addLine(to: CGPoint(x: x, y: canvasSize.height))
                }
                stride(from: 0, through: canvasSize.height, by: spacing).forEach { y in
                    path.move(to: CGPoint(x: 0, y: y))
                    path.addLine(to: CGPoint(x: canvasSize.width, y: y))
                }
                context.stroke(path, with: .color(theme.accent.opacity(0.2)), lineWidth: 1)
            }
            Circle()
                .fill(theme.accent.opacity(0.48))
                .frame(width: size.width * 0.18, height: size.width * 0.18)
                .blur(radius: softness + 4)
                .offset(x: size.width * 0.25, y: -size.height * 0.2)

        case .clouds:
            ForEach(0..<4, id: \.self) { index in
                Circle()
                    .fill(theme.accent.opacity(0.2))
                    .frame(width: size.width * (0.42 + CGFloat(index % 2) * 0.12))
                    .position(
                        x: size.width * CGFloat([0.15, 0.82, 0.34, 0.68][index]),
                        y: size.height * CGFloat([0.2, 0.36, 0.68, 0.82][index])
                    )
                    .blur(radius: softness + 10)
            }

        case .waves:
            ForEach(0..<5, id: \.self) { index in
                Ellipse()
                    .stroke(theme.accent.opacity(0.2 + Double(index) * 0.035), lineWidth: max(1, size.width * 0.008))
                    .frame(width: size.width * (0.58 + CGFloat(index) * 0.24), height: size.height * (0.18 + CGFloat(index) * 0.06))
                    .rotationEffect(.degrees(-18))
                    .offset(x: size.width * 0.06, y: size.height * (0.14 + CGFloat(index) * 0.06))
            }

        case .prism:
            ForEach(0..<4, id: \.self) { index in
                RoundedRectangle(cornerRadius: size.width * 0.08, style: .continuous)
                    .stroke(theme.accent.opacity(0.16 + Double(index) * 0.04), lineWidth: max(2, size.width * 0.018))
                    .frame(width: size.width * (0.48 + CGFloat(index) * 0.22), height: size.height * (0.22 + CGFloat(index) * 0.16))
                    .rotationEffect(.degrees(Double(index) * 17 - 25))
                    .offset(x: size.width * CGFloat(index % 2 == 0 ? -0.16 : 0.16), y: size.height * 0.04)
            }
        }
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
            case .neon:
                RoundedRectangle(cornerRadius: size * 0.22, style: .continuous)
                    .fill(Color.black.opacity(0.34))
                    .frame(width: size * 0.78, height: size * 0.78)
                RoundedRectangle(cornerRadius: size * 0.22, style: .continuous)
                    .stroke(theme.accent.opacity(0.85), lineWidth: max(1, size * 0.035))
                    .frame(width: size * 0.78, height: size * 0.78)
                    .shadow(color: theme.accent.opacity(0.7), radius: size * 0.12)
                glyph.shadow(color: theme.accent.opacity(0.9), radius: size * 0.16)
            case .glossy:
                RoundedRectangle(cornerRadius: size * 0.23, style: .continuous)
                    .fill(LinearGradient(colors: theme.iconColors, startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: size * 0.93, height: size * 0.93)
                    .shadow(color: theme.iconColors[1].opacity(0.42), radius: size * 0.09, y: size * 0.05)
                RoundedRectangle(cornerRadius: size * 0.23, style: .continuous)
                    .stroke(Color.white.opacity(0.38), lineWidth: max(1, size * 0.018))
                    .frame(width: size * 0.93, height: size * 0.93)
                RoundedRectangle(cornerRadius: size * 0.2, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color.white.opacity(0.42), Color.white.opacity(0.06), .clear],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: size * 0.82, height: size * 0.38)
                    .clipShape(RoundedRectangle(cornerRadius: size * 0.2, style: .continuous))
                    .offset(y: -size * 0.22)
                Circle()
                    .fill(Color.white.opacity(0.46))
                    .frame(width: size * 0.055, height: size * 0.055)
                    .offset(x: size * 0.31, y: -size * 0.31)
                glyph.shadow(color: Color.black.opacity(0.3), radius: size * 0.04, y: size * 0.035)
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
