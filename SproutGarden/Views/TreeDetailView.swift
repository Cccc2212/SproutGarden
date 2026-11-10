import SwiftUI

// MARK: - Tree Detail View

struct TreeDetailView: View {

    @Environment(\.dismiss) private var dismiss
    @Environment(AppState.self) private var appState

    var treeIndex: Int = 0

    @State private var showGrowthInfo = false
    @State private var openChallenge: Challenge?

    private var tree: TreeKind {
        TreeKind.allCases[min(max(treeIndex, 0), 2)]
    }

    var body: some View {
        let growth = appState.growth(for: tree)

        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header(growth)
                progressCard(growth)
                learnSection
                challengesSection
            }
            .padding(16)
            .padding(.bottom, 20)
        }
        .background(tree.background.ignoresSafeArea())
        .safeAreaInset(edge: .top, spacing: 0) {
            HStack {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(tree.tint)
                        .frame(width: 42, height: 42)
                        .background(Color.sproutCard, in: Circle())
                }
                .accessibilityLabel("Back")

                Spacer()

                Text(tree.title.uppercased())
                    .font(.sprout(12, .heavy))
                    .tracking(1)
                    .foregroundStyle(tree.tint)

                Spacer()

                Color.clear.frame(width: 42, height: 42)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(tree.background.ignoresSafeArea(edges: .top))
        }
        .toolbar(.hidden, for: .navigationBar)
        .sheet(item: $openChallenge) { challenge in
            ChallengeDetailView(challenge: challenge)
                .environment(appState)
        }
    }

    // MARK: - Header

    private func header(_ growth: TreeGrowth) -> some View {
        HStack(spacing: 16) {
            TreeView(kind: tree, stage: growth.stage.rawValue, width: 96)
                .growthPop(trigger: growth.stage.rawValue)
                .treeSway()
                .frame(width: 112, height: 132)
                .background(tree.background, in: RoundedRectangle(cornerRadius: 22))

            VStack(alignment: .leading, spacing: 8) {
                Text(tree.title)
                    .font(.sprout(24, .bold))
                    .foregroundStyle(tree.tint)

                Text(growth.stage.name)
                    .font(.sprout(13, .heavy))
                    .foregroundStyle(tree.tint)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(tree.background, in: Capsule())

                Text(tree.blurb)
                    .font(.sprout(14, .semibold))
                    .foregroundStyle(Color.sproutMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.sproutCard, in: RoundedRectangle(cornerRadius: 24))
    }

    // MARK: - Growth progress

    private func progressCard(_ growth: TreeGrowth) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("This week’s growth")
                    .font(.sprout(18, .heavy))
                    .foregroundStyle(Color.sproutInk)
                Spacer()
                Text("\(growth.points) / \(growth.target)")
                    .font(.sprout(14, .heavy))
                    .foregroundStyle(tree.tint)
            }

            GrowthBar(progress: growth.progress, tint: tree.tint, height: 9)

            Group {
                if let left = growth.pointsToNextStage, let next = growth.stage.next {
                    Text("\(left) more points to become a \(next.name).")
                } else {
                    Text("Fully grown! It stays in bloom until the week ends, and it’s been added to your total trees.")
                }
            }
            .font(.sprout(13, .semibold))
            .foregroundStyle(Color.sproutMuted)

            CollapsibleSection("How growth works") {
                Text("Learn (+\(GrowthLogic.guidePoints)), do a challenge (+\(GrowthLogic.challengePoints)) or reflect (+\(GrowthLogic.reflectionPoints)). This week a tree needs \(growth.target) points to bloom. Once it blooms it stays full and adds 1 to your total trees. Every week trees start fresh, and the target goes up by \(GrowthLogic.weeklyIncrease) (up to \(GrowthLogic.maxTarget)), so it gets a little harder as you grow.")
                    .font(.sprout(13, .semibold))
                    .foregroundStyle(Color.sproutMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(16)
        .background(Color.sproutCard, in: RoundedRectangle(cornerRadius: 24))
    }

    // MARK: - Things to learn

    private var learnSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Things to learn")
                .font(.sprout(19, .heavy))
                .foregroundStyle(Color.sproutInk)
            GuideCarousel(topics: LearnContent.topics(for: tree))
                .padding(.horizontal, -16)
        }
    }

    // MARK: - Challenges

    private var challengesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Practise")
                .font(.sprout(19, .heavy))
                .foregroundStyle(Color.sproutInk)
            ForEach(appState.challenges(for: tree)) { challenge in
                Button {
                    openChallenge = challenge
                } label: {
                    ChallengeRow(challenge: challenge, isDone: appState.isDoneToday(challenge))
                }
                .buttonStyle(.plain)
            }
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        TreeDetailView(treeIndex: 1)
    }
    .environment(AppState(preview: true))
}
