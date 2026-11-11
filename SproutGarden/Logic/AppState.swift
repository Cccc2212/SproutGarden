import Foundation
import Observation

/// The next small thing to suggest on the Garden (shown as a subtle hint).
enum NextStep {
    case checkIn, challenge, reflect, learn

    var text: String {
        switch self {
        case .checkIn: return "Check in to set today’s sky"
        case .challenge: return "Try one small challenge"
        case .reflect: return "Reflect on your day"
        case .learn: return "Learn something in a tree"
        }
    }

    var symbol: String {
        switch self {
        case .checkIn: return "sun.max.fill"
        case .challenge: return "flag.fill"
        case .reflect: return "book.fill"
        case .learn: return "leaf.fill"
        }
    }
}

/// The one shared object every screen reads from.
/// It holds the saved AppData and saves after every change.
///
/// Set up once in SproutGardenApp:  .environment(appState)
/// Use in a view:                   @Environment(AppState.self) private var appState
@Observable
final class AppState {

    private(set) var data: AppData

    init() {
        data = Storage.load() ?? AppData.newUser()
    }

    /// For previews: starts empty and doesn't touch saved data.
    init(preview: Bool) {
        data = AppData.newUser()
        isPreview = preview
    }

    @ObservationIgnored private var isPreview = false

    /// Called after every save. AccountService uses it to back up to the cloud.
    @ObservationIgnored var onSave: ((AppData) -> Void)?

    /// Which tab is showing. Not saved; lets hints jump to another tab.
    var selectedTab: SproutTab = .garden

    private func update(_ change: (inout AppData) -> Void) {
        change(&data)
        if !isPreview {
            Storage.save(data)
            onSave?(data)
        }
    }

    /// Replaces everything, for example with a garden downloaded after logging in.
    func replaceAll(with newData: AppData) {
        data = newData
        if !isPreview { Storage.save(data) }
    }

    // MARK: - Profile

    var user: User { data.user }

    /// The user's first name, or "" if they haven't set one.
    var displayName: String {
        let name = data.user.name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard name != "Sprout" else { return "" }
        return name.components(separatedBy: " ").first ?? name
    }

    func setName(_ name: String) {
        let cleaned = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty else { return }
        update { $0.user.name = cleaned }
    }

    /// A subtle suggestion for what to do next today.
    var nextStep: NextStep? {
        let today = Date()
        if todaysCheckIn == nil { return .checkIn }
        if !data.completions.contains(where: { SproutDate.isSameDay($0.date, today) }) { return .challenge }
        if todaysReflection == nil { return .reflect }
        if !data.guideReads.contains(where: { SproutDate.isSameDay($0.readAt, today) }) { return .learn }
        return nil
    }

    func updateProfile(name: String, buddy: BuddyKind, colour: String) {
        let cleaned = name.trimmingCharacters(in: .whitespacesAndNewlines)
        update {
            $0.user.name = cleaned.isEmpty ? "Sprout" : cleaned
            $0.user.buddyKind = buddy
            $0.user.colour = colour
        }
    }

    var moodWeatherOn: Bool { data.moodWeatherOn }

    func setMoodWeather(_ on: Bool) {
        update { $0.moodWeatherOn = on }
    }

    /// Clears everything and starts a new user.
    func resetAll() {
        if !isPreview { Storage.reset() }
        data = AppData.newUser()
    }

    /// Clears check-ins, reflections, challenges and growth, but keeps the name and character.
    func resetGarden() {
        let user = data.user
        resetAll()
        updateProfile(name: user.name, buddy: user.buddyKind, colour: user.colour)
        resetCount += 1
    }

    /// Goes up each time the garden is reset, so screens can clear what's typed in them.
    var resetCount = 0

    // MARK: - Check-ins

    var todaysCheckIn: CheckIn? { CheckInLogic.checkIn(on: Date(), in: data) }
    var todaysWeather: Weather { WeatherLogic.todaysWeather(in: data) }

    @discardableResult
    func checkIn(mood: Mood, factors: [Factor]) -> CheckIn {
        var saved: CheckIn?
        update { saved = CheckInLogic.save(mood: mood, factors: factors, in: &$0) }
        return saved!
    }

    func suggestion(for checkIn: CheckIn) -> Suggestion? {
        SuggestionLogic.suggestion(for: checkIn, in: data)
    }

    func checkIns(inMonthOf date: Date) -> [CheckIn] {
        CheckInLogic.checkIns(inMonthOf: date, in: data)
    }

    // MARK: - Challenges

    var challenges: [Challenge] { ChallengeLogic.all(in: data) }

    func challenges(for tree: TreeKind) -> [Challenge] {
        ChallengeLogic.challenges(for: tree, in: data)
    }

    @discardableResult
    func createChallenge(title: String, tree: TreeKind, level: Level = .easy, minutes: Int, why: String = "A small step for your wellbeing.", steps: [String] = []) -> Challenge {
        var created: Challenge?
        update { created = ChallengeLogic.create(title: title, tree: tree, level: level, minutes: minutes, why: why, steps: steps, in: &$0) }
        return created!
    }

    func removeChallenge(_ challenge: Challenge) {
        update { ChallengeLogic.remove(id: challenge.id, in: &$0) }
    }

    /// Returns the growth points earned (0 if it was already done today).
    @discardableResult
    func complete(_ challenge: Challenge, manual: Bool = false) -> Int {
        var points = 0
        update { points = ChallengeLogic.complete(id: challenge.id, manual: manual, in: &$0) }
        return points
    }

    func isDoneToday(_ challenge: Challenge) -> Bool {
        ChallengeLogic.isDone(id: challenge.id, in: data)
    }

    // MARK: - Reflections

    /// Saves today's reflection. The mood also sets today's sky, the same as a check-in.
    @discardableResult
    func reflect(on challenge: Challenge?, mood: Mood, helped: Helped, again: Again, note: String = "") -> Reflection {
        var saved: Reflection?
        update {
            saved = ReflectionLogic.save(challengeId: challenge?.id, mood: mood, helped: helped, again: again, note: note, in: &$0)
            let factors = CheckInLogic.checkIn(on: Date(), in: $0)?.factors ?? []
            _ = CheckInLogic.save(mood: mood, factors: factors, in: &$0)
        }
        return saved!
    }

    /// Today's reflection, if there is one (there's only ever one per day).
    var todaysReflection: Reflection? { ReflectionLogic.todays(in: data) }

    func recentReflections(limit: Int? = nil) -> [Reflection] {
        ReflectionLogic.recent(in: data, limit: limit)
    }

    // MARK: - Habits

    func setHabit(for challenge: Challenge, plan: HabitPlan, days: [String] = []) {
        update { HabitLogic.set(challengeId: challenge.id, plan: plan, days: days, in: &$0) }
    }

    func habit(for challenge: Challenge) -> Habit? {
        HabitLogic.habit(for: challenge.id, in: data)
    }

    var habitsDueToday: [Habit] { HabitLogic.dueToday(in: data) }

    // MARK: - Learning and growth

    /// Marks a learning topic as read. Returns the points earned (0 if already learned this week).
    @discardableResult
    func markLearned(_ topic: LearnTopic) -> Int {
        var points = 0
        update { points = GrowthLogic.markGuideRead(topic.id, in: &$0) }
        return points
    }

    func hasLearnedThisWeek(_ topic: LearnTopic) -> Bool {
        GrowthLogic.hasRead(topic.id, in: data)
    }

    @discardableResult
    func markGuideRead(_ guide: Guide) -> Int {
        var points = 0
        update { points = GrowthLogic.markGuideRead(guide.id, in: &$0) }
        return points
    }

    func hasRead(_ guide: Guide) -> Bool {
        GrowthLogic.hasRead(guide.id, in: data)
    }

    /// This week's growth for a tree (trees start fresh every week).
    func growth(for tree: TreeKind) -> TreeGrowth {
        GrowthLogic.growth(for: tree, in: data)
    }

    /// Stage number 0...3 for TreeView and .growthPop(trigger:).
    func stage(for tree: TreeKind) -> Int {
        growth(for: tree).stage.rawValue
    }

    /// Every tree fully grown so far. Unlimited, never goes down.
    var treesGrown: Int { GrowthLogic.treesGrown(in: data) }

    // MARK: - This week

    func challenge(id: UUID) -> Challenge? {
        ChallengeLogic.challenge(id: id, in: data)
    }

    /// Challenges completed this week, newest first.
    var completionsThisWeek: [Completion] {
        let week = GrowthLogic.week(containing: Date())
        return data.completions
            .filter { week.contains($0.date) }
            .sorted { $0.date > $1.date }
    }

    // MARK: - Insights

    var weekStrip: [DayMood] { InsightsLogic.weekStrip(in: data) }

    /// The latest reflection saved on a day (for the month calendar).
    func latestReflection(on day: Date) -> Reflection? {
        InsightsLogic.latestReflection(on: day, in: data)
    }
    var weeklySummary: String { InsightsLogic.summary(in: data) }
}
