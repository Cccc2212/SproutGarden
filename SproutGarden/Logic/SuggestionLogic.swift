import Foundation

/// A challenge suggested after a check-in, with a short reason.
struct Suggestion {
    let challenge: Challenge
    let reason: String
}

enum SuggestionLogic {

    /// Which tree to suggest for each mood (same rules as the prototype).
    static func tree(for mood: Mood) -> TreeKind {
        switch mood {
        case .happy, .down: return .social
        case .calm, .okay, .tired: return .physical
        case .stressed: return .mental
        }
    }

    /// Suggests one challenge for a check-in.
    /// 1. The first picked factor's challenge (SeedData.challengeForFactor), if not done today.
    /// 2. Otherwise the easiest challenge for the mood's tree that isn't done today.
    static func suggestion(for checkIn: CheckIn, in data: AppData) -> Suggestion? {
        let available = ChallengeLogic.all(in: data)

        for factor in checkIn.factors {
            if let id = SeedData.challengeForFactor[factor],
               let challenge = available.first(where: { $0.id == id }),
               !ChallengeLogic.isDone(id: id, on: checkIn.date, in: data) {
                let reason = "Because you picked \(CheckInLogic.label(for: factor).lowercased())."
                return Suggestion(challenge: challenge, reason: reason)
            }
        }

        let moodTree = Self.tree(for: checkIn.mood)
        let options = available
            .filter { $0.tree == moodTree && !ChallengeLogic.isDone(id: $0.id, on: checkIn.date, in: data) }
            .sorted { levelOrder($0.level) < levelOrder($1.level) }
        guard let first = options.first else { return nil }
        let reason = "A small step for your \(String(describing: moodTree)) tree."
        return Suggestion(challenge: first, reason: reason)
    }

    private static func levelOrder(_ level: Level) -> Int {
        switch level {
        case .easy: return 0
        case .medium: return 1
        case .biggerStep: return 2
        }
    }
}
