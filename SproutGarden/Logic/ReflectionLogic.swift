import Foundation

enum ReflectionLogic {

    /// Saves today's reflection. There is one reflection per day:
    /// saving again on the same day updates it instead of adding another.
    /// Linked to a challenge, it adds reflection points to that tree.
    @discardableResult
    static func save(
        challengeId: UUID?,
        mood: Mood,
        helped: Helped,
        again: Again,
        note: String = "",
        date: Date = Date(),
        in data: inout AppData
    ) -> Reflection {
        let cleanNote = note.trimmingCharacters(in: .whitespacesAndNewlines)

        if let index = data.reflections.lastIndex(where: { SproutDate.isSameDay($0.date, date) }) {
            data.reflections[index].mood = mood
            data.reflections[index].feel = feel(for: mood)
            data.reflections[index].helped = helped
            data.reflections[index].again = again
            data.reflections[index].note = cleanNote
            if let challengeId {
                data.reflections[index].challengeId = challengeId
            }
            data.reflections[index].date = date
            return data.reflections[index]
        }

        let reflection = Reflection(
            challengeId: challengeId,
            userId: data.user.id,
            date: date,
            feel: feel(for: mood),
            helped: helped,
            again: again,
            note: cleanNote,
            mood: mood
        )
        data.reflections.append(reflection)
        return reflection
    }

    static func todays(in data: AppData, today: Date = Date()) -> Reflection? {
        data.reflections.last { SproutDate.isSameDay($0.date, today) }
    }

    static func delete(id: UUID, in data: inout AppData) {
        data.reflections.removeAll { $0.id == id }
    }

    /// Newest first.
    static func recent(in data: AppData, limit: Int? = nil) -> [Reflection] {
        let sorted = data.reflections.sorted { $0.date > $1.date }
        guard let limit else { return sorted }
        return Array(sorted.prefix(limit))
    }

    static func label(for feel: Feel) -> String {
        switch feel {
        case .calm: return "Calm"
        case .happy: return "Happy"
        case .energised: return "Energised"
        case .okay: return "Okay"
        case .tired: return "Tired"
        case .notSure: return "Not sure"
        }
    }

    static func label(for helped: Helped) -> String {
        switch helped {
        case .yes: return "Yes"
        case .aLittle: return "A little"
        case .notReally: return "Not really"
        case .notSure: return "Not sure"
        }
    }

    static func label(for again: Again) -> String {
        switch again {
        case .yes: return "Yes"
        case .maybe: return "Maybe"
        case .no: return "No"
        }
    }

    /// Older Feel value kept in sync, for anything that still reads it.
    static func feel(for mood: Mood) -> Feel {
        switch mood {
        case .happy: return .happy
        case .calm: return .calm
        case .okay: return .okay
        case .tired: return .tired
        case .stressed, .down: return .notSure
        }
    }
}

extension Reflection {
    /// The mood to show. Reflections saved before moods were added fall back to their feel.
    var displayMood: Mood {
        if let mood { return mood }
        switch feel {
        case .happy, .energised: return .happy
        case .calm: return .calm
        case .okay, .notSure: return .okay
        case .tired: return .tired
        }
    }
}
