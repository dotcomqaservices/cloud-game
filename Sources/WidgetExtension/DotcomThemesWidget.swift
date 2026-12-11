import SwiftUI
import WidgetKit

private struct PetEntry: TimelineEntry {
    let date: Date
    let snapshot: AppSnapshot
}

private struct PetProvider: TimelineProvider {
    func placeholder(in context: Context) -> PetEntry {
        PetEntry(date: .now, snapshot: .placeholder)
    }

    func getSnapshot(in context: Context, completion: @escaping (PetEntry) -> Void) {
        completion(PetEntry(date: .now, snapshot: context.isPreview ? .placeholder : .load()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PetEntry>) -> Void) {
        let entry = PetEntry(date: .now, snapshot: .load())
        completion(Timeline(entries: [entry], policy: .after(.now.addingTimeInterval(60 * 30))))
    }
}

private struct PetWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: PetEntry

    private var snapshot: AppSnapshot { entry.snapshot }

    var body: some View {
        Group {
            switch family {
            case .accessoryInline:
                Text("\(snapshot.petName) · \(snapshot.petMood)")
            case .accessoryCircular:
                Image(systemName: "pawprint.fill")
                    .font(.title3)
                    .widgetAccentable()
            case .accessoryRectangular:
                HStack(spacing: 8) {
                    Image(systemName: "pawprint.fill").widgetAccentable()
                    VStack(alignment: .leading, spacing: 2) {
                        Text(snapshot.petName).font(.headline)
                        Text(snapshot.petMood).font(.caption)
                    }
                }
            default:
                homeScreenWidget
            }
        }
        .widgetURL(URL(string: "dotcomthemes://pet"))
    }

    private var homeScreenWidget: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(Color(hex: snapshot.accentColor).opacity(0.18))
                Image(systemName: "pawprint.fill")
                    .font(.system(size: 30, weight: .medium))
                    .foregroundStyle(Color(hex: snapshot.accentColor))
            }
            .frame(width: 58, height: 58)

            VStack(alignment: .leading, spacing: 5) {
                Text(snapshot.petName)
                    .font(.headline)
                    .lineLimit(1)
                Text(snapshot.petMood)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.78))
                Text(snapshot.themeName)
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.68))
                    .lineLimit(1)
                ProgressView(value: Double(snapshot.petHappiness), total: 100)
                    .tint(Color(hex: snapshot.accentColor))
            }
            Spacer(minLength: 0)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background {
            LinearGradient(
                colors: snapshot.wallpaperColors.map { Color(hex: $0) },
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
}

private extension Color {
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}

struct DotcomThemesWidget: Widget {
    let kind = "DotcomThemesPetWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: PetProvider()) { entry in
            PetWidgetView(entry: entry)
        }
        .configurationDisplayName("Theme Pet")
        .description("Keep your little companion and current theme close.")
        .supportedFamilies([
            .systemSmall,
            .systemMedium,
            .accessoryInline,
            .accessoryCircular,
            .accessoryRectangular
        ])
    }
}

@main
struct DotcomThemesWidgetBundle: WidgetBundle {
    var body: some Widget {
        DotcomThemesWidget()
    }
}
