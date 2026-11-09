
import SwiftUI

struct ChallengeDetailView: View {

    @Environment(\.dismiss) private var dismiss

    var challengeTitle: String = "3-minute breathing reset"
    var category: String = "Mental"
    var durationMinutes: Int = 3

    @State private var secondsRemaining = 0
    @State private var isRunning = false
    @State private var isCompleted = false
    @State private var showReflection = false

    private let forestGreen = Color(
        red: 88.0 / 255,
        green: 123.0 / 255,
        blue: 61.0 / 255
    )

    private let warmCream = Color(
        red: 247.0 / 255,
        green: 243.0 / 255,
        blue: 233.0 / 255
    )

    private let lightGreen = Color(
        red: 230.0 / 255,
        green: 240.0 / 255,
        blue: 220.0 / 255
    )

    private var totalSeconds: Int {
        max(durationMinutes, 1) * 60
    }

    private var formattedTime: String {
        String(
            format: "%02d:%02d",
            secondsRemaining / 60,
            secondsRemaining % 60
        )
    }

    private var timerProgress: Double {
        Double(totalSeconds - secondsRemaining)
        / Double(totalSeconds)
    }

    private var challengeIcon: String {
        switch challengeTitle {
        case "3-minute breathing reset":
            return "wind"
        case "Take a 10-minute walk":
            return "figure.walk"
        case "Drink a glass of water":
            return "drop.fill"
        case "Write down 3 good things":
            return "pencil.line"
        default:
            return "leaf.fill"
        }
    }

    private var learningText: String {
        switch challengeTitle {
        case "3-minute breathing reset":
            return "Slow, comfortable breathing can help you pause and feel more relaxed."
        case "Take a 10-minute walk":
            return "A short walk adds movement to your day and gives you a change of scenery."
        case "Drink a glass of water":
            return "Staying hydrated supports your body's everyday functions."
        case "Write down 3 good things":
            return "Noticing positive moments can help you reflect on experiences you appreciate."
        default:
            return "Small, manageable activities can help you practise caring for your wellbeing."
        }
    }

    private var instructions: [String] {
        switch challengeTitle {
        case "3-minute breathing reset":
            return [
                "Find a comfortable place to sit.",
                "Breathe in gently, then breathe out slowly.",
                "Continue at a comfortable pace for 3 minutes."
            ]
        case "Take a 10-minute walk":
            return [
                "Choose a safe and comfortable walking route.",
                "Walk at your own pace for 10 minutes.",
                "Notice how your body feels afterwards."
            ]
        case "Drink a glass of water":
            return [
                "Get a glass of drinking water.",
                "Drink at a comfortable pace.",
                "Take a moment to notice how you feel."
            ]
        case "Write down 3 good things":
            return [
                "Find a quiet moment and open your notes.",
                "Think of three things you appreciated today.",
                "Write them down and reflect on why they mattered."
            ]
        default:
            return [
                "Prepare what you need for this activity.",
                "Take your time and follow the activity.",
                "Notice how you feel when you finish."
            ]
        }
    }

    var body: some View {
        ZStack {
            warmCream.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {

                    header

                    if isCompleted {
                        completionContent
                    } else {
                        challengeContent
                    }
                }
                .padding(18)
            }
        }
        .navigationBarBackButtonHidden(true)
        .onAppear {
            if secondsRemaining == 0 && !isCompleted {
                secondsRemaining = totalSeconds
            }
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

                if secondsRemaining > 0 {
                    secondsRemaining -= 1
                }

                if secondsRemaining <= 0 {
                    completeChallenge()
                    break
                }
            }
        }
        .sheet(isPresented: $showReflection) {
            NavigationStack {
                ReflectionQuestionsView()
            }
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(forestGreen)
                    .frame(width: 42, height: 42)
                    .background(.white)
                    .clipShape(Circle())
            }

            Spacer()

            Text(isCompleted ? "CHALLENGE COMPLETE" : "LEARN & PRACTISE")
                .font(.system(size: 11, weight: .bold))
                .tracking(1.2)
                .foregroundStyle(forestGreen)

            Spacer()

            Color.clear.frame(width: 42, height: 42)
        }
    }

    // MARK: - Challenge Content

    private var challengeContent: some View {
        VStack(alignment: .leading, spacing: 20) {

            VStack(spacing: 10) {
                Image(systemName: challengeIcon)
                    .font(.system(size: 52))
                    .foregroundStyle(forestGreen)

                Text(challengeTitle)
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(forestGreen)
                    .multilineTextAlignment(.center)

                Text("\(category) wellbeing • \(durationMinutes) min")
                    .font(.system(size: 13))
                    .foregroundStyle(.gray)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)

            VStack(alignment: .leading, spacing: 12) {
                sectionTitle("01  LEARN")

                Text("Why it may help")
                    .font(.system(size: 19, weight: .bold))
                    .foregroundStyle(forestGreen)

                Text(learningText)
                    .font(.system(size: 14))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .cardStyle()

            VStack(alignment: .leading, spacing: 14) {
                sectionTitle("02  PRACTISE")

                Text("How to do it")
                    .font(.system(size: 19, weight: .bold))
                    .foregroundStyle(forestGreen)

                ForEach(instructions.indices, id: \.self) { index in
                    HStack(alignment: .top, spacing: 12) {
                        Text("\(index + 1)")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 27, height: 27)
                            .background(forestGreen)
                            .clipShape(Circle())

                        Text(instructions[index])
                            .font(.system(size: 14))
                            .foregroundStyle(.secondary)
                            .padding(.top, 4)

                        Spacer(minLength: 0)
                    }
                }
            }
            .cardStyle()

            timerCard
        }
    }

    // MARK: - Timer

    private var timerCard: some View {
        VStack(spacing: 18) {
            sectionTitle("YOUR LITTLE MOMENT")

            ZStack {
                Circle()
                    .stroke(
                        forestGreen.opacity(0.15),
                        lineWidth: 12
                    )

                Circle()
                    .trim(from: 0, to: timerProgress)
                    .stroke(
                        forestGreen,
                        style: StrokeStyle(
                            lineWidth: 12,
                            lineCap: .round
                        )
                    )
                    .rotationEffect(.degrees(-90))

                VStack(spacing: 6) {
                    Text(formattedTime)
                        .font(.system(
                            size: 42,
                            weight: .bold,
                            design: .rounded
                        ))
                        .monospacedDigit()
                        .foregroundStyle(forestGreen)

                    Text(
                        isRunning
                        ? "You're doing great!"
                        : "Ready when you are"
                    )
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                }
            }
            .frame(width: 190, height: 190)
            .padding(.vertical, 8)

            Button {
                isRunning.toggle()
            } label: {
                primaryButton(
                    isRunning
                    ? "Pause"
                    : secondsRemaining == totalSeconds
                    ? "Start Challenge"
                    : "Resume"
                )
            }

            HStack(spacing: 12) {
                Button {
                    resetTimer()
                } label: {
                    secondaryButton(
                        "Reset",
                        icon: "arrow.counterclockwise"
                    )
                }

                Button {
                    completeChallenge()
                } label: {
                    secondaryButton(
                        "Complete",
                        icon: "checkmark"
                    )
                }
            }

            Text("Tap Complete when you've finished the activity.")
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(lightGreen)
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }

    // MARK: - Completion

    private var completionContent: some View {
        VStack(spacing: 22) {

            Spacer(minLength: 12)

            Text("🌳")
                .font(.system(size: 76))

            Text("You did it!")
                .font(.system(size: 32, weight: .bold))
                .foregroundStyle(forestGreen)

            Text("One small step towards a healthier you.")
                .font(.system(size: 15))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            VStack(spacing: 12) {
                Text("CHALLENGE COMPLETED")
                    .font(.system(size: 11, weight: .bold))
                    .tracking(1.5)
                    .foregroundStyle(forestGreen)

                Text(challengeTitle)
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundStyle(forestGreen)
                    .multilineTextAlignment(.center)

                Divider()

                HStack {
                    Label("Points earned", systemImage: "star.fill")
                        .foregroundStyle(forestGreen)

                    Spacer()

                    Text("+20")
                        .font(.system(size: 23, weight: .bold))
                        .foregroundStyle(forestGreen)
                }

                Text("Your growth journey continues 🌱")
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
            }
            .cardStyle()

            VStack(spacing: 12) {
                Text("How did that feel?")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(forestGreen)

                Text("Take a moment to reflect, if you'd like.")
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)

                Button {
                    showReflection = true
                } label: {
                    primaryButton("Reflect Now")
                }

                Button {
                    dismiss()
                } label: {
                    Text("Back to Challenges")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(forestGreen)
                        .padding(.vertical, 12)
                }
            }

            Spacer(minLength: 12)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Reusable UI

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 11, weight: .bold))
            .tracking(1.2)
            .foregroundStyle(forestGreen)
    }

    private func primaryButton(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(forestGreen)
            .clipShape(Capsule())
    }

    private func secondaryButton(
        _ text: String,
        icon: String
    ) -> some View {
        Label(text, systemImage: icon)
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(forestGreen)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 13)
            .background(.white)
            .clipShape(Capsule())
    }

    private func resetTimer() {
        isRunning = false
        isCompleted = false
        secondsRemaining = totalSeconds
    }

    private func completeChallenge() {
        isRunning = false
        isCompleted = true
        secondsRemaining = 0
    }
}

// MARK: - Card Styling

private extension View {
    func cardStyle() -> some View {
        self
            .padding(18)
            .frame(
                maxWidth: .infinity,
                alignment: .leading
            )
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 22))
    }
}

#Preview {
    NavigationStack {
        ChallengeDetailView()
    }
}
