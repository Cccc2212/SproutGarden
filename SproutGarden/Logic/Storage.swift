import Foundation

/// Everything Sprout saves, in one place.
/// One user per device, no login: the user is created the first time the app opens.
struct AppData: Codable {
    var user: User
    var checkIns: [CheckIn] = []
    var completions: [Completion] = []
    var reflections: [Reflection] = []
    var habits: [Habit] = []
    var guideReads: [GuideRead] = []
    var customChallenges: [Challenge] = []
    var removedChallengeIds: [UUID] = []   // built-in challenges the user hid
    var moodWeatherOn: Bool = true         // show mood as garden weather

    static func newUser() -> AppData {
        AppData(user: User(name: "Sprout", buddyKind: .sprout, colour: "cream"))
    }
}

/// Saves and loads AppData as JSON in UserDefaults.
enum Storage {
    private static let key = "sprout.appData.v1"

    static func load() -> AppData? {
        guard let saved = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(AppData.self, from: saved)
    }

    static func save(_ appData: AppData) {
        guard let encoded = try? JSONEncoder().encode(appData) else { return }
        UserDefaults.standard.set(encoded, forKey: key)
    }

    static func reset() {
        UserDefaults.standard.removeObject(forKey: key)
    }
}

// MARK: - Date helpers used by the Logic files

enum SproutDate {
    static var calendar: Calendar { Calendar.current }

    static func isSameDay(_ a: Date, _ b: Date) -> Bool {
        calendar.isDate(a, inSameDayAs: b)
    }

    static func startOfDay(_ date: Date) -> Date {
        calendar.startOfDay(for: date)
    }

    /// "Mon", "Tue" ... used for habit days.
    static let weekdayNames = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]

    static func weekdayName(_ date: Date) -> String {
        weekdayNames[calendar.component(.weekday, from: date) - 1]
    }

    /// The last `count` days, oldest first, ending on `end`.
    static func lastDays(_ count: Int, endingOn end: Date = Date()) -> [Date] {
        let today = startOfDay(end)
        return (0..<count).reversed().compactMap { offset in
            calendar.date(byAdding: .day, value: -offset, to: today)
        }
    }
}
