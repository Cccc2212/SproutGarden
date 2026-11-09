import Foundation

enum CheckInLogic {

    /// Saves a check-in. There is one check-in per day, so checking in again replaces today's.
    @discardableResult
    static func save(mood: Mood, factors: [Factor], date: Date = Date(), in data: inout AppData) -> CheckIn {
        let checkIn = CheckIn(userId: data.user.id, date: date, mood: mood, factors: factors)
        data.checkIns.removeAll { SproutDate.isSameDay($0.date, date) }
        data.checkIns.append(checkIn)
        data.checkIns.sort { $0.date < $1.date }
        return checkIn
    }

    static func checkIn(on date: Date, in data: AppData) -> CheckIn? {
        data.checkIns.last { SproutDate.isSameDay($0.date, date) }
    }

    /// All check-ins in the same month as `date`, for the month tracker.
    static func checkIns(inMonthOf date: Date, in data: AppData) -> [CheckIn] {
        let cal = SproutDate.calendar
        return data.checkIns.filter { cal.isDate($0.date, equalTo: date, toGranularity: .month) }
    }

    /// The gentle message shown after checking in (same wording as the prototype).
    static func response(for mood: Mood) -> String {
        switch mood {
        case .happy: return "It sounds like a good day. Nice to notice that."
        case .calm: return "It sounds like a steady day."
        case .okay: return "Getting through counts. Thanks for being honest."
        case .stressed: return "It sounds like you’ve had a demanding day."
        case .tired: return "It sounds like your energy is low today. Rest counts too."
        case .down: return "It sounds like today feels heavy. You don’t have to fix anything right now."
        }
    }

    static func label(for mood: Mood) -> String {
        switch mood {
        case .happy: return "Happy"
        case .calm: return "Calm"
        case .okay: return "Okay"
        case .stressed: return "Stressed"
        case .tired: return "Tired"
        case .down: return "Down"
        }
    }

    static func label(for factor: Factor) -> String {
        switch factor {
        case .study: return "Study"
        case .deadlines: return "Deadlines"
        case .workShifts: return "Work shifts"
        case .sleep: return "Sleep"
        case .friends: return "Friends"
        case .health: return "Health"
        case .money: return "Money"
        case .somethingElse: return "Something else"
        }
    }
}
