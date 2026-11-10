import SwiftUI

// MARK: - Challenges

struct ChallengesView: View {

    @Environment(AppState.self) private var appState

    @State private var filter: TreeKind?
    @State private var showCreate = false
    @State private var openChallenge: Challenge?
    @State private var showIdeas = true
    @State private var showAllIdeas = false

    private var filtered: [Challenge] {
        let all = appState.challenges
        guard let filter else { return all }
        return all.filter { $0.tree == filter }
    }

    private var yours: [Challenge] { filtered.filter { $0.isCustom } }
    private var ideas: [Challenge] { filtered.filter { !$0.isCustom } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                filterChips
                yourChallenges
                ideasSection
            }
            .padding(16)
            .padding(.bottom, 20)
        }
        .background(Color.sproutCream)
        .safeAreaInset(edge: .top, spacing: 0) {
            SproutHeader(title: "Challenges")
        }
        .sheet(isPresented: $showCreate) {
            CreateChallengeView()
                .environment(appState)
        }
        .sheet(item: $openChallenge) { challenge in
            ChallengeDetailView(challenge: challenge)
                .environment(appState)
        }
    }

    // MARK: - Filter

    private var filterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ChipView(title: "All", isSelected: filter == nil) { filter = nil }
                ForEach(TreeKind.allCases, id: \.self) { tree in
                    ChipView(title: tree.name, isSelected: filter == tree) { filter = tree }
                }
            }
        }
    }

    // MARK: - Your challenges

    private var yourChallenges: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Your challenges")
                .font(.sprout(19, .heavy))
                .foregroundStyle(Color.sproutInk)

            if yours.isEmpty {
                VStack(spacing: 10) {
                    Text("Make one that fits your day")
                        .font(.sprout(16, .heavy))
                        .foregroundStyle(Color.sproutInk)
                    Text("Choose the tree, how long it takes and the steps. It grows your garden just like the ideas below.")
                        .font(.sprout(13, .semibold))
                        .foregroundStyle(Color.sproutMuted)
                        .multilineTextAlignment(.center)
                    PillButton(title: "Create a challenge", systemImage: "plus") {
                        showCreate = true
                    }
                }
                .padding(18)
                .frame(maxWidth: .infinity)
                .background(Color.sproutCard, in: RoundedRectangle(cornerRadius: 20))
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.sproutBorder, style: StrokeStyle(lineWidth: 1, dash: [5, 4])))
            } else {
                ForEach(yours) { challenge in
                    challengeButton(challenge)
                        .contextMenu {
                            Button(role: .destructive) {
                                appState.removeChallenge(challenge)
                            } label: {
                                Label("Remove", systemImage: "trash")
                            }
                        }
                }
                Text("Press and hold a challenge to remove it.")
                    .font(.sprout(12, .semibold))
                    .foregroundStyle(Color.sproutMuted)
            }
        }
    }

    // MARK: - All challenges (collapsible, 3 shown first)

    private var ideasSection: some View {
        let shown = showAllIdeas ? ideas : Array(ideas.prefix(3))
        return VStack(alignment: .leading, spacing: 10) {
            Button {
                withAnimation(.easeOut(duration: 0.2)) { showIdeas.toggle() }
            } label: {
                HStack {
                    Text("Challenges")
                        .font(.sprout(19, .heavy))
                        .foregroundStyle(Color.sproutInk)
                    Text("\(ideas.count)")
                        .font(.sprout(13, .heavy))
                        .foregroundStyle(Color.sproutMuted)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(Color.sproutGreenDark)
                        .rotationEffect(.degrees(showIdeas ? 0 : -90))
                }
                .frame(minHeight: 40)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityValue(showIdeas ? "Expanded" : "Collapsed")

            if showIdeas {
                ForEach(shown) { challenge in
                    challengeButton(challenge)
                }
                if ideas.count > 3 {
                    Button(showAllIdeas ? "Show less" : "Show all \(ideas.count)") {
                        withAnimation(.easeOut(duration: 0.2)) { showAllIdeas.toggle() }
                    }
                    .font(.sprout(14, .heavy))
                    .foregroundStyle(Color.sproutGreenDark)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                }
            }
        }
    }

    private func challengeButton(_ challenge: Challenge) -> some View {
        Button {
            openChallenge = challenge
        } label: {
            ChallengeRow(challenge: challenge, isDone: appState.isDoneToday(challenge))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview

#Preview {
    ChallengesView()
        .environment(AppState(preview: true))
}
