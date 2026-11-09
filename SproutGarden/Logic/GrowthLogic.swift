import Foundation

/// The four growth stages. rawValue matches the tree images (tree-physical-0 ... -3).
enum GrowthStage: Int, CaseIterable, Codable {
    case seed = 0, sprout, sapling, blooming

    var name: String {
        switch self {
        case .seed: return "Seed"
        case .sprout: return "Sprout"
        case .sapling: return "Sapling"
        case .blooming: return "Blooming tree"
        }
    }

    /// Points needed to reach this stage (same as the prototype).
    var minPoints: Int {
        switch self {
        case .seed: return 0
        case .sprout: return 15
        case .sapling: return 45
        case .blooming: return 90
        }
    }

    var next: GrowthStage? { GrowthStage(rawValue: rawValue + 1) }
}

/// One tree's growth, ready to show on screen.
struct TreeGrowth {
    let tree: TreeKind
    let learningPoints: Int
    let practicePoints: Int
    let reflectionPoints: Int

    var points: Int { learningPoints + practicePoints + reflectionPoints }
    var stage: GrowthStage { GrowthLogic.stage(forPoints: points) }

    /// e.g. "25 more points to become a Blooming tree." or nil when fully grown.
    var pointsToNextStage: Int? {
        guard let next = stage.next else { return nil }
        return max(0, next.minPoints - points)
    }

    /// 0...1 progress from this stage to the next (1 when fully grown).
    var progressToNextStage: Double {
        guard let next = stage.next else { return 1 }
        let span = Double(next.minPoints - stage.minPoints)
        return min(1, max(0, Double(points - stage.minPoints) / span))
    }
}

/// Growth shows learning and practice, never a wellbeing score, and it never goes down.
enum GrowthLogic {
    static let guidePoints = 20
    static let challengePoints = 10
    static let reflectionPoints = 5

    static func stage(forPoints points: Int) -> GrowthStage {
        GrowthStage.allCases.last { points >= $0.minPoints } ?? .seed
    }

    static func growth(for tree: TreeKind, in data: AppData) -> TreeGrowth {
        // Learning: each guide for this tree counts once
        let treeGuideIds = Set(SeedData.guides.filter { $0.tree == tree }.map { $0.id })
        let readGuideIds = Set(data.guideReads.map { $0.guideId }).intersection(treeGuideIds)

        // Practice: every completed challenge for this tree
        let practiceCount = data.completions.filter {
            ChallengeLogic.challenge(id: $0.challengeId, in: data)?.tree == tree
        }.count

        // Reflection: reflections linked to a challenge for this tree
        let reflectionCount = data.reflections.filter { reflection in
            guard let id = reflection.challengeId else { return false }
            return ChallengeLogic.challenge(id: id, in: data)?.tree == tree
        }.count

        return TreeGrowth(
            tree: tree,
            learningPoints: readGuideIds.count * guidePoints,
            practicePoints: practiceCount * challengePoints,
            reflectionPoints: reflectionCount * reflectionPoints
        )
    }

    // MARK: Guides

    /// Marks a guide as read. Returns the points earned (0 if it was read before).
    @discardableResult
    static func markGuideRead(_ guideId: UUID, date: Date = Date(), in data: inout AppData) -> Int {
        guard !hasRead(guideId, in: data) else { return 0 }
        data.guideReads.append(GuideRead(guideId: guideId, userId: data.user.id, readAt: date))
        return guidePoints
    }

    static func hasRead(_ guideId: UUID, in data: AppData) -> Bool {
        data.guideReads.contains { $0.guideId == guideId }
    }

    static func guide(for tree: TreeKind) -> Guide? {
        SeedData.guides.first { $0.tree == tree }
    }
}
