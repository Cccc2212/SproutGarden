
import SwiftUI

// MARK: - Notification Model

private struct SproutNotification: Identifiable {
    let id: Int
    let title: String
    let message: String
    let time: String
    let icon: String
    let category: String
    var isRead: Bool = false
}

// MARK: - Notifications View

struct NotificationsView: View {

    @Environment(\.dismiss) private var dismiss

    @State private var notifications: [SproutNotification] = [
        SproutNotification(
            id: 1,
            title: "Time to hydrate! 💧",
            message: "A little water break can help you feel refreshed. Grab a glass of water!",
            time: "10 min ago",
            icon: "drop.fill",
            category: "Physical"
        ),
        SproutNotification(
            id: 2,
            title: "Your challenge is waiting! 🌱",
            message: "Your 10-minute walk is ready whenever you are. Every small step counts!",
            time: "1 hour ago",
            icon: "figure.walk",
            category: "Physical"
        ),
        SproutNotification(
            id: 3,
            title: "How are you feeling today? 🌸",
            message: "Take a moment to check in with your mood and notice how you're feeling.",
            time: "3 hours ago",
            icon: "face.smiling",
            category: "Mental"
        ),
        SproutNotification(
            id: 4,
            title: "A moment to reflect ✨",
            message: "What's one good thing that happened today? A small reflection can go a long way.",
            time: "Yesterday",
            icon: "sparkles",
            category: "Mental",
            isRead: true
        )
    ]

    // MARK: - Colours

    private let forestGreen = Color(
        red: 88.0 / 255,
        green: 123.0 / 255,
        blue: 61.0 / 255
    )

    private let warmCream = Color(
        red: 247.0 / 255,
        green: 243.0 / 255,
        blue: 233.0 / 255
    )

    private let sageMist = Color(
        red: 220.0 / 255,
        green: 233.0 / 255,
        blue: 197.0 / 255
    )

    private let softPink = Color(
        red: 246.0 / 255,
        green: 220.0 / 255,
        blue: 227.0 / 255
    )

    private let skyBlue = Color(
        red: 213.0 / 255,
        green: 230.0 / 255,
        blue: 239.0 / 255
    )

    // MARK: - Main View

    var body: some View {

        ZStack {

            warmCream.ignoresSafeArea()

            ScrollView {

                VStack(alignment: .leading, spacing: 22) {

                    // MARK: - Header

                    HStack {

                        Button {
                            dismiss()
                        } label: {

                            Image(systemName: "chevron.left")
                                .font(.system(
                                    size: 18,
                                    weight: .semibold
                                ))
                                .foregroundStyle(forestGreen)
                                .frame(width: 42, height: 42)
                                .background(Color.white)
                                .clipShape(Circle())
                        }

                        Spacer()

                        Text("NOTIFICATIONS")
                            .font(.system(
                                size: 11,
                                weight: .bold
                            ))
                            .tracking(1.5)
                            .foregroundStyle(forestGreen)

                        Spacer()

                        Color.clear
                            .frame(width: 42, height: 42)
                    }

                    // MARK: - Title

                    VStack(alignment: .leading, spacing: 8) {

                        Text("Your reminders 🔔")
                            .font(.system(
                                size: 29,
                                weight: .bold
                            ))
                            .foregroundStyle(forestGreen)

                        Text("Little nudges to help your garden grow.")
                            .font(.system(size: 14))
                            .foregroundStyle(.gray)
                    }

                    // MARK: - Unread Count

                    HStack {

                        Text("Recent")
                            .font(.system(
                                size: 19,
                                weight: .bold
                            ))
                            .foregroundStyle(forestGreen)

                        Spacer()

                        Text("\(unreadCount) unread")
                            .font(.system(
                                size: 12,
                                weight: .semibold
                            ))
                            .foregroundStyle(forestGreen)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(sageMist)
                            .clipShape(Capsule())
                    }

                    // MARK: - Notification Cards

                    ForEach(notifications) { notification in

                        Button {

                            markAsRead(notification.id)

                        } label: {

                            notificationCard(notification)
                        }
                        .buttonStyle(.plain)
                    }

                    // MARK: - Mark All as Read

                    if unreadCount > 0 {

                        Button {

                            markAllAsRead()

                        } label: {

                            Text("Mark all as read")
                                .font(.system(
                                    size: 14,
                                    weight: .semibold
                                ))
                                .foregroundStyle(forestGreen)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Color.white)
                                .clipShape(Capsule())
                        }
                    }

                    // MARK: - Footer

                    Text("Small reminders, meaningful growth. 🌱")
                        .font(.system(size: 12))
                        .foregroundStyle(.gray)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 8)

                    Spacer(minLength: 20)
                }
                .padding(18)
            }
        }
    }

    // MARK: - Notification Card

    private func notificationCard(
        _ notification: SproutNotification
    ) -> some View {

        HStack(alignment: .top, spacing: 14) {

            Image(systemName: notification.icon)
                .font(.system(size: 22))
                .foregroundStyle(forestGreen)
                .frame(width: 52, height: 52)
                .background(
                    categoryBackground(notification.category)
                )
                .clipShape(
                    RoundedRectangle(cornerRadius: 16)
                )

            VStack(alignment: .leading, spacing: 9) {

                HStack(alignment: .top, spacing: 8) {

                    Text(notification.title)
                        .font(.system(
                            size: 15,
                            weight: .bold
                        ))
                        .foregroundStyle(forestGreen)
                        .multilineTextAlignment(.leading)

                    Spacer(minLength: 0)

                    if !notification.isRead {

                        Circle()
                            .fill(forestGreen)
                            .frame(width: 9, height: 9)
                            .padding(.top, 5)
                    }
                }

                Text(notification.message)
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.leading)
                    .fixedSize(
                        horizontal: false,
                        vertical: true
                    )

                Text(notification.time)
                    .font(.system(size: 11))
                    .foregroundStyle(.gray)
            }

            Spacer(minLength: 0)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            notification.isRead
            ? Color.white.opacity(0.65)
            : Color.white
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 20)
        )
    }

    // MARK: - Category Background

    private func categoryBackground(
        _ category: String
    ) -> Color {

        switch category {

        case "Physical":
            return skyBlue

        case "Mental":
            return softPink

        default:
            return sageMist
        }
    }

    // MARK: - Unread Count

    private var unreadCount: Int {
        notifications.filter { !$0.isRead }.count
    }

    // MARK: - Mark One as Read

    private func markAsRead(_ id: Int) {

        guard let index = notifications.firstIndex(
            where: { $0.id == id }
        ) else {
            return
        }

        notifications[index].isRead = true
    }

    // MARK: - Mark All as Read

    private func markAllAsRead() {

        for index in notifications.indices {
            notifications[index].isRead = true
        }
    }
}

// MARK: - Preview

#Preview {
    NotificationsView()
}
