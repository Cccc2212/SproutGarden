import Foundation

/// One day in the Reflect week strip.
/// Shows the day's latest reflection if there is one, otherwise its check-in mood.
struct DayMood: Identifiable {
    let date: Date
    let mood: Mood?
    let feel: Feel?
    var id: Date { date }
    var isEmpty: Bool { mood == nil && feel == nil }
}

enum InsightsLogic {

    /// The last 7 days, oldest first, with the mood checked in that day (if any).
    static func weekStrip(endingOn end: Date = Date(), in data: AppData) -> [DayMood] {
        SproutDate.lastDays(7, endingOn: end).map { day in
            DayMood(
                date: day,
                mood: latestReflection(on: day, in: data)?.displayMood ?? CheckInLogic.checkIn(on: day, in: data)?.mood,
                feel: nil
            )
        }
    }

    /// How many times each mood was picked in the last `days` days.
    static func moodCounts(lastDays days: Int = 7, endingOn end: Date = Date(), in data: AppData) -> [Mood: Int] {
        var counts: [Mood: Int] = [:]
        for checkIn in recentCheckIns(days, end, data) {
            counts[checkIn.mood, default: 0] += 1
        }
        return counts
    }

    /// The factor picked most often recently, e.g. Study.
    static func topFactor(lastDays days: Int = 7, endingOn end: Date = Date(), in data: AppData) -> Factor? {
        var counts: [Factor: Int] = [:]
        for checkIn in recentCheckIns(days, end, data) {
            for factor in checkIn.factors { counts[factor, default: 0] += 1 }
        }
        return counts.max { $0.value < $1.value }?.key
    }

    static func challengesDone(lastDays days: Int = 7, endingOn end: Date = Date(), in data: AppData) -> Int {
        let start = SproutDate.lastDays(days, endingOn: end).first ?? end
        return data.completions.filter { $0.date >= start }.count
    }

    /// A short, non-judgemental line for the Reflect screen.
    static func summary(endingOn end: Date = Date(), in data: AppData) -> String {
        let done = challengesDone(endingOn: end, in: data)
        let checkIns = recentCheckIns(7, end, data).count
        if checkIns == 0 && done == 0 {
            return "Nothing logged this week yet. That’s okay. Check in whenever you’re ready."
        }
        var line = "This week you checked in \(checkIns) time\(checkIns == 1 ? "" : "s") and finished \(done) challenge\(done == 1 ? "" : "s")."
        if let factor = topFactor(endingOn: end, in: data) {
            line += " \(CheckInLogic.label(for: factor)) came up most."
        }
        return line
    }

    /// The most recent reflection saved on a given day.
    static func latestReflection(on day: Date, in data: AppData) -> Reflection? {
        data.reflections
            .filter { SproutDate.isSameDay($0.date, day) }
            .max { $0.date < $1.date }
    }

    private static func recentCheckIns(_ days: Int, _ end: Date, _ data: AppData) -> [CheckIn] {
        let start = SproutDate.lastDays(days, endingOn: end).first ?? end
        return data.checkIns.filter { $0.date >= start }
    }
}
