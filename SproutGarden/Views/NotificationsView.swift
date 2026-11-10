import SwiftUI

// MARK: - Notification Model

private struct SproutNotification: Identifiable {
    let id: Int
    let title: String
    let message: String
    let time: String
    let icon: String
    let tree: TreeKind?
    var isRead: Bool = false
}

// MARK: - Notifications View

struct NotificationsView: View {

    @Environment(\.dismiss) private var dismiss
    @Environment(AppState.self) private var appState

    @State private var notifications: [SproutNotification] = []

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {

                // Title
                VStack(alignment: .leading, spacing: 6) {
                    Text(appState.displayName.isEmpty ? "Your reminders" : "Hi \(appState.displayName)")
                        .font(.sprout(28, .heavy))
                        .foregroundStyle(Color.sproutGreenDark)
                    Text("Small nudges for your garden.")
                        .font(.sprout(14, .semibold))
                        .foregroundStyle(Color.sproutMuted)
                }

                // Unread count
                HStack {
                    Text("Recent")
                        .font(.sprout(18, .heavy))
                        .foregroundStyle(Color.sproutInk)
                    Spacer()
                    Text("\(unreadCount) unread")
                        .font(.sprout(12, .heavy))
                        .foregroundStyle(Color.sproutGreenDark)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.sproutGreenSoft, in: Capsule())
                }

                // Cards
                ForEach(notifications) { notification in
                    Button {
                        markAsRead(notification.id)
                    } label: {
                        notificationCard(notification)
                    }
                    .buttonStyle(.plain)
                }

                if unreadCount > 0 {
                    Button {
                        withAnimation { markAllAsRead() }
                    } label: {
                        Text("Mark all as read")
                            .font(.sprout(14, .bold))
                            .foregroundStyle(Color.sproutGreenDark)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.sproutCard, in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(18)
        }
        .background(Color.sproutCream.ignoresSafeArea())
        // Header stays put while the list scrolls
        .safeAreaInset(edge: .top, spacing: 0) {
            HStack {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(Color.sproutGreenDark)
                        .frame(width: 42, height: 42)
                        .background(Color.sproutCard, in: Circle())
                }
                .accessibilityLabel("Back")
                Spacer()
                Text("Notifications")
                    .font(.sprout(17, .heavy))
                    .foregroundStyle(Color.sproutGreenDark)
                Spacer()
                Color.clear.frame(width: 42, height: 42)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 8)
            .background(Color.sproutCream.ignoresSafeArea(edges: .top))
        }
        .onAppear {
            if notifications.isEmpty { notifications = Self.reminders(name: appState.displayName) }
        }
    }

    // MARK: - Sample reminders (personalised with the user's name)

    private static func reminders(name: String) -> [SproutNotification] {
        let you = name.isEmpty ? "" : ", \(name)"
        return [
            SproutNotification(id: 1, title: "Water break\(you)",
                               message: "Grab a glass of water before your next class.",
                               time: "10 min ago", icon: "drop.fill", tree: .physical),
            SproutNotification(id: 2, title: "Your walk is still here",
                               message: "The 10-minute campus walk is ready when you are.",
                               time: "1 hour ago", icon: "figure.walk", tree: .physical),
            SproutNotification(id: 3, title: "How’s today going\(you)?",
                               message: "A quick check-in sets the sky in your garden.",
                               time: "3 hours ago", icon: "cloud.sun.fill", tree: .mental),
            SproutNotification(id: 4, title: "One line about today",
                               message: "What went okay today? A few words is enough.",
                               time: "Yesterday", icon: "book.fill", tree: nil, isRead: true),
        ]
    }

    // MARK: - Card

    private func notificationCard(_ notification: SproutNotification) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: notification.icon)
                .font(.system(size: 20))
                .foregroundStyle(notification.tree?.tint ?? Color.sproutGreenDark)
                .frame(width: 48, height: 48)
                .background(notification.tree?.background ?? Color.sproutGreenSoft,
                            in: RoundedRectangle(cornerRadius: 14))

            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .top, spacing: 8) {
                    Text(notification.title)
                        .font(.sprout(15, .heavy))
                        .foregroundStyle(Color.sproutInk)
                        .multilineTextAlignment(.leading)
                    Spacer(minLength: 0)
                    if !notification.isRead {
                        Circle()
                            .fill(Color.sproutGreen)
                            .frame(width: 8, height: 8)
                            .padding(.top, 5)
                    }
                }
                Text(notification.message)
                    .font(.sprout(13, .semibold))
                    .foregroundStyle(Color.sproutMuted)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Text(notification.time)
                    .font(.sprout(11, .bold))
                    .foregroundStyle(Color.sproutMuted.opacity(0.8))
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.sproutCard, in: RoundedRectangle(cornerRadius: 20))
        .opacity(notification.isRead ? 0.7 : 1)
    }

    // MARK: - Read state

    private var unreadCount: Int {
        notifications.filter { !$0.isRead }.count
    }

    private func markAsRead(_ id: Int) {
        guard let index = notifications.firstIndex(where: { $0.id == id }) else { return }
        notifications[index].isRead = true
    }

    private func markAllAsRead() {
        for index in notifications.indices {
            notifications[index].isRead = true
        }
    }
}

#Preview {
    NotificationsView()
        .environment(AppState(preview: true))
}
