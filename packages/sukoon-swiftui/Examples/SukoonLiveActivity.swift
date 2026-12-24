// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

// Live Activity + Dynamic Island example — copy into your app.
//
// Setup (Xcode):
// 1. Add a Widget Extension target (File > New > Target > Widget Extension)
//    and check "Include Live Activity".
// 2. Put `SukoonLiveActivityAttributes` in a file shared by the app target
//    and the widget extension (target membership: both).
// 3. Put `SukoonLiveActivityWidget` in the widget extension and add it to
//    the extension's WidgetBundle.
// 4. In the app's Info.plist set `NSSupportsLiveActivities` = YES.
// 5. Start it from the app (iOS 16.1+):
//
//    let attributes = SukoonLiveActivityAttributes(orderID: "A-1042")
//    let state = SukoonLiveActivityAttributes.ContentState(
//        status: "في الطريق", progress: 0.65, etaMinutes: 12)
//    _ = try Activity.request(attributes: attributes, content: .init(state: state, staleDate: nil))
//
// The island presentation uses the Sukoon identity: inverse-surface pill,
// golden seed dot, sage-teal progress. Colors are literal hex here because
// widget extensions should not depend on the full app theme at runtime;
// they match the flagship dark palette.

#if canImport(ActivityKit) && os(iOS)
import ActivityKit
import SwiftUI
import WidgetKit

/// Shared attributes: static data fixed for the life of the activity,
/// dynamic data in `ContentState`.
public struct SukoonLiveActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        public var status: String
        public var progress: Double
        public var etaMinutes: Int

        public init(status: String, progress: Double, etaMinutes: Int) {
            self.status = status
            self.progress = progress
            self.etaMinutes = etaMinutes
        }
    }

    public var orderID: String

    public init(orderID: String) {
        self.orderID = orderID
    }
}

private enum SukoonIslandColors {
    static let seed = Color(red: 0.89, green: 0.73, blue: 0.43)       // #E4B96E
    static let primary = Color(red: 0.51, green: 0.85, blue: 0.74)    // #82D8BC
    static let ink = Color(red: 0.93, green: 0.95, blue: 0.94)        // #EDF3EE
    static let muted = Color(red: 0.64, green: 0.71, blue: 0.67)      // #A3B4AA
}

/// Widget-extension side: Lock Screen banner + Dynamic Island regions.
public struct SukoonLiveActivityWidget: Widget {
    public init() {}

    public var body: some WidgetConfiguration {
        ActivityConfiguration(for: SukoonLiveActivityAttributes.self) { context in
            // Lock Screen / banner presentation.
            HStack(spacing: 12) {
                seedDot
                VStack(alignment: .leading, spacing: 2) {
                    Text(context.state.status)
                        .font(.headline)
                        .foregroundStyle(SukoonIslandColors.ink)
                    Text("طلب \(context.attributes.orderID) · يصل خلال \(context.state.etaMinutes) دقيقة")
                        .font(.caption)
                        .foregroundStyle(SukoonIslandColors.muted)
                    ProgressView(value: context.state.progress)
                        .tint(SukoonIslandColors.primary)
                }
                Spacer()
            }
            .padding(16)
            .activityBackgroundTint(Color(red: 0.05, green: 0.07, blue: 0.06)) // #0C130F
            .activitySystemActionForegroundColor(SukoonIslandColors.ink)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    HStack(spacing: 6) {
                        seedDot
                        Text("سكون")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(SukoonIslandColors.ink)
                    }
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text("\(context.state.etaMinutes) د")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(SukoonIslandColors.seed)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(context.state.status)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(SukoonIslandColors.ink)
                        ProgressView(value: context.state.progress)
                            .tint(SukoonIslandColors.primary)
                    }
                }
            } compactLeading: {
                seedDot
            } compactTrailing: {
                Text("\(context.state.etaMinutes) د")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(SukoonIslandColors.seed)
            } minimal: {
                seedDot
            }
            .keylineTint(SukoonIslandColors.seed)
        }
    }

    private var seedDot: some View {
        ZStack {
            Circle().fill(SukoonIslandColors.seed.opacity(0.25))
                .frame(width: 22, height: 22)
            Circle().fill(SukoonIslandColors.seed)
                .frame(width: 10, height: 10)
        }
    }
}
#endif
