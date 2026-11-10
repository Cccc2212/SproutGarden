import SwiftUI

/// A swipeable row of learning cards. Tap a card to open the full topic.
/// Usage: GuideCarousel(topics: LearnContent.topics(for: .mental))
struct GuideCarousel: View {
    @Environment(AppState.self) private var appState
    var topics: [LearnTopic]
    var inset: CGFloat = 16

    @State private var openTopic: LearnTopic?

    /// New topics first; ones already learned this week move to the end, greyed out.
    private var orderedTopics: [LearnTopic] {
        let new = topics.filter { !appState.hasLearnedThisWeek($0) }
        let learned = topics.filter { appState.hasLearnedThisWeek($0) }
        return new + learned
    }

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(alignment: .top, spacing: 12) {
                ForEach(orderedTopics) { topic in
                    let learned = appState.hasLearnedThisWeek(topic)
                    Button {
                        openTopic = topic
                    } label: {
                        GuideCard(topic: topic, learned: learned)
                            .saturation(learned ? 0 : 1)
                            .opacity(learned ? 0.55 : 1)
                    }
                    .buttonStyle(.plain)
                }
            }
            .scrollTargetLayout()
            .padding(.horizontal, inset)
        }
        .scrollTargetBehavior(.viewAligned)
        .sheet(item: $openTopic) { topic in
            LearnTopicView(topic: topic)
                .environment(appState)
        }
    }
}

/// One card in the carousel.
struct GuideCard: View {
    var topic: LearnTopic
    var learned: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: topic.tree.symbol)
                    .font(.system(size: 12, weight: .bold))
                Text(topic.tree.name.uppercased())
                    .font(.sprout(11, .heavy))
                    .tracking(0.6)
            }
            .foregroundStyle(topic.tree.tint)

            Text(topic.title)
                .font(.sprout(17, .heavy))
                .foregroundStyle(Color.sproutInk)
                .multilineTextAlignment(.leading)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)

            Text(topic.summary)
                .font(.sprout(13, .semibold))
                .foregroundStyle(Color.sproutMuted)
                .multilineTextAlignment(.leading)
                .lineLimit(3)

            Spacer(minLength: 0)

            HStack {
                if learned {
                    Label("Learned this week", systemImage: "checkmark.circle.fill")
                        .foregroundStyle(Color.sproutGreen)
                } else {
                    Text("\(topic.minutes) min read · +\(GrowthLogic.guidePoints)")
                        .foregroundStyle(topic.tree.tint)
                }
                Spacer()
                Image(systemName: "arrow.up.right")
                    .foregroundStyle(topic.tree.tint)
            }
            .font(.sprout(12, .heavy))
        }
        .padding(14)
        .frame(width: 240, height: 190, alignment: .topLeading)
        .background(topic.tree.cardColor, in: RoundedRectangle(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(topic.tree.tint.opacity(0.25), lineWidth: 1))
    }
}

/// The full topic, opened from a card.
struct LearnTopicView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppState.self) private var appState
    var topic: LearnTopic

    @State private var earned: Int?
    @State private var learning = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(spacing: 12) {
                        TreeView(kind: topic.tree, stage: 2, width: 56)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(topic.tree.title.uppercased())
                                .font(.sprout(11, .heavy))
                                .tracking(0.6)
                                .foregroundStyle(topic.tree.tint)
                            Text("\(topic.minutes) min read")
                                .font(.sprout(12, .bold))
                                .foregroundStyle(Color.sproutMuted)
                        }
                    }

                    Text(topic.title)
                        .font(.sprout(28, .bold))
                        .foregroundStyle(Color.sproutGreenDark)

                    Text(topic.summary)
                        .font(.sprout(17, .semibold))
                        .foregroundStyle(Color.sproutInk)

                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(Array(topic.details.enumerated()), id: \.offset) { _, paragraph in
                            Text(paragraph)
                                .font(.sprout(15))
                                .foregroundStyle(Color.sproutInk)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("TRY THIS")
                            .font(.sprout(11, .heavy))
                            .tracking(0.8)
                            .foregroundStyle(topic.tree.tint)
                        Text(topic.tryThis)
                            .font(.sprout(15, .bold))
                            .foregroundStyle(Color.sproutInk)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(topic.tree.background, in: RoundedRectangle(cornerRadius: 18))

                    if appState.hasLearnedThisWeek(topic) {
                        Label(
                            earned.map { "Learned. +\($0) points for your \(topic.tree.name.lowercased()) tree" }
                                ?? "You’ve learned this one this week",
                            systemImage: "checkmark.circle.fill"
                        )
                        .font(.sprout(15, .heavy))
                        .foregroundStyle(Color.sproutGreen)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                    } else if learning {
                        HStack(spacing: 10) {
                            ProgressView()
                            Text("Growing your tree…")
                                .font(.sprout(16, .heavy))
                                .foregroundStyle(Color.sproutGreenDark)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                    } else {
                        PillButton(title: "I’ve learned this (+\(GrowthLogic.guidePoints))", fullWidth: true) {
                            learning = true
                            Task {
                                try? await Task.sleep(for: .seconds(0.8))
                                withAnimation {
                                    earned = appState.markLearned(topic)
                                    learning = false
                                }
                            }
                        }
                    }

                }
                .padding(20)
            }
            .background(Color.sproutCream)
            .sensoryFeedback(.success, trigger: earned) { _, new in new != nil }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(Color.sproutGreenDark)
                }
            }
        }
    }
}

#Preview {
    GuideCarousel(topics: LearnContent.topics)
        .environment(AppState(preview: true))
}
