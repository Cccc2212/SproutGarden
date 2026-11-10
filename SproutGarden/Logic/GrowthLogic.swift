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

/// One tree's growth this week, ready to show on screen.
struct TreeGrowth {
    let tree: TreeKind
    let learningPoints: Int
    let practicePoints: Int
    let reflectionPoints: Int

    /// Everything earned for this tree this week.
    var weeklyPoints: Int { learningPoints + practicePoints + reflectionPoints }

    /// How many times this tree bloomed this week.
    var bloomsThisWeek: Int { weeklyPoints / GrowthLogic.pointsToBloom }

    /// Points on the tree growing now. After blooming, a new tree starts from Seed.
    var points: Int {
        let leftover = weeklyPoints % GrowthLogic.pointsToBloom
        return (leftover == 0 && weeklyPoints > 0) ? GrowthLogic.pointsToBloom : leftover
    }

    var stage: GrowthStage { GrowthLogic.stage(forPoints: points) }

    /// Points still needed for the next stage, or nil when blooming.
    var pointsToNextStage: Int? {
        guard let next = stage.next else { return nil }
        return max(0, next.minPoints - points)
    }

    /// 0...1 progress from this stage to the next (1 when blooming).
    var progressToNextStage: Double {
        guard let next = stage.next else { return 1 }
        let span = Double(next.minPoints - stage.minPoints)
        return min(1, max(0, Double(points - stage.minPoints) / span))
    }
}

/// Growth shows learning and practice, never a wellbeing score.
/// Trees start fresh each week. Every time a tree blooms (90 points) it is added to
/// the "trees grown" total, which never goes down and has no limit.
enum GrowthLogic {
    static let guidePoints = 20
    static let challengePoints = 10
    static let reflectionPoints = 5
    static let pointsToBloom = 90

    static func stage(forPoints points: Int) -> GrowthStage {
        GrowthStage.allCases.last { points >= $0.minPoints } ?? .seed
    }

    /// The calendar week (Monday to Sunday in Australia) that contains `date`.
    static func week(containing date: Date) -> DateInterval {
        SproutDate.calendar.dateInterval(of: .weekOfYear, for: date)
            ?? DateInterval(start: SproutDate.startOfDay(date), duration: 7 * 24 * 60 * 60)
    }

    /// Learning, practice and reflection points a tree earned in one week.
    static func weeklyPoints(for tree: TreeKind, inWeekOf date: Date, in data: AppData) -> TreeGrowth {
        let interval = Self.week(containing: date)

        // Learning: each topic counts once per week
        let topicIds = Set(LearnContent.topics(for: tree).map { $0.id } + SeedData.guides.filter { $0.tree == tree }.map { $0.id })
        let learned = Set(
            data.guideReads
                .filter { interval.contains($0.readAt) && topicIds.contains($0.guideId) }
                .map { $0.guideId }
        ).count

        // Practice: every completed challenge for this tree
        let practiced = data.completions.filter {
            interval.contains($0.date) && ChallengeLogic.challenge(id: $0.challengeId, in: data)?.tree == tree
        }.count

        // Reflection: reflections linked to a challenge for this tree
        let reflected = data.reflections.filter { reflection in
            guard interval.contains(reflection.date), let id = reflection.challengeId else { return false }
            return ChallengeLogic.challenge(id: id, in: data)?.tree == tree
        }.count

        return TreeGrowth(
            tree: tree,
            learningPoints: learned * guidePoints,
            practicePoints: practiced * challengePoints,
            reflectionPoints: reflected * reflectionPoints
        )
    }

    /// This week's growth for a tree.
    static func growth(for tree: TreeKind, in data: AppData, now: Date = Date()) -> TreeGrowth {
        weeklyPoints(for: tree, inWeekOf: now, in: data)
    }

    /// Every tree ever fully grown, across all weeks.
    static func treesGrown(in data: AppData) -> Int {
        let dates = data.guideReads.map { $0.readAt } + data.completions.map { $0.date } + data.reflections.map { $0.date }
        let weekStarts = Set(dates.map { week(containing: $0).start })
        var total = 0
        for start in weekStarts {
            for tree in TreeKind.allCases {
                total += weeklyPoints(for: tree, inWeekOf: start, in: data).bloomsThisWeek
            }
        }
        return total
    }

    // MARK: Learning

    /// Marks a topic as learned. Returns the points earned (0 if already learned this week).
    @discardableResult
    static func markGuideRead(_ guideId: UUID, date: Date = Date(), in data: inout AppData) -> Int {
        guard !hasRead(guideId, inWeekOf: date, in: data) else { return 0 }
        data.guideReads.append(GuideRead(guideId: guideId, userId: data.user.id, readAt: date))
        return guidePoints
    }

    static func hasRead(_ guideId: UUID, inWeekOf date: Date = Date(), in data: AppData) -> Bool {
        let interval = Self.week(containing: date)
        return data.guideReads.contains { $0.guideId == guideId && interval.contains($0.readAt) }
    }

    static func guide(for tree: TreeKind) -> Guide? {
        SeedData.guides.first { $0.tree == tree }
    }
}
