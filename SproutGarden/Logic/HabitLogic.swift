import Foundation

enum HabitLogic {

    /// Saves the habit plan from the Done screen. Choosing "Not now" (.none) removes it.
    /// `days` uses short names: "Mon", "Tue" ... (only needed for .custom).
    static func set(challengeId: UUID, plan: HabitPlan, days: [String] = [], in data: inout AppData) {
        data.habits.removeAll { $0.challengeId == challengeId }
        guard plan != HabitPlan.none else { return }
        let savedDays: [String]
        switch plan {
        case .twice: savedDays = days.isEmpty ? ["Mon", "Thu"] : days
        case .custom: savedDays = days
        default: savedDays = []
        }
        data.habits.append(Habit(challengeId: challengeId, userId: data.user.id, plan: plan, days: savedDays))
    }

    static func habit(for challengeId: UUID, in data: AppData) -> Habit? {
        data.habits.first { $0.challengeId == challengeId }
    }

    /// Whether a habit should show up as a gentle reminder on `date`.
    static func isDue(_ habit: Habit, on date: Date = Date()) -> Bool {
        switch habit.plan {
        case .tomorrow: return true
        case .twice, .custom: return habit.days.contains(SproutDate.weekdayName(date))
        case HabitPlan.none: return false
        }
    }

    /// Habits due today that haven't been done yet.
    static func dueToday(in data: AppData, today: Date = Date()) -> [Habit] {
        data.habits.filter { isDue($0, on: today) && !ChallengeLogic.isDone(id: $0.challengeId, on: today, in: data) }
    }

    /// e.g. "Repeat tomorrow", "Twice a week (Mon, Thu)", "On Tue, Sat"
    static func label(for habit: Habit) -> String {
        switch habit.plan {
        case .tomorrow: return "Repeat tomorrow"
        case .twice: return "Twice a week (\(habit.days.joined(separator: ", ")))"
        case .custom: return habit.days.isEmpty ? "My own schedule" : "On \(habit.days.joined(separator: ", "))"
        case HabitPlan.none: return "Not now"
        }
    }
}
