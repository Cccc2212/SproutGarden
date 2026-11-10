import Foundation

enum ChallengeLogic {

    /// Built-in challenges (minus any the user hid) plus the user's own.
    static func all(in data: AppData) -> [Challenge] {
        let builtIn = SeedData.challenges.filter { !data.removedChallengeIds.contains($0.id) }
        let custom = data.customChallenges.filter { !$0.isRemoved }
        return custom + builtIn
    }

    static func challenges(for tree: TreeKind, in data: AppData) -> [Challenge] {
        all(in: data).filter { $0.tree == tree }
    }

    /// Finds a challenge by id, including removed ones, so old completions still count.
    static func challenge(id: UUID, in data: AppData) -> Challenge? {
        if let custom = data.customChallenges.first(where: { $0.id == id }) { return custom }
        return SeedData.challenges.first { $0.id == id }
    }

    @discardableResult
    static func create(
        title: String,
        tree: TreeKind,
        level: Level = .easy,
        minutes: Int,
        why: String = "A small step for your wellbeing.",
        steps: [String] = [],
        in data: inout AppData
    ) -> Challenge {
        let challenge = Challenge(
            userId: data.user.id,
            tree: tree,
            level: level,
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            minutes: max(0, minutes),   // 0 = no timer
            why: why,
            steps: steps,
            isCustom: true
        )
        data.customChallenges.append(challenge)
        return challenge
    }

    /// Hides a challenge. Completions and growth points it already earned are kept.
    static func remove(id: UUID, in data: inout AppData) {
        if let index = data.customChallenges.firstIndex(where: { $0.id == id }) {
            data.customChallenges[index].isRemoved = true
        } else if !data.removedChallengeIds.contains(id) {
            data.removedChallengeIds.append(id)
        }
        data.habits.removeAll { $0.challengeId == id }
    }

    /// Marks a challenge done. Returns the growth points earned (0 if it was already done today).
    @discardableResult
    static func complete(id: UUID, date: Date = Date(), manual: Bool = false, in data: inout AppData) -> Int {
        guard !isDone(id: id, on: date, in: data) else { return 0 }
        data.completions.append(Completion(challengeId: id, userId: data.user.id, date: date, manual: manual))
        return GrowthLogic.challengePoints
    }

    static func isDone(id: UUID, on date: Date = Date(), in data: AppData) -> Bool {
        data.completions.contains { $0.challengeId == id && SproutDate.isSameDay($0.date, date) }
    }

    static func timesCompleted(id: UUID, in data: AppData) -> Int {
        data.completions.filter { $0.challengeId == id }.count
    }

    static func label(for level: Level) -> String {
        switch level {
        case .easy: return "Easy"
        case .medium: return "Medium"
        case .biggerStep: return "Bigger step"
        }
    }
}
