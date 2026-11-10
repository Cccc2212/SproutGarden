import SwiftUI

// MARK: - Garden Home

struct GardenView: View {

    @Environment(AppState.self) private var appState
    @Environment(AccountService.self) private var account
    @Environment(\.colorScheme) private var colorScheme

    @State private var showCheckIn = false
    @State private var showProfile = false
    @State private var showNotifications = false
    @State private var selectedTree: GardenTreeSelection?

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                todayCard
                nextStepHint
                gardenScene
                progressCard
                    .padding(.horizontal, 16)
            }
            .padding(.top, 12)
            .padding(.bottom, 28)
            .animation(.easeInOut(duration: 0.3), value: appState.nextStep)
        }
        .background(Color.sproutCream)
        .safeAreaInset(edge: .top, spacing: 0) {
            SproutHeader(onLogoTap: { showProfile = true }) {
                Button {
                    showNotifications = true
                } label: {
                    Image(systemName: "bell.fill")
                        .font(.system(size: 19, weight: .semibold))
                        .foregroundStyle(Color.sproutGreenDark)
                        .frame(width: 44, height: 44)
                        .background(Color.sproutCard, in: Circle())
                        .overlay(Circle().stroke(Color.sproutBorder, lineWidth: 1))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Notifications")
            }
        }

        // MARK: - Sheets

        .sheet(isPresented: $showCheckIn) {
            CheckInView()
                .environment(appState)
        }
        .sheet(isPresented: $showProfile) {
            CustomiseView()
                .environment(appState)
                .environment(account)
        }
        .sheet(isPresented: $showNotifications) {
            NotificationsView()
                .environment(appState)
        }
        .sheet(item: $selectedTree) { selection in
            NavigationStack {
                TreeDetailView(treeIndex: selection.index)
            }
            .environment(appState)
        }
    }

    // MARK: - Progress (this week)

    private var progressCard: some View {
        let done = appState.completionsThisWeek
        return VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text("Your progress this week")
                    .font(.sprout(18, .heavy))
                    .foregroundStyle(Color.sproutInk)
                InfoButton(
                    title: "How growth works",
                    message: "Learn a guide (+\(GrowthLogic.guidePoints)), finish a challenge (+\(GrowthLogic.challengePoints)) or reflect after one (+\(GrowthLogic.reflectionPoints)). When a tree blooms it stays full until the week ends and adds 1 to your total trees. Every week the trees start fresh and need a few more points to bloom."
                )
                Spacer()
                Label("\(appState.treesGrown) total trees", systemImage: "tree.fill")
                    .font(.sprout(14, .heavy))
                    .foregroundStyle(Color.sproutGreenDark)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.sproutGreenSoft, in: Capsule())
                    .accessibilityLabel("\(appState.treesGrown) trees grown in total")
            }

            ForEach(TreeKind.allCases, id: \.self) { tree in
                let growth = appState.growth(for: tree)
                HStack(spacing: 10) {
                    TreeView(kind: tree, stage: growth.stage.rawValue, width: 30)
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(tree.name)
                                .font(.sprout(13, .heavy))
                                .foregroundStyle(tree.tint)
                            Spacer()
                            Text(growth.stage.name)
                                .font(.sprout(12, .bold))
                                .foregroundStyle(Color.sproutMuted)
                        }
                        GrowthBar(progress: growth.progress, tint: tree.tint)
                    }
                }
            }

            Text(done.isEmpty
                 ? "No challenges done yet this week. Find one in the Challenges tab."
                 : "\(done.count) challenge\(done.count == 1 ? "" : "s") done this week. Nice work.")
                .font(.sprout(13, .semibold))
                .foregroundStyle(Color.sproutMuted)

            if !done.isEmpty {
                CollapsibleSection("What you did", summary: "\(done.count)") {
                    ForEach(done) { completion in
                        if let challenge = appState.challenge(id: completion.challengeId) {
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(challenge.tree.tint)
                                Text(challenge.title)
                                    .font(.sprout(14, .bold))
                                    .foregroundStyle(Color.sproutInk)
                                Spacer()
                                Text(completion.date.formatted(.dateTime.weekday(.abbreviated)))
                                    .font(.sprout(12, .bold))
                                    .foregroundStyle(Color.sproutMuted)
                            }
                        }
                    }
                }
            }
        }
        .padding(16)
        .background(Color.sproutCard, in: RoundedRectangle(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(Color.sproutBorder, lineWidth: 1))
    }

    // MARK: - Check-in (top)
    // Tinted like today's sky, so it reads as "this sets the weather".

    private var todayCard: some View {
        let weather = appState.todaysWeather
        let checkIn = appState.todaysCheckIn
        let name = appState.displayName
        let title = checkIn == nil
            ? (name.isEmpty ? "Good to see you" : "Good to see you, \(name)")
            : "\(weather.label) today"
        let message = checkIn.map { CheckInLogic.response(for: $0.mood) }
            ?? "How are you feeling? Your answer sets the weather in your garden."
        let isNext = appState.nextStep == .checkIn

        return VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("TODAY’S CHECK-IN")
                        .font(.sprout(11, .heavy))
                        .tracking(1)
                        .foregroundStyle(Color.sproutMuted)
                    Text(title)
                        .font(.sprout(23, .bold))
                        .foregroundStyle(Color.sproutGreenDark)
                    Text(message)
                        .font(.sprout(15, .semibold))
                        .foregroundStyle(Color.sproutInk.opacity(0.8))
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 4)
                ZStack(alignment: .bottomTrailing) {
                    if let icon = weather.assetName {
                        Image(icon)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 62, height: 62)
                    } else {
                        Image(systemName: "cloud.sun.fill")
                            .symbolRenderingMode(.multicolor)
                            .font(.system(size: 38))
                            .frame(width: 62, height: 62)
                    }
                    if let mood = checkIn?.mood {
                        MoodFace(mood: mood, size: 30)
                            .offset(x: 6, y: 6)
                    }
                }
                .accessibilityHidden(true)
            }

            if checkIn == nil {
                PillButton(title: "Check in", systemImage: "arrow.right", fullWidth: true) {
                    showCheckIn = true
                }
                .checkInPulse()
            } else {
                HStack {
                    Label("Your mood set this sky", systemImage: "cloud.sun")
                        .font(.sprout(12, .bold))
                        .foregroundStyle(Color.sproutMuted)
                    Spacer()
                    Button("Update") { showCheckIn = true }
                        .font(.sprout(13, .heavy))
                        .foregroundStyle(Color.sproutGreenDark)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 7)
                        .background(Color.sproutCard.opacity(0.9), in: Capsule())
                }
            }
        }
        .padding(18)
        .background {
            RoundedRectangle(cornerRadius: 26)
                .fill(Color.sproutCard)
                .overlay(
                    LinearGradient(
                        colors: [weather.skyColor.opacity(colorScheme == .dark ? 0.28 : 0.75), weather.skyColor.opacity(0)],
                        startPoint: .topTrailing,
                        endPoint: .bottomLeading
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 26))
                )
        }
        .overlay(
            RoundedRectangle(cornerRadius: 26)
                .stroke(isNext ? Color.sproutGreen.opacity(0.55) : Color.sproutBorder, lineWidth: isNext ? 2 : 1)
        )
        .shadow(color: Color.black.opacity(0.07), radius: 10, y: 5)
        .bubblePopIn()
        .animation(.easeInOut(duration: 0.5), value: weather)
        .padding(.horizontal, 16)
    }

    // MARK: - Next step (subtle)
    // After checking in, a small line points to the next thing to try today.

    @ViewBuilder
    private var nextStepHint: some View {
        if let step = appState.nextStep, step != .checkIn {
            Button {
                go(to: step)
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: step.symbol)
                        .font(.system(size: 12, weight: .bold))
                    Text("Next: \(step.text)")
                        .font(.sprout(13, .heavy))
                    Image(systemName: "chevron.right")
                        .font(.system(size: 11, weight: .bold))
                }
                .foregroundStyle(Color.sproutGreenDark)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Color.sproutGreenSoft.opacity(0.7), in: Capsule())
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 16)
            .padding(.top, -6)
            .transition(.opacity.combined(with: .move(edge: .top)))
            .accessibilityHint("Suggested next step")
        }
    }

    private func go(to step: NextStep) {
        switch step {
        case .checkIn:
            showCheckIn = true
        case .challenge:
            appState.selectedTab = .challenges
        case .reflect:
            appState.selectedTab = .reflect
        case .learn:
            // Open the tree with the least growth this week
            let tree = TreeKind.allCases.min { appState.growth(for: $0).progress < appState.growth(for: $1).progress } ?? .physical
            selectedTree = GardenTreeSelection(index: TreeKind.allCases.firstIndex(of: tree) ?? 0)
        }
    }

    // MARK: - Garden (trees + Sprout)

    private var gardenScene: some View {
        let weather = appState.todaysWeather
        return VStack(spacing: 8) {
            // Today's sky, set by the check-in mood (tap to check in)
            Button { showCheckIn = true } label: { HStack(spacing: 6) {
                if let icon = weather.assetName {
                    Image(icon)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 22, height: 22)
                } else {
                    Image(systemName: "cloud.sun")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color.sproutGreenDark)
                }
                Text(skyLabel(weather))
                    .font(.sprout(12, .heavy))
                    .foregroundStyle(Color.sproutGreenDark)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color.sproutCard.opacity(0.85), in: Capsule())
            }
            .buttonStyle(.plain)
            .accessibilityHint("Opens today’s check-in")
            .frame(maxWidth: .infinity, alignment: .leading)

            Spacer(minLength: 70)

            HStack(alignment: .bottom, spacing: 4) {
                ForEach(TreeKind.allCases, id: \.self) { tree in
                    treeColumn(tree)
                }
            }

            // Hint for new users: guides live inside each tree
            Label("Tap a tree to find its guides and grow it", systemImage: "book.fill")
                .font(.sprout(12, .heavy))
                .foregroundStyle(Color.sproutGreenDark)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(Color.sproutCard.opacity(0.85), in: Capsule())
                .padding(.top, 4)
        }
        .padding(16)
        .frame(minHeight: 340)
        .background {
            ZStack {
                LinearGradient(
                    colors: colorScheme == .dark
                        ? [weather.skyColor.opacity(0.3), Color(sproutHex: 0x252C1F), Color(sproutHex: 0x2E3B22)]
                        : [weather.skyColor, Color(sproutHex: 0xE4EED9), Color(sproutHex: 0xC9DDA6)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                WeatherLayer(weather: weather)
            }
            .clipShape(RoundedRectangle(cornerRadius: 28))
        }
        .animation(.easeInOut(duration: 0.6), value: weather)
        .padding(.horizontal, 16)
    }

    private func skyLabel(_ weather: Weather) -> String {
        if appState.todaysCheckIn == nil { return "Check in to set today’s sky" }
        if weather == .neutral { return "Calm sky" }
        return "\(weather.label) · from your check-in"
    }

    private func earlyStageScale(_ stage: GrowthStage) -> CGFloat {
        switch stage {
        case .seed: return 1.7
        case .sprout: return 1.35
        default: return 1
        }
    }

    private func treeColumn(_ tree: TreeKind) -> some View {
        let growth = appState.growth(for: tree)
        let index = TreeKind.allCases.firstIndex(of: tree) ?? 0
        return Button {
            selectedTree = GardenTreeSelection(index: index)
        } label: {
            VStack(spacing: 6) {
                TreeView(kind: tree, stage: growth.stage.rawValue, width: 104)
                    // Only the visible tree is tappable, not the empty sky above it
                    .contentShape(TreeHitShape(stage: growth.stage))
                    // Seed and Sprout art is small, so show it a little bigger
                    .scaleEffect(earlyStageScale(growth.stage), anchor: .bottom)
                    .growthPop(trigger: growth.stage.rawValue)
                    .treeSway(delay: Double(index) * 1.6)
                Text(tree.name)
                    .font(.sprout(15, .heavy))
                    .foregroundStyle(tree.tint)
                Text(growth.stage.name)
                    .font(.sprout(12, .bold))
                    .foregroundStyle(Color.sproutMuted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                GrowthBar(progress: growth.progress, tint: tree.tint)
                    .padding(.horizontal, 12)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(tree.title), \(growth.stage.name)")
        .accessibilityHint("Opens this tree")
    }
}

// MARK: - Weather

/// Sun, drifting clouds, rain and thunder over the garden sky, based on today's check-in.
/// Stressed = rain with thunder, Down = drizzle and mist, Tired = heavy clouds.
private struct WeatherLayer: View {
    var weather: Weather

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30, paused: reduceMotion)) { context in
            let t = reduceMotion ? 0 : context.date.timeIntervalSinceReferenceDate
            GeometryReader { geo in
                let size = geo.size
                ZStack {
                    if weather.showsSun {
                        sun(t)
                            .position(x: size.width - 58, y: 62)
                    }

                    ForEach(Array(clouds.enumerated()), id: \.offset) { _, cloud in
                        cloudShape(width: cloud.width)
                            .position(
                                x: drift(start: cloud.x, speed: cloud.speed, width: cloud.width, in: size.width, t: t),
                                y: cloud.y
                            )
                    }

                    if dropCount > 0 {
                        Canvas { ctx, canvasSize in
                            drawRain(in: &ctx, size: canvasSize, t: t)
                        }
                    }

                    if weather == .quiet {
                        LinearGradient(colors: [.clear, Color.white.opacity(0.35)], startPoint: .center, endPoint: .bottom)
                    }

                    if weather == .rain {
                        let flash = thunderFlash(t)
                        Color.white.opacity(flash * 0.45)
                        Bolt()
                            .fill(Color(sproutHex: 0xFFF3B0))
                            .frame(width: 26, height: 58)
                            .position(x: size.width * 0.62, y: 128)
                            .opacity(flash)
                    }
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    // MARK: Sun

    private func sun(_ t: Double) -> some View {
        let strength = weather == .partly ? 0.6 : 0.95
        return ZStack {
            ForEach(0..<8, id: \.self) { ray in
                Capsule()
                    .fill(Color(sproutHex: 0xF7D774).opacity(strength * 0.6))
                    .frame(width: 4, height: 14)
                    .offset(y: -44)
                    .rotationEffect(.degrees(Double(ray) * 45 + t * 8))
            }
            Circle()
                .fill(Color(sproutHex: 0xF7D774).opacity(0.25))
                .frame(width: 86, height: 86)
                .scaleEffect(1 + 0.04 * sin(t * 1.4))
            Circle()
                .fill(Color(sproutHex: 0xF7D774).opacity(strength))
                .frame(width: 54, height: 54)
        }
    }

    // MARK: Clouds

    private struct CloudSpec { var x: Double; var y: CGFloat; var width: CGFloat; var speed: Double }

    private var clouds: [CloudSpec] {
        switch weather {
        case .sunny: return []
        case .neutral, .soft: return [CloudSpec(x: 0.25, y: 70, width: 96, speed: 6)]
        case .partly: return [CloudSpec(x: 0.2, y: 76, width: 116, speed: 7), CloudSpec(x: 0.7, y: 104, width: 88, speed: 10)]
        case .overcast, .quiet, .rain:
            return [CloudSpec(x: 0.1, y: 62, width: 140, speed: 5),
                    CloudSpec(x: 0.55, y: 88, width: 124, speed: 8),
                    CloudSpec(x: 0.9, y: 58, width: 110, speed: 6)]
        }
    }

    private var cloudColor: Color {
        switch weather {
        case .rain: return Color(sproutHex: 0x8E99A6)
        case .overcast, .quiet: return Color(sproutHex: 0xC4CCD4)
        default: return .white
        }
    }

    /// Slides a cloud slowly to the right, wrapping around.
    private func drift(start: Double, speed: Double, width: CGFloat, in total: CGFloat, t: Double) -> CGFloat {
        let span = Double(total + width)
        let x = (start * Double(total) + t * speed).truncatingRemainder(dividingBy: span)
        return CGFloat(x) - width / 2
    }

    private func cloudShape(width: CGFloat) -> some View {
        ZStack {
            Capsule()
                .frame(width: width, height: width * 0.32)
                .offset(y: width * 0.08)
            Circle()
                .frame(width: width * 0.46, height: width * 0.46)
                .offset(x: -width * 0.12, y: -width * 0.05)
            Circle()
                .frame(width: width * 0.36, height: width * 0.36)
                .offset(x: width * 0.16, y: -width * 0.01)
        }
        .foregroundStyle(cloudColor.opacity(0.9))
    }

    // MARK: Rain

    private var dropCount: Int {
        switch weather {
        case .rain: return 70
        case .quiet: return 22
        default: return 0
        }
    }

    private func drawRain(in ctx: inout GraphicsContext, size: CGSize, t: Double) {
        let heavy = weather == .rain
        let length: CGFloat = heavy ? 16 : 10
        let color = Color(sproutHex: heavy ? 0x5E7591 : 0x8FA3BA).opacity(heavy ? 0.6 : 0.45)
        let top: CGFloat = 90
        let height = size.height - top

        for index in 0..<dropCount {
            let a = random(index, 1), b = random(index, 2), c = random(index, 3)
            let speed = (heavy ? 320 : 150) + b * 120
            let y = top + CGFloat((c * Double(height) + t * speed).truncatingRemainder(dividingBy: Double(height + length)))
            let x = CGFloat(a) * size.width - (y - top) * 0.18
            var path = Path()
            path.move(to: CGPoint(x: x, y: y))
            path.addLine(to: CGPoint(x: x - length * 0.25, y: y + length))
            ctx.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: heavy ? 2 : 1.5, lineCap: .round))
        }
    }

    /// The same "random" number every frame for a given drop.
    private func random(_ index: Int, _ salt: Double) -> Double {
        let value = sin(Double(index) * 12.9898 + salt * 78.233) * 43758.5453
        return value - value.rounded(.down)
    }

    // MARK: Thunder

    /// Two quick flashes every 7 seconds.
    private func thunderFlash(_ t: Double) -> Double {
        guard !reduceMotion else { return 0 }
        let phase = t.truncatingRemainder(dividingBy: 7)
        if phase < 0.12 { return 1 }
        if phase > 0.22 && phase < 0.32 { return 0.6 }
        return 0
    }
}

/// A simple lightning bolt.
private struct Bolt: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width, h = rect.height
        path.move(to: CGPoint(x: w * 0.6, y: 0))
        path.addLine(to: CGPoint(x: 0, y: h * 0.55))
        path.addLine(to: CGPoint(x: w * 0.45, y: h * 0.55))
        path.addLine(to: CGPoint(x: w * 0.3, y: h))
        path.addLine(to: CGPoint(x: w, y: h * 0.4))
        path.addLine(to: CGPoint(x: w * 0.55, y: h * 0.4))
        path.closeSubpath()
        return path.offsetBy(dx: rect.minX, dy: rect.minY)
    }
}

/// Only the visible part of a tree is tappable (small trees have empty space above them).
private struct TreeHitShape: Shape {
    var stage: GrowthStage

    func path(in rect: CGRect) -> Path {
        let values: (CGFloat, CGFloat)
        switch stage {
        case .seed: values = (0.72, 0.22)
        case .sprout: values = (0.55, 0.2)
        case .sapling: values = (0.22, 0.08)
        case .blooming: values = (0, 0)
        }
        let (top, side) = values
        return Path(CGRect(
            x: rect.minX + rect.width * side,
            y: rect.minY + rect.height * top,
            width: rect.width * (1 - side * 2),
            height: rect.height * (1 - top)
        ))
    }
}

// MARK: - Selected Tree

private struct GardenTreeSelection: Identifiable {
    let index: Int
    var id: Int { index }
}

// MARK: - Preview

#Preview {
    GardenView()
        .environment(AppState(preview: true))
        .environment(AccountService())
}
