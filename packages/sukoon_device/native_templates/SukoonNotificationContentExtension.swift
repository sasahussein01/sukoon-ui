// Sukoon UI v21 — iOS Notification Content Extension template:
// long-press / pull-down expanded notification with the Sukoon
// glass-sage card, big image attachment and reply-aware layout.
//
// COPY-IN TEMPLATE (not compiled in this repo — no Swift toolchain):
// 1. Xcode: File > New > Target > Notification Content Extension.
//    Set its Info.plist NSExtensionAttributes:
//      UNNotificationExtensionCategory = SUKOON_RICH
//      UNNotificationExtensionInitialContentSizeRatio = 0.9
//      UNNotificationExtensionDefaultContentHidden = YES
// 2. Add this file to that extension target; point the storyboard's
//    view controller class at SukoonNotificationViewController
//    (or delete the storyboard and set NSExtensionPrincipalClass).
// 3. Post notifications with categoryIdentifier "SUKOON_RICH" and,
//    for the big picture, a UNNotificationAttachment image. Actions
//    (incl. UNTextInputNotificationAction for inline reply) are
//    registered on the category in the app target — see
//    native_templates/README.md for the registration snippet; taps
//    and reply text come back through
//    UNUserNotificationCenterDelegate in the app, which forwards
//    them to Dart as SukoonRichNotifications.actionEvents.
//
// Honest limits: the extension only renders the EXPANDED view. The
// collapsed banner / lock-screen row is always the system's design;
// iOS has no RemoteViews equivalent and no notification channels.
import SwiftUI
import UIKit
import UserNotifications
import UserNotificationsUI

private let sukoonSage = Color(red: 0.243, green: 0.361, blue: 0.282) // #3E5C48
private let sukoonGold = Color(red: 0.788, green: 0.659, blue: 0.416) // #C9A86A
private let sukoonInk = Color(red: 0.086, green: 0.141, blue: 0.110) // #16241C
private let sukoonPaper = Color(red: 0.953, green: 0.937, blue: 0.894) // #F3EFE4

struct SukoonNotificationCardView: View {
    var title: String
    var subtitle: String
    var body: String
    var image: UIImage?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity)
                    .frame(height: 180)
                    .clipShape(RoundedRectangle(cornerRadius: 18))
            }
            HStack(alignment: .top, spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(sukoonSage)
                    Image(systemName: "leaf.fill")
                        .foregroundStyle(sukoonGold)
                }
                .frame(width: 44, height: 44)

                VStack(alignment: .leading, spacing: 3) {
                    if !subtitle.isEmpty {
                        Text(subtitle)
                            .font(.caption.bold())
                            .foregroundStyle(sukoonGold)
                    }
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(sukoonPaper)
                    Text(body)
                        .font(.subheadline)
                        .foregroundStyle(sukoonPaper.opacity(0.82))
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
        }
        .padding(16)
        .background(
            LinearGradient(
                colors: [sukoonSage.opacity(0.92), sukoonInk],
                startPoint: .top, endPoint: .bottom))
    }
}

final class SukoonNotificationViewController: UIViewController,
    UNNotificationContentExtension
{
    func didReceive(_ notification: UNNotification) {
        let content = notification.request.content
        let image = Self.firstImageAttachment(in: content)

        let card = SukoonNotificationCardView(
            title: content.title,
            subtitle: content.subtitle,
            body: content.body,
            image: image)
        let host = UIHostingController(rootView: card)
        addChild(host)
        host.view.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(host.view)
        NSLayoutConstraint.activate([
            host.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            host.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            host.view.topAnchor.constraint(equalTo: view.topAnchor),
            host.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
        host.didMove(toParent: self)
        preferredContentSize = host.sizeThatFits(in: view.bounds.size)
    }

    private static func firstImageAttachment(
        in content: UNNotificationContent
    ) -> UIImage? {
        for attachment in content.attachments {
            let accessed = attachment.url.startAccessingSecurityScopedResource()
            defer {
                if accessed {
                    attachment.url.stopAccessingSecurityScopedResource()
                }
            }
            if let data = try? Data(contentsOf: attachment.url),
               let image = UIImage(data: data) {
                return image
            }
        }
        return nil
    }
}
