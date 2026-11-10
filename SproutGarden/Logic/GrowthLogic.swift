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

    /// Share of the week's target needed to reach this stage.
    var share: Double {
        switch self {
        case .seed: return 0
        case .sprout: return 1.0 / 6.0
        case .sapling: return 0.5
        case .blooming: return 1
        }
    }

    /// Points needed for this stage when a tree needs `target` points to bloom.
    func minPoints(target: Int) -> Int {
        Int((Double(target) * share).rounded())
    }

    var next: GrowthStage? { GrowthStage(rawValue: rawValue + 1) }
}

/// One tree's growth this week, ready to show on screen.
struct TreeGrowth {
    let tree: TreeKind
    let learningPoints: Int
    let practicePoints: Int
    let reflectionPoints: Int
    /// Points this tree needs to bloom this week.
    let target: Int

    /// Everything earned for this tree this week.
    var weeklyPoints: Int { learningPoints + practicePoints + reflectionPoints }

    /// Once a tree blooms it stays full until the week ends.
    var isGrown: Bool { weeklyPoints >= target }

    /// Points shown on the tree (never more than the target).
    var points: Int { min(weeklyPoints, target) }

    var stage: GrowthStage { GrowthLogic.stage(forPoints: points, target: target) }

    /// 0...1 towards blooming. Stays at 1 once grown.
    var progress: Double {
        guard target > 0 else { return 0 }
        return min(1, Double(points) / Double(target))
    }

    /// Points still needed for the next stage, or nil when blooming.
    var pointsToNextStage: Int? {
        guard let next = stage.next else { return nil }
        return max(0, next.minPoints(target: target) - points)
    }
}

/// Growth shows learning and practice, never a wellbeing score.
/// Each week, every tree can bloom once. A bloomed tree stays full until the week ends,
/// then all trees start fresh. Each bloom adds 1 to the "total trees grown" (no limit).
/// The bloom target goes up a little each week, so it gets harder as you grow.
enum GrowthLogic {
    static let guidePoints = 20
    static let challengePoints = 10
    static let reflectionPoints = 5

    static let startingTarget = 90
    static let weeklyIncrease = 30
    static let maxTarget = 240

    static func stage(forPoints points: Int, target: Int) -> GrowthStage {
        GrowthStage.allCases.last { points >= $0.minPoints(target: target) } ?? .seed
    }

    /// The calendar week (Monday to Sunday in Australia) that contains `date`.
    static func week(containing date: Date) -> DateInterval {
        SproutDate.calendar.dateInterval(of: .weekOfYear, for: date)
            ?? DateInterval(start: SproutDate.startOfDay(date), duration: 7 * 24 * 60 * 60)
    }

    /// The first week the user did anything in the app.
    static func firstActiveWeek(in data: AppData) -> Date? {
        let dates = data.checkIns.map { $0.date } + allGrowthDates(in: data)
        guard let first = dates.min() else { return nil }
        return week(containing: first).start
    }

    /// How many points a tree needs to bloom in the week containing `date`.
    /// Week 1: 90, week 2: 120, week 3: 150 ... up to 240.
    static func target(forWeekOf date: Date, in data: AppData) -> Int {
        guard let first = firstActiveWeek(in: data) else { return startingTarget }
        let thisWeek = week(containing: date).start
        let weeks = SproutDate.calendar.dateComponents([.weekOfYear], from: first, to: thisWeek).weekOfYear ?? 0
        return min(startingTarget + max(0, weeks) * weeklyIncrease, maxTarget)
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
            reflectionPoints: reflected * reflectionPoints,
            target: target(forWeekOf: date, in: data)
        )
    }

    /// This week's growth for a tree.
    static func growth(for tree: TreeKind, in data: AppData, now: Date = Date()) -> TreeGrowth {
        weeklyPoints(for: tree, inWeekOf: now, in: data)
    }

    /// Every tree that has bloomed, across all weeks (one per tree per week).
    static func treesGrown(in data: AppData) -> Int {
        let weekStarts = Set(allGrowthDates(in: data).map { week(containing: $0).start })
        var total = 0
        for start in weekStarts {
            for tree in TreeKind.allCases where weeklyPoints(for: tree, inWeekOf: start, in: data).isGrown {
                total += 1
            }
        }
        return total
    }

    private static func allGrowthDates(in data: AppData) -> [Date] {
        data.guideReads.map { $0.readAt } + data.completions.map { $0.date } + data.reflections.map { $0.date }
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
