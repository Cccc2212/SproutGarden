import SwiftUI

// MARK: - Garden Home

struct GardenView: View {

    @Environment(AppState.self) private var appState
    @Environment(\.colorScheme) private var colorScheme

    @State private var showCheckIn = false
    @State private var showProfile = false
    @State private var showNotifications = false
    @State private var selectedTree: GardenTreeSelection?

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                todayCard
                gardenScene
                progressCard
                    .padding(.horizontal, 16)
            }
            .padding(.top, 12)
            .padding(.bottom, 28)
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
        }
        .sheet(isPresented: $showNotifications) {
            NotificationsView()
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

    private var todayCard: some View {
        let weather = appState.todaysWeather
        let checkIn = appState.todaysCheckIn
        let title = checkIn == nil ? "Good to see you" : "\(weather.label) today"
        let message = checkIn.map { CheckInLogic.response(for: $0.mood) }
            ?? "How are you feeling today?"

        return VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("TODAY")
                        .font(.sprout(11, .heavy))
                        .tracking(1)
                        .foregroundStyle(Color.sproutMuted)
                    Text(title)
                        .font(.sprout(24, .bold))
                        .foregroundStyle(Color.sproutGreenDark)
                    Text(message)
                        .font(.sprout(15, .semibold))
                        .foregroundStyle(Color.sproutMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 8)
                if let mood = checkIn?.mood {
                    MoodFace(mood: mood, size: 44)
                } else if let icon = weather.assetName {
                    Image(icon)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 44, height: 44)
                        .accessibilityHidden(true)
                }
            }

            PillButton(title: "Check in", fullWidth: true) {
                showCheckIn = true
            }
            .checkInPulse()
        }
        .padding(18)
        .background(Color.sproutCard, in: RoundedRectangle(cornerRadius: 26))
        .shadow(color: Color.black.opacity(0.06), radius: 10, y: 5)
        .bubblePopIn()
        .padding(.horizontal, 16)
    }

    // MARK: - Garden (trees + Sprout)

    private var gardenScene: some View {
        let weather = appState.todaysWeather
        return VStack(spacing: 8) {
            // Today's sky, set by the check-in mood
            HStack(spacing: 6) {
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

/// Sun, clouds and rain drawn over the garden sky, based on today's check-in.
private struct WeatherLayer: View {
    var weather: Weather

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var falling = false

    private var isGrey: Bool {
        weather == .rain || weather == .overcast || weather == .quiet
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                if weather.showsSun {
                    ZStack {
                        Circle()
                            .fill(Color(sproutHex: 0xF7D774).opacity(0.25))
                            .frame(width: 92, height: 92)
                        Circle()
                            .fill(Color(sproutHex: 0xF7D774).opacity(weather == .partly ? 0.6 : 0.95))
                            .frame(width: 56, height: 56)
                    }
                    .position(x: geo.size.width - 56, y: 64)
                }

                if weather != .sunny && weather != .neutral {
                    cloud(width: 120).position(x: geo.size.width * 0.3, y: 78)
                    cloud(width: 92).position(x: geo.size.width * 0.72, y: 104)
                }

                if weather.showsRain {
                    ForEach(0..<16, id: \.self) { index in
                        Capsule()
                            .fill(Color(sproutHex: 0x7F95AE).opacity(0.55))
                            .frame(width: 2, height: 12)
                            .rotationEffect(.degrees(15))
                            .position(
                                x: geo.size.width * (CGFloat(index % 8) + 0.5) / 8,
                                y: 120 + CGFloat(index / 8) * 46 + (falling ? 26 : 0)
                            )
                    }
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.linear(duration: 0.9).repeatForever(autoreverses: false)) {
                falling = true
            }
        }
    }

    private func cloud(width: CGFloat) -> some View {
        let tint = isGrey ? Color(sproutHex: 0xC4CCD4) : Color.white
        return ZStack {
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
        .foregroundStyle(tint.opacity(0.85))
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
}
