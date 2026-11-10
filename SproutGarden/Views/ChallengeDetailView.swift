import SwiftUI

// MARK: - Challenge Detail

struct ChallengeDetailView: View {

    @Environment(\.dismiss) private var dismiss
    @Environment(AppState.self) private var appState

    var challenge: Challenge = SeedData.challenges[0]
    /// Called when the user is finished, so screens underneath can close too.
    var onFinished: (() -> Void)? = nil

    @State private var secondsRemaining = 0
    @State private var isRunning = false
    @State private var isCompleted = false
    @State private var growing = false
    @State private var pointsEarned = 0
    @State private var showReflection = false
    @State private var habitPick: HabitPlan?

    private var tree: TreeKind { challenge.tree }

    private var totalSeconds: Int { max(challenge.minutes, 1) * 60 }

    private var formattedTime: String {
        String(format: "%02d:%02d", secondsRemaining / 60, secondsRemaining % 60)
    }

    private var timerProgress: Double {
        Double(totalSeconds - secondsRemaining) / Double(totalSeconds)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                if isCompleted {
                    completionContent
                } else {
                    challengeContent
                }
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
                    Image(systemName: "xmark")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(tree.tint)
                        .frame(width: 42, height: 42)
                        .background(Color.sproutCard, in: Circle())
                }
                .accessibilityLabel("Close")
                Spacer()
                Text(isCompleted ? "CHALLENGE COMPLETE" : "LEARN & PRACTISE")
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
        .onAppear {
            if secondsRemaining == 0 && !isCompleted {
                secondsRemaining = totalSeconds
            }
            habitPick = appState.habit(for: challenge)?.plan
        }
        .task(id: isRunning) {
            guard isRunning else { return }
            while !Task.isCancelled && isRunning {
                do {
                    try await Task.sleep(for: .seconds(1))
                } catch {
                    break
                }
                guard !Task.isCancelled else { break }
                if secondsRemaining > 0 { secondsRemaining -= 1 }
                if secondsRemaining <= 0 {
                    completeChallenge()
                    break
                }
            }
        }
        .overlay {
            if growing {
                SavingView(message: "Growing your tree…", systemImage: "leaf.fill", tint: tree.tint, backdrop: tree.background)
                    .transition(.opacity)
            }
        }
        // Haptics: light tap when the timer starts, success when it's done
        .sensoryFeedback(.impact(weight: .light), trigger: isRunning) { _, running in running }
        .sensoryFeedback(.success, trigger: isCompleted) { _, done in done }
        .sheet(isPresented: $showReflection) {
            ReflectionQuestionsView(challenge: challenge) {
                finish()
            }
            .environment(appState)
        }
    }

    // MARK: - Challenge content

    private var challengeContent: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(spacing: 8) {
                Image(systemName: challenge.symbol)
                    .font(.system(size: 34, weight: .semibold))
                    .foregroundStyle(tree.tint)
                    .frame(width: 76, height: 76)
                    .background(Color.sproutCard, in: Circle())
                Text(challenge.title)
                    .font(.sprout(26, .bold))
                    .foregroundStyle(Color.sproutInk)
                    .multilineTextAlignment(.center)
                HStack(spacing: 6) {
                    Text(tree.title)
                        .font(.sprout(13, .bold))
                        .foregroundStyle(Color.sproutMuted)
                    LevelBadge(level: challenge.level)
                    if challenge.usesTimer {
                        Text("\(challenge.minutes) min")
                            .font(.sprout(13, .bold))
                            .foregroundStyle(Color.sproutMuted)
                    }
                }
                if appState.isDoneToday(challenge) {
                    Label("Done today", systemImage: "checkmark.circle.fill")
                        .font(.sprout(13, .heavy))
                        .foregroundStyle(Color.sproutGreen)
                }
            }
            .frame(maxWidth: .infinity)

            VStack(alignment: .leading, spacing: 8) {
                sectionTitle("01  LEARN")
                Text("Why it may help")
                    .font(.sprout(18, .heavy))
                    .foregroundStyle(Color.sproutInk)
                Text(challenge.why)
                    .font(.sprout(15, .semibold))
                    .foregroundStyle(Color.sproutMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .card()

            VStack(alignment: .leading, spacing: 12) {
                sectionTitle("02  PRACTISE")
                Text("How to do it")
                    .font(.sprout(18, .heavy))
                    .foregroundStyle(Color.sproutInk)
                if challenge.steps.isEmpty {
                    Text("Take your time and do it in a way that feels right for you.")
                        .font(.sprout(15, .semibold))
                        .foregroundStyle(Color.sproutMuted)
                } else {
                    ForEach(Array(challenge.steps.enumerated()), id: \.offset) { index, step in
                        HStack(alignment: .top, spacing: 12) {
                            Text("\(index + 1)")
                                .font(.sprout(13, .heavy))
                                .foregroundStyle(.white)
                                .frame(width: 26, height: 26)
                                .background(tree.tint, in: Circle())
                            Text(step)
                                .font(.sprout(15, .semibold))
                                .foregroundStyle(Color.sproutInk)
                                .fixedSize(horizontal: false, vertical: true)
                                .padding(.top, 3)
                        }
                    }
                }
            }
            .card()

            if challenge.usesTimer {
                timerCard
            } else {
                doneCard
            }
        }
    }

    // MARK: - Timer

    private var timerCard: some View {
        VStack(spacing: 16) {
            sectionTitle("YOUR LITTLE MOMENT")

            ZStack {
                Circle()
                    .stroke(tree.tint.opacity(0.15), lineWidth: 12)
                Circle()
                    .trim(from: 0, to: timerProgress)
                    .stroke(tree.tint, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                VStack(spacing: 4) {
                    Text(formattedTime)
                        .font(.sprout(40, .bold))
                        .monospacedDigit()
                        .foregroundStyle(Color.sproutInk)
                    Text(isRunning ? "You’re doing great" : "Ready when you are")
                        .font(.sprout(12, .bold))
                        .foregroundStyle(Color.sproutMuted)
                }
            }
            .frame(width: 180, height: 180)

            PillButton(
                title: isRunning ? "Pause" : (secondsRemaining == totalSeconds ? "Start" : "Resume"),
                systemImage: isRunning ? "pause.fill" : "play.fill",
                fullWidth: true
            ) {
                isRunning.toggle()
            }

            HStack(spacing: 10) {
                PillButton(title: "Reset", systemImage: "arrow.counterclockwise", style: .secondary, fullWidth: true) {
                    isRunning = false
                    secondsRemaining = totalSeconds
                }
                PillButton(title: "I did it", systemImage: "checkmark", style: .secondary, fullWidth: true) {
                    completeChallenge()
                }
            }

            Text("Tap “I did it” whenever you’ve finished, even without the timer.")
                .font(.sprout(12, .semibold))
                .foregroundStyle(Color.sproutMuted)
                .multilineTextAlignment(.center)
        }
        .padding(18)
        .frame(maxWidth: .infinity)
        .background(Color.sproutCard, in: RoundedRectangle(cornerRadius: 24))
    }

    // MARK: - No timer needed

    private var doneCard: some View {
        VStack(spacing: 12) {
            Text("No timer needed. Do it whenever suits you today.")
                .font(.sprout(14, .semibold))
                .foregroundStyle(Color.sproutMuted)
                .multilineTextAlignment(.center)
            PillButton(title: "I did it", systemImage: "checkmark", fullWidth: true) {
                completeChallenge()
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity)
        .background(Color.sproutCard, in: RoundedRectangle(cornerRadius: 24))
    }

    // MARK: - Completion

    private var completionContent: some View {
        let growth = appState.growth(for: tree)
        return VStack(spacing: 18) {
            TreeView(kind: tree, stage: growth.stage.rawValue, width: 130)
                .growthPop(trigger: growth.stage.rawValue)

            Text("Nice, that’s done")
                .font(.sprout(30, .bold))
                .foregroundStyle(Color.sproutGreenDark)

            Text(pointsEarned > 0
                 ? "+\(pointsEarned) points for your \(tree.name.lowercased()) tree. It’s now a \(growth.stage.name)."
                 : "Already counted today. It still counts for you.")
                .font(.sprout(15, .semibold))
                .foregroundStyle(Color.sproutMuted)
                .multilineTextAlignment(.center)

            VStack(alignment: .leading, spacing: 10) {
                Text("Make it a habit?")
                    .font(.sprout(16, .heavy))
                    .foregroundStyle(Color.sproutInk)
                HStack(spacing: 8) {
                    habitChip("Tomorrow", .tomorrow)
                    habitChip("Twice a week", .twice)
                    habitChip("Not now", HabitPlan.none)
                }
                Text("Optional. Missing a day never costs you anything.")
                    .font(.sprout(12, .semibold))
                    .foregroundStyle(Color.sproutMuted)
            }
            .card()

            VStack(spacing: 10) {
                Text("How did that feel?")
                    .font(.sprout(18, .heavy))
                    .foregroundStyle(Color.sproutInk)
                Text("A quick reflection adds +\(GrowthLogic.reflectionPoints) points. Skipping is completely fine.")
                    .font(.sprout(13, .semibold))
                    .foregroundStyle(Color.sproutMuted)
                    .multilineTextAlignment(.center)
                PillButton(title: "Reflect now", fullWidth: true) {
                    showReflection = true
                }
                Button("Done") {
                    finish()
                }
                .font(.sprout(14, .heavy))
                .foregroundStyle(Color.sproutGreenDark)
                .padding(.top, 4)
            }
            .card()
        }
        .frame(maxWidth: .infinity)
    }

    private func habitChip(_ title: String, _ plan: HabitPlan) -> some View {
        ChipView(title: title, isSelected: habitPick == plan) {
            habitPick = plan
            appState.setHabit(for: challenge, plan: plan)
        }
    }

    // MARK: - Helpers

    /// Closes this screen (and any screen that opened it, if asked).
    private func finish() {
        if let onFinished {
            onFinished()
        } else {
            dismiss()
        }
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.sprout(11, .heavy))
            .tracking(1.2)
            .foregroundStyle(tree.tint)
    }

    private func completeChallenge() {
        guard !growing, !isCompleted else { return }
        isRunning = false
        secondsRemaining = 0
        withAnimation(.easeInOut(duration: 0.2)) { growing = true }
        // A short pause so the user sees their tree grow
        Task {
            try? await Task.sleep(for: .seconds(1))
            pointsEarned = appState.complete(challenge)
            withAnimation(.easeOut(duration: 0.3)) {
                growing = false
                isCompleted = true
            }
        }
    }
}

// MARK: - Card style

private extension View {
    func card() -> some View {
        self
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.sproutCard, in: RoundedRectangle(cornerRadius: 22))
    }
}

#Preview {
    ChallengeDetailView(challenge: SeedData.challenges[3])
        .environment(AppState(preview: true))
}
