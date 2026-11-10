import SwiftUI

// MARK: - Notifications (bell screen)
// Shows today's reminders that have already gone off. The list comes from
// Logic/Reminders.swift, so adding a reminder there adds it here too.

struct NotificationsView: View {

    @Environment(\.dismiss) private var dismiss
    @Environment(AppState.self) private var appState

    /// Read reminders, saved as "2026-11-11:water,2026-11-11:check-in"
    @AppStorage("sprout.readReminders") private var readList = ""
    @AppStorage(Reminders.enabledKey) private var remindersOn = false

    private var reminders: [Reminder] { Reminders.sentToday() }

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

                if !remindersOn {
                    Label("Turn on Daily reminders in your profile to get these on your phone too.", systemImage: "bell.slash")
                        .font(.sprout(13, .bold))
                        .foregroundStyle(Color.sproutGreenDark)
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.sproutGreenSoft, in: RoundedRectangle(cornerRadius: 14))
                }

                // Unread count
                HStack {
                    Text("Today")
                        .font(.sprout(18, .heavy))
                        .foregroundStyle(Color.sproutInk)
                    Spacer()
                    if unreadCount > 0 {
                        Text("\(unreadCount) unread")
                            .font(.sprout(12, .heavy))
                            .foregroundStyle(Color.sproutGreenDark)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.sproutGreenSoft, in: Capsule())
                    }
                }

                if reminders.isEmpty {
                    Text("Nothing yet today. Your first reminder comes at 10 am.")
                        .font(.sprout(14, .semibold))
                        .foregroundStyle(Color.sproutMuted)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 30)
                }

                // Cards (no tap animation)
                ForEach(reminders) { reminder in
                    Button {
                        markAsRead(reminder)
                    } label: {
                        card(reminder)
                    }
                    .buttonStyle(StillButtonStyle())
                    .transaction { $0.animation = nil }
                }

                if unreadCount > 0 {
                    Button {
                        for reminder in reminders { markAsRead(reminder) }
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
    }

    // MARK: - Card

    private func card(_ reminder: Reminder) -> some View {
        let read = isRead(reminder)
        return HStack(alignment: .top, spacing: 14) {
            Image(systemName: reminder.icon)
                .font(.system(size: 20))
                .foregroundStyle(reminder.tree?.tint ?? Color.sproutGreenDark)
                .frame(width: 48, height: 48)
                .background(reminder.tree?.background ?? Color.sproutGreenSoft,
                            in: RoundedRectangle(cornerRadius: 14))

            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .top, spacing: 8) {
                    Text(Reminders.title(of: reminder, name: appState.displayName))
                        .font(.sprout(15, .heavy))
                        .foregroundStyle(Color.sproutInk)
                        .multilineTextAlignment(.leading)
                    Spacer(minLength: 0)
                    if !read {
                        Circle()
                            .fill(Color.sproutGreen)
                            .frame(width: 8, height: 8)
                            .padding(.top, 5)
                    }
                }
                Text(reminder.body)
                    .font(.sprout(13, .semibold))
                    .foregroundStyle(Color.sproutMuted)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Text(Reminders.time(of: reminder).formatted(date: .omitted, time: .shortened))
                    .font(.sprout(11, .bold))
                    .foregroundStyle(Color.sproutMuted.opacity(0.8))
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.sproutCard, in: RoundedRectangle(cornerRadius: 20))
        .opacity(read ? 0.7 : 1)
    }

    // MARK: - Read state

    /// e.g. "2026-11-11", in the phone's own time zone
    private var todayKey: String {
        let parts = Calendar.current.dateComponents([.year, .month, .day], from: .now)
        return "\(parts.year ?? 0)-\(parts.month ?? 0)-\(parts.day ?? 0)"
    }

    private func key(_ reminder: Reminder) -> String {
        todayKey + ":" + reminder.id
    }

    private func isRead(_ reminder: Reminder) -> Bool {
        readList.split(separator: ",").contains { $0 == key(reminder) }
    }

    private var unreadCount: Int {
        reminders.filter { !isRead($0) }.count
    }

    private func markAsRead(_ reminder: Reminder) {
        guard !isRead(reminder) else { return }
        // Keep only today's entries so the list doesn't grow forever
        var keys = readList.split(separator: ",").map(String.init).filter { $0.hasPrefix(todayKey + ":") }
        keys.append(key(reminder))
        readList = keys.joined(separator: ",")
    }
}

/// A button that doesn't dim or animate when pressed.
private struct StillButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
    }
}

#Preview {
    NotificationsView()
        .environment(AppState(preview: true))
}
