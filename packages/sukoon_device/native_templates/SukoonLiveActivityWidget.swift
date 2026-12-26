// Sukoon UI v21 — iOS Widget Extension template: Live Activity +
// Dynamic Island for now-playing (compact / minimal / expanded +
// lock-screen card with square art).
//
// COPY-IN TEMPLATE (not compiled in this repo — no Swift toolchain):
// 1. Xcode: File > New > Target > Widget Extension, check
//    "Include Live Activity". Name it e.g. SukoonWidgets.
// 2. Add this file to the WIDGET EXTENSION target (not the app).
// 3. SukoonMusicAttributes must be visible to BOTH targets with an
//    identical Codable shape: either add SukoonNowPlaying.swift's
//    attributes struct to both targets' membership (recommended —
//    one source of truth, then delete the copy below), or keep the
//    duplicate below byte-identical in fields.
// 4. App target: enable Live Activities (Info.plist
//    NSSupportsLiveActivities = YES) + Audio background mode.
// 5. Square art: a Live Activity cannot receive a UIImage in its
//    ContentState. Ship art as an asset in the extension, or write
//    the current artwork into the shared App Group container and
//    load it here (see SukoonArtView). The gradient + petal
//    placeholder below is the no-art fallback, never a fake photo.
//
// Honest limits: iOS owns the Dynamic Island shapes, sizes and the
// lock-screen card frame; apps fill the regions. No custom fonts
// beyond bundled ones, no video, updates are rate-limited by the
// system (ActivityKit budget) — update on track/state change, not
// every second; use the progress timer style for the scrubber.
import ActivityKit
import SwiftUI
import WidgetKit

// Keep identical to SukoonNowPlaying.swift (see step 3 above).
struct SukoonMusicAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var title: String
        var artist: String
        var isPlaying: Bool
        var progress: Double // 0...1
        var queueTitle: String = ""
        var playbackSpeed: Double = 1.0
        var shuffle: Bool = false
        var repeatMode: String = "off" // off | all | one
    }
    var album: String
}

private let sukoonSage = Color(red: 0.243, green: 0.361, blue: 0.282) // #3E5C48
private let sukoonGold = Color(red: 0.788, green: 0.659, blue: 0.416) // #C9A86A
private let sukoonInk = Color(red: 0.086, green: 0.141, blue: 0.110) // #16241C

/// Square album art: App Group file if present, else the calm
/// sage-to-gold petal placeholder.
struct SukoonArtView: View {
    var size: CGFloat

    var body: some View {
        Group {
            if let image = Self.sharedArtwork() {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                ZStack {
                    LinearGradient(
                        colors: [sukoonSage, sukoonInk],
                        startPoint: .topLeading, endPoint: .bottomTrailing)
                    Image(systemName: "leaf.fill")
                        .foregroundStyle(sukoonGold)
                        .font(.system(size: size * 0.42))
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.22))
    }

    /// The app writes the current square artwork to
    /// <AppGroup>/sukoon_now_playing_art.jpg on each track change.
    private static func sharedArtwork() -> UIImage? {
        guard let container = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: "group.com.sukoon.app"
        ) else { return nil }
        let url = container.appendingPathComponent(
            "sukoon_now_playing_art.jpg")
        guard let data = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: data)
    }
}

/// Quiet equaliser bars (static in the widget; the system animates
/// symbol effects only in limited cases).
struct SukoonBarsView: View {
    var isPlaying: Bool

    var body: some View {
        HStack(alignment: .bottom, spacing: 2) {
            ForEach([0.45, 0.8, 0.6, 1.0], id: \.self) { fraction in
                Capsule()
                    .fill(sukoonGold)
                    .frame(width: 3, height: 14 * fraction)
                    .opacity(isPlaying ? 1 : 0.35)
            }
        }
    }
}

struct SukoonMusicLiveActivityWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: SukoonMusicAttributes.self) { context in
            // Lock screen / banner card: square art, title/artist,
            // progress, queue + speed/shuffle/repeat read-out.
            HStack(spacing: 14) {
                SukoonArtView(size: 64)
                VStack(alignment: .leading, spacing: 3) {
                    Text(context.state.title)
                        .font(.headline)
                        .lineLimit(1)
                    Text(context.state.artist)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                    ProgressView(value: context.state.progress)
                        .tint(sukoonGold)
                    if !context.state.queueTitle.isEmpty {
                        Text(context.state.queueTitle)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
                Spacer()
                VStack(spacing: 6) {
                    Image(systemName: context.state.isPlaying
                        ? "pause.fill" : "play.fill")
                        .font(.title3)
                    SukoonBarsView(isPlaying: context.state.isPlaying)
                }
            }
            .padding(16)
            .activityBackgroundTint(sukoonInk.opacity(0.92))
            .activitySystemActionForegroundColor(sukoonGold)
        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded (long-press): full card in the island.
                DynamicIslandExpandedRegion(.leading) {
                    SukoonArtView(size: 52)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    SukoonBarsView(isPlaying: context.state.isPlaying)
                }
                DynamicIslandExpandedRegion(.center) {
                    VStack(spacing: 2) {
                        Text(context.state.title)
                            .font(.headline)
                            .lineLimit(1)
                        Text(context.state.artist)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(spacing: 6) {
                        ProgressView(value: context.state.progress)
                            .tint(sukoonGold)
                        HStack(spacing: 14) {
                            if context.state.shuffle {
                                Image(systemName: "shuffle")
                                    .foregroundStyle(sukoonGold)
                            }
                            Image(systemName: "backward.fill")
                            Image(systemName: context.state.isPlaying
                                ? "pause.fill" : "play.fill")
                                .font(.title3)
                            Image(systemName: "forward.fill")
                            if context.state.repeatMode != "off" {
                                Image(systemName: context.state.repeatMode == "one"
                                    ? "repeat.1" : "repeat")
                                    .foregroundStyle(sukoonGold)
                            }
                            if context.state.playbackSpeed != 1.0 {
                                Text(String(
                                    format: "%.2gx",
                                    context.state.playbackSpeed))
                                    .font(.caption2)
                                    .foregroundStyle(sukoonGold)
                            }
                        }
                        .font(.body)
                    }
                }
            } compactLeading: {
                SukoonArtView(size: 24)
            } compactTrailing: {
                SukoonBarsView(isPlaying: context.state.isPlaying)
            } minimal: {
                // Another Live Activity owns the island: petal only.
                Image(systemName: "leaf.fill")
                    .foregroundStyle(sukoonGold)
            }
            .keylineTint(sukoonGold)
        }
    }
}

// Register in your WidgetBundle:
//   @main struct SukoonWidgets: WidgetBundle {
//       var body: some Widget { SukoonMusicLiveActivityWidget() }
//   }
