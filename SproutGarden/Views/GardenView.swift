import SwiftUI

// MARK: - Garden Home

struct GardenView: View {

    @Environment(AppState.self) private var appState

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
                Label("\(appState.treesGrown)", systemImage: "tree.fill")
                    .font(.sprout(14, .heavy))
                    .foregroundStyle(Color.sproutGreenDark)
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
                        ProgressView(value: Double(growth.points), total: Double(GrowthLogic.pointsToBloom))
                            .tint(tree.tint)
                    }
                }
            }

            Text(done.isEmpty
                 ? "No challenges done yet this week. Pick a small one below."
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
        .background(Color.white, in: RoundedRectangle(cornerRadius: 26))
        .shadow(color: Color.black.opacity(0.06), radius: 10, y: 5)
        .bubblePopIn()
        .padding(.horizontal, 16)
    }

    // MARK: - Garden (trees + Sprout)

    private var gardenScene: some View {
        VStack(spacing: 8) {
            HStack {
                Spacer()
                Label("\(appState.treesGrown) grown", systemImage: "tree.fill")
                    .font(.sprout(13, .heavy))
                    .foregroundStyle(Color.sproutGreenDark)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.white.opacity(0.8), in: Capsule())
                    .accessibilityLabel("\(appState.treesGrown) trees fully grown so far")
            }

            HStack(alignment: .bottom, spacing: 4) {
                ForEach(TreeKind.allCases, id: \.self) { tree in
                    treeColumn(tree)
                }
            }
            .padding(.top, 8)

        }
        .padding(16)
        .background(
            LinearGradient(
                colors: [appState.todaysWeather.skyColor, Color(sproutHex: 0xE4EED9), Color(sproutHex: 0xC9DDA6)],
                startPoint: .top,
                endPoint: .bottom
            ),
            in: RoundedRectangle(cornerRadius: 28)
        )
        .padding(.horizontal, 16)
    }

    private func treeColumn(_ tree: TreeKind) -> some View {
        let growth = appState.growth(for: tree)
        let index = TreeKind.allCases.firstIndex(of: tree) ?? 0
        return Button {
            selectedTree = GardenTreeSelection(index: index)
        } label: {
            VStack(spacing: 6) {
                TreeView(kind: tree, stage: growth.stage.rawValue, width: 104)
                    .growthPop(trigger: growth.stage.rawValue)
                    .treeSway(delay: Double(index) * 1.6)
                Text(tree.name)
                    .font(.sprout(15, .heavy))
                    .foregroundStyle(tree.tint)
                ProgressView(value: growth.progressToNextStage)
                    .tint(tree.tint)
                    .padding(.horizontal, 10)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(tree.title), \(growth.stage.name)")
        .accessibilityHint("Opens this tree")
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
