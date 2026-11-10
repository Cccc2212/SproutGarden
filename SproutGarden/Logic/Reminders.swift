import Foundation
import UserNotifications

// MARK: - Reminders
// Real iPhone notifications (local, scheduled on the phone, no server needed).
// The same list also fills the bell screen in the app.
//
// To add a reminder: add one line to `all` below. Use {name} where the user's name should go.
// Reminders only send if the user turns on "Daily reminders" in Profile.

struct Reminder: Identifiable {
    enum Kind { case checkIn, reflect, other }

    let id: String
    let hour: Int
    let minute: Int
    let title: String
    let body: String
    let icon: String
    let tree: TreeKind?
    var kind: Kind = .other
}

enum Reminders {

    static let all: [Reminder] = [
        Reminder(id: "check-in", hour: 10, minute: 0,
                 title: "How’s today going{name}?", body: "A quick check-in sets the sky in your garden.",
                 icon: "cloud.sun.fill", tree: .mental, kind: .checkIn),
        Reminder(id: "water", hour: 13, minute: 0,
                 title: "Water break{name}", body: "Grab a glass of water before your next class.",
                 icon: "drop.fill", tree: .physical),
        Reminder(id: "stretch", hour: 15, minute: 30,
                 title: "Stretch for two minutes", body: "Your physical tree likes a short break from the desk.",
                 icon: "figure.walk", tree: .physical),
        Reminder(id: "reflect", hour: 20, minute: 0,
                 title: "One line about today", body: "What went okay today? A few words is enough.",
                 icon: "book.fill", tree: nil, kind: .reflect),
    ]

    static let enabledKey = "sprout.remindersOn"

    static var isOn: Bool { UserDefaults.standard.bool(forKey: enabledKey) }

    /// "How’s today going, Emme?" (or without the name if there isn't one)
    static func title(of reminder: Reminder, name: String) -> String {
        reminder.title.replacingOccurrences(of: "{name}", with: name.isEmpty ? "" : ", \(name)")
    }

    /// Asks iOS for permission. Returns false if the user says no.
    static func requestPermission() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])) ?? false
    }

    static func turnOff() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }

    /// Schedules the next 7 days. Today's check-in and reflection reminders are
    /// skipped if they're already done. Called when the app goes to the background.
    static func refresh(for appState: AppState) {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()
        guard isOn else { return }

        let calendar = Calendar.current
        let now = Date()
        let today = calendar.startOfDay(for: now)

        for dayOffset in 0..<7 {
            guard let day = calendar.date(byAdding: .day, value: dayOffset, to: today) else { continue }
            for reminder in all {
                if dayOffset == 0 && isDone(reminder, in: appState) { continue }

                var parts = calendar.dateComponents([.year, .month, .day], from: day)
                parts.hour = reminder.hour
                parts.minute = reminder.minute
                guard let fireDate = calendar.date(from: parts), fireDate > now else { continue }

                let content = UNMutableNotificationContent()
                content.title = title(of: reminder, name: appState.displayName)
                content.body = reminder.body
                content.sound = .default

                let trigger = UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)
                center.add(UNNotificationRequest(identifier: "sprout.\(reminder.id).\(dayOffset)",
                                                 content: content, trigger: trigger))
            }
        }
    }

    /// Today's reminders that have already gone off, newest first (for the bell screen).
    static func sentToday(now: Date = .now) -> [Reminder] {
        all.filter { time(of: $0, on: now) <= now }.reversed()
    }

    static func time(of reminder: Reminder, on date: Date = .now) -> Date {
        Calendar.current.date(bySettingHour: reminder.hour, minute: reminder.minute, second: 0, of: date) ?? date
    }

    private static func isDone(_ reminder: Reminder, in appState: AppState) -> Bool {
        switch reminder.kind {
        case .checkIn: return appState.todaysCheckIn != nil
        case .reflect: return appState.todaysReflection != nil
        case .other: return false
        }
    }
}
