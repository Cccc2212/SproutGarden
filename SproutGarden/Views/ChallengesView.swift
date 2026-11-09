
import SwiftUI

// MARK: - Challenge Model

private struct SproutChallenge: Identifiable, Codable {
    var id: UUID
    var title: String
    var category: String
    var minutes: Int
    var description: String
    var steps: [String]
    var completed: Bool

    init(
        id: UUID = UUID(),
        title: String,
        category: String,
        minutes: Int,
        description: String,
        steps: [String],
        completed: Bool = false
    ) {
        self.id = id
        self.title = title
        self.category = category
        self.minutes = minutes
        self.description = description
        self.steps = steps
        self.completed = completed
    }
}

// MARK: - Main Challenges View
// Empty state, "Your challenges" list, folded "Need ideas?" and Guides

struct ChallengesView: View {

    @State private var challenges: [SproutChallenge] = []
    @State private var showCreate = false
    @State private var selectedChallenge: SproutChallenge?

    private let storageKey = "sproutChallengesV2"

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

    private let sageMist = Color(
        red: 220.0 / 255,
        green: 233.0 / 255,
        blue: 197.0 / 255
    )

    private let softPink = Color(
        red: 246.0 / 255,
        green: 220.0 / 255,
        blue: 227.0 / 255
    )

    private let skyBlue = Color(
        red: 213.0 / 255,
        green: 230.0 / 255,
        blue: 239.0 / 255
    )

    // MARK: - Four Default Challenges

    private var defaultChallenges: [SproutChallenge] {
        [
            SproutChallenge(
                id: UUID(uuidString: "11111111-1111-4111-8111-111111111111")!,
                title: "Take a 10-minute walk",
                category: "Physical",
                minutes: 10,
                description: "Refresh your body and mind with a short walk.",
                steps: [
                    "Find a comfortable place to walk.",
                    "Walk at your own pace for 10 minutes.",
                    "Notice how your body feels afterwards."
                ]
            ),

            SproutChallenge(
                id: UUID(uuidString: "22222222-2222-4222-8222-222222222222")!,
                title: "3-minute breathing reset",
                category: "Mental",
                minutes: 3,
                description: "Take a short break to relax and reconnect with yourself.",
                steps: [
                    "Sit somewhere comfortable.",
                    "Breathe in slowly and gently breathe out.",
                    "Repeat for 3 minutes."
                ]
            ),

            SproutChallenge(
                id: UUID(uuidString: "33333333-3333-4333-8333-333333333333")!,
                title: "Check in with a friend",
                category: "Social",
                minutes: 5,
                description: "Build connection through a small, thoughtful message.",
                steps: [
                    "Think of someone you haven't spoken to recently.",
                    "Send them a friendly message.",
                    "Ask how they have been feeling."
                ]
            ),

            SproutChallenge(
                id: UUID(uuidString: "44444444-4444-4444-8444-444444444444")!,
                title: "Write down 3 good things",
                category: "Mental",
                minutes: 5,
                description: "Reflect on the positive moments in your day.",
                steps: [
                    "Find a quiet moment.",
                    "Think of three good things from today.",
                    "Write them down or say them to yourself."
                ]
            )
        ]
    }

    var body: some View {

        ZStack {

            warmCream.ignoresSafeArea()

            ScrollView {

                VStack(alignment: .leading, spacing: 22) {

                    // MARK: - Header

                    VStack(alignment: .leading, spacing: 7) {

                        Text("Challenges")
                            .font(.system(
                                size: 30,
                                weight: .bold
                            ))
                            .foregroundStyle(forestGreen)

                        Text("Small steps, meaningful growth.")
                            .font(.system(size: 14))
                            .foregroundStyle(.gray)
                    }
                    .padding(.top, 20)

                    // MARK: - Progress

                    VStack(alignment: .leading, spacing: 12) {

                        HStack {

                            Text("Your Progress")
                                .font(.system(
                                    size: 17,
                                    weight: .bold
                                ))
                                .foregroundStyle(forestGreen)

                            Spacer()

                            Text("\(completedCount)/\(challenges.count)")
                                .font(.system(
                                    size: 14,
                                    weight: .semibold
                                ))
                                .foregroundStyle(forestGreen)
                        }

                        ProgressView(value: progress)
                            .tint(forestGreen)

                        Text("Every little step helps your garden grow. 🌱")
                            .font(.system(size: 12))
                            .foregroundStyle(.gray)
                    }
                    .padding(18)
                    .background(Color.white)
                    .clipShape(
                        RoundedRectangle(cornerRadius: 20)
                    )

                    // MARK: - Challenge List

                    HStack {

                        Text("Explore Challenges")
                            .font(.system(
                                size: 20,
                                weight: .bold
                            ))
                            .foregroundStyle(forestGreen)

                        Spacer()

                        Text("\(challenges.count) challenges")
                            .font(.system(size: 12))
                            .foregroundStyle(.gray)
                    }

                    ForEach(challenges) { challenge in

                        Button {

                            selectedChallenge = challenge

                        } label: {

                            challengeCard(challenge)
                        }
                        .buttonStyle(.plain)
                    }

                    // MARK: - Create Button

                    Button {
                        showCreate = true
                    } label: {

                        Label(
                            "Create a Challenge",
                            systemImage: "plus"
                        )
                        .font(.system(
                            size: 15,
                            weight: .semibold
                        ))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(forestGreen)
                        .clipShape(Capsule())
                    }

                    Text("Grow at your own pace. 🌷")
                        .font(.system(size: 12))
                        .foregroundStyle(.gray)
                        .frame(maxWidth: .infinity)

                    Spacer(minLength: 20)
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 24)
            }
        }
        .onAppear {
            loadChallenges()
        }

        // MARK: - Challenge Detail

        .sheet(item: $selectedChallenge) { challenge in

            SproutChallengeDetailSheet(
                challenge: challenge,
                onComplete: {
                    completeChallenge(challenge)
                }
            )
        }

        // MARK: - Create Challenge

        .sheet(isPresented: $showCreate) {

            SproutCreateChallengeForm { newChallenge in

                challenges.append(newChallenge)
                saveChallenges()
            }
        }
    }

    // MARK: - Challenge Card

    private func challengeCard(
        _ challenge: SproutChallenge
    ) -> some View {

        HStack(spacing: 14) {

            Image(systemName: categoryIcon(challenge.category))
                .font(.system(size: 25))
                .foregroundStyle(categoryColor(challenge.category))
                .frame(width: 55, height: 55)
                .background(Color.white.opacity(0.7))
                .clipShape(
                    RoundedRectangle(cornerRadius: 16)
                )

            VStack(alignment: .leading, spacing: 7) {

                Text(challenge.title)
                    .font(.system(
                        size: 15,
                        weight: .bold
                    ))
                    .foregroundStyle(forestGreen)
                    .multilineTextAlignment(.leading)

                Text(
                    "\(challenge.category) · \(challenge.minutes) min"
                )
                .font(.system(size: 12))
                .foregroundStyle(.secondary)

                if challenge.completed {

                    Label(
                        "Completed",
                        systemImage: "checkmark.circle.fill"
                    )
                    .font(.system(
                        size: 12,
                        weight: .semibold
                    ))
                    .foregroundStyle(forestGreen)

                } else {

                    Text("Tap to start")
                        .font(.system(
                            size: 12,
                            weight: .medium
                        ))
                        .foregroundStyle(categoryColor(challenge.category))
                }
            }

            Spacer(minLength: 0)

            Image(
                systemName: challenge.completed
                ? "checkmark.circle.fill"
                : "chevron.right"
            )
            .foregroundStyle(forestGreen)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(categoryBackground(challenge.category))
        .clipShape(
            RoundedRectangle(cornerRadius: 20)
        )
    }

    // MARK: - Category Styling

    private func categoryIcon(_ category: String) -> String {

        switch category {
        case "Physical":
            return "figure.walk"
        case "Mental":
            return "heart.fill"
        default:
            return "bubble.left.and.bubble.right.fill"
        }
    }

    private func categoryColor(_ category: String) -> Color {

        switch category {
        case "Physical":
            return forestGreen
        case "Mental":
            return Color(
                red: 182.0 / 255,
                green: 109.0 / 255,
                blue: 134.0 / 255
            )
        default:
            return Color(
                red: 94.0 / 255,
                green: 145.0 / 255,
                blue: 175.0 / 255
            )
        }
    }

    private func categoryBackground(_ category: String) -> Color {

        switch category {
        case "Physical":
            return sageMist
        case "Mental":
            return softPink
        default:
            return skyBlue
        }
    }

    // MARK: - Progress

    private var completedCount: Int {
        challenges.filter { $0.completed }.count
    }

    private var progress: Double {

        guard !challenges.isEmpty else {
            return 0
        }

        return Double(completedCount) / Double(challenges.count)
    }

    // MARK: - Complete Challenge

    private func completeChallenge(
        _ challenge: SproutChallenge
    ) {

        guard let index = challenges.firstIndex(
            where: { $0.id == challenge.id }
        ) else {
            return
        }

        challenges[index].completed = true
        saveChallenges()
    }

    // MARK: - Save

    private func saveChallenges() {

        guard let data = try? JSONEncoder().encode(challenges) else {
            return
        }

        UserDefaults.standard.set(
            data,
            forKey: storageKey
        )
    }

    // MARK: - Load

    private func loadChallenges() {

        guard let data = UserDefaults.standard.data(
            forKey: storageKey
        ),
        let saved = try? JSONDecoder().decode(
            [SproutChallenge].self,
            from: data
        ) else {

            challenges = defaultChallenges
            saveChallenges()
            return
        }

        challenges = saved
    }
}

// MARK: - Challenge Detail Sheet

private struct SproutChallengeDetailSheet: View {

    @Environment(\.dismiss) private var dismiss

    let challenge: SproutChallenge
    let onComplete: () -> Void

    @State private var showSuccess = false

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

    var body: some View {

        NavigationStack {

            ZStack {

                warmCream.ignoresSafeArea()

                ScrollView {

                    VStack(alignment: .leading, spacing: 22) {

                        Text(challenge.title)
                            .font(.system(
                                size: 27,
                                weight: .bold
                            ))
                            .foregroundStyle(forestGreen)

                        Text(
                            "\(challenge.category) · \(challenge.minutes) minutes"
                        )
                        .font(.system(size: 14))
                        .foregroundStyle(.gray)

                        Text(challenge.description)
                            .font(.system(size: 15))
                            .foregroundStyle(.secondary)

                        VStack(alignment: .leading, spacing: 16) {

                            Text("How to do it")
                                .font(.system(
                                    size: 19,
                                    weight: .bold
                                ))
                                .foregroundStyle(forestGreen)

                            ForEach(
                                Array(challenge.steps.enumerated()),
                                id: \.offset
                            ) { index, step in

                                HStack(alignment: .top, spacing: 12) {

                                    Text("\(index + 1)")
                                        .font(.system(
                                            size: 13,
                                            weight: .bold
                                        ))
                                        .foregroundStyle(.white)
                                        .frame(width: 28, height: 28)
                                        .background(forestGreen)
                                        .clipShape(Circle())

                                    Text(step)
                                        .font(.system(size: 14))
                                        .foregroundStyle(.primary)

                                    Spacer()
                                }
                            }
                        }
                        .padding(18)
                        .background(Color.white)
                        .clipShape(
                            RoundedRectangle(cornerRadius: 20)
                        )

                        if challenge.completed {

                            Label(
                                "Challenge completed!",
                                systemImage: "checkmark.circle.fill"
                            )
                            .font(.system(
                                size: 16,
                                weight: .semibold
                            ))
                            .foregroundStyle(forestGreen)
                            .frame(maxWidth: .infinity)

                        } else {

                            Button {

                                onComplete()
                                showSuccess = true

                            } label: {

                                Text("Complete Challenge")
                                    .font(.system(
                                        size: 16,
                                        weight: .semibold
                                    ))
                                    .foregroundStyle(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .background(forestGreen)
                                    .clipShape(Capsule())
                            }
                        }

                        Spacer(minLength: 20)
                    }
                    .padding(22)
                }
            }
            .navigationTitle("Challenge")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {

                ToolbarItem(placement: .topBarTrailing) {

                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .alert(
                "You did it! 🌱",
                isPresented: $showSuccess
            ) {

                Button("Back to Challenges") {
                    dismiss()
                }

            } message: {

                Text(
                    "Another small step towards your wellbeing."
                )
            }
        }
    }
}

// MARK: - Create Challenge Form

private struct SproutCreateChallengeForm: View {

    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var category = "Physical"
    @State private var minutes = 10

    let onCreate: (SproutChallenge) -> Void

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

    var body: some View {

        NavigationStack {

            ZStack {

                warmCream.ignoresSafeArea()

                ScrollView {

                    VStack(alignment: .leading, spacing: 22) {

                        Text("Create a Challenge")
                            .font(.system(
                                size: 27,
                                weight: .bold
                            ))
                            .foregroundStyle(forestGreen)

                        Text(
                            "Choose one small action for your wellbeing."
                        )
                        .font(.system(size: 14))
                        .foregroundStyle(.gray)

                        // Name

                        VStack(alignment: .leading, spacing: 10) {

                            Text("Challenge name")
                                .fontWeight(.semibold)
                                .foregroundStyle(forestGreen)

                            TextField(
                                "e.g. Drink more water",
                                text: $title
                            )
                            .padding(14)
                            .background(Color.white)
                            .clipShape(
                                RoundedRectangle(cornerRadius: 14)
                            )
                        }

                        // Category

                        VStack(alignment: .leading, spacing: 10) {

                            Text("Wellbeing category")
                                .fontWeight(.semibold)
                                .foregroundStyle(forestGreen)

                            Picker(
                                "Category",
                                selection: $category
                            ) {

                                Text("Physical").tag("Physical")
                                Text("Mental").tag("Mental")
                                Text("Social").tag("Social")
                            }
                            .pickerStyle(.segmented)
                        }

                        // Duration

                        VStack(alignment: .leading, spacing: 10) {

                            Text("Duration")
                                .fontWeight(.semibold)
                                .foregroundStyle(forestGreen)

                            Stepper(
                                "\(minutes) minutes",
                                value: $minutes,
                                in: 1...120
                            )
                            .padding(14)
                            .background(Color.white)
                            .clipShape(
                                RoundedRectangle(cornerRadius: 14)
                            )
                        }

                        // Save

                        Button {

                            let cleanedTitle = title.trimmingCharacters(
                                in: .whitespacesAndNewlines
                            )

                            guard !cleanedTitle.isEmpty else {
                                return
                            }

                            let newChallenge = SproutChallenge(
                                title: cleanedTitle,
                                category: category,
                                minutes: minutes,
                                description: "A small step towards your wellbeing.",
                                steps: [
                                    "Find a comfortable time to begin.",
                                    "Complete your chosen activity.",
                                    "Notice how you feel afterwards."
                                ]
                            )

                            onCreate(newChallenge)
                            dismiss()

                        } label: {

                            Text("Create Challenge")
                                .font(.system(
                                    size: 16,
                                    weight: .semibold
                                ))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(
                                    title.trimmingCharacters(
                                        in: .whitespacesAndNewlines
                                    ).isEmpty
                                    ? Color.gray
                                    : forestGreen
                                )
                                .clipShape(Capsule())
                        }
                        .disabled(
                            title.trimmingCharacters(
                                in: .whitespacesAndNewlines
                            ).isEmpty
                        )
                    }
                    .padding(22)
                }
            }
            .navigationTitle("New Challenge")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {

                ToolbarItem(placement: .topBarTrailing) {

                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Preview

#Preview {
    ChallengesView()
}
