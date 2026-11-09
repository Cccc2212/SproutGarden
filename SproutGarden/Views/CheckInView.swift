
import SwiftUI

// MARK: - Daily Check-in

struct CheckInView: View {

    @Environment(\.dismiss) private var dismiss

    @State private var selectedMood: String? = nil
    @State private var selectedFactors: Set<String> = []
    @State private var showResponse = false

    // MARK: - Colours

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

    // MARK: - Mood Options

    private let moods: [(name: String, emoji: String)] = [
        ("Happy", "😊"),
        ("Calm", "😌"),
        ("Okay", "🙂"),
        ("Stressed", "😣"),
        ("Tired", "😴"),
        ("Down", "😔")
    ]

    // MARK: - Factors

    private let factors = [
        "Study",
        "Deadlines",
        "Work shifts",
        "Sleep",
        "Friends",
        "Health",
        "Money",
        "Something else"
    ]

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    // MARK: - Main View

    var body: some View {

        ZStack {

            warmCream.ignoresSafeArea()

            ScrollView {

                VStack(alignment: .leading, spacing: 24) {

                    // MARK: - Header

                    HStack {

                        Button {
                            dismiss()
                        } label: {

                            Image(systemName: "chevron.left")
                                .font(.system(
                                    size: 18,
                                    weight: .semibold
                                ))
                                .foregroundStyle(forestGreen)
                                .frame(width: 42, height: 42)
                                .background(Color.white)
                                .clipShape(Circle())
                        }

                        Spacer()

                        Text("DAILY CHECK-IN")
                            .font(.system(
                                size: 11,
                                weight: .bold
                            ))
                            .tracking(1.5)
                            .foregroundStyle(forestGreen)

                        Spacer()

                        Color.clear
                            .frame(width: 42, height: 42)
                    }

                    // MARK: - Introduction

                    VStack(alignment: .leading, spacing: 8) {

                        Text("How are you feeling?")
                            .font(.system(
                                size: 28,
                                weight: .bold
                            ))
                            .foregroundStyle(forestGreen)

                        Text(
                            "Take a little moment to check in with yourself."
                        )
                        .font(.system(size: 14))
                        .foregroundStyle(.gray)
                    }

                    // MARK: - Mood Selection

                    VStack(alignment: .leading, spacing: 16) {

                        Text("Choose your mood")
                            .font(.system(
                                size: 17,
                                weight: .semibold
                            ))
                            .foregroundStyle(forestGreen)

                        LazyVGrid(
                            columns: columns,
                            spacing: 12
                        ) {

                            ForEach(moods, id: \.name) { mood in

                                Button {

                                    selectedMood = mood.name

                                } label: {

                                    VStack(spacing: 10) {

                                        Text(mood.emoji)
                                            .font(.system(size: 35))

                                        Text(mood.name)
                                            .font(.system(
                                                size: 13,
                                                weight: .semibold
                                            ))
                                            .foregroundStyle(forestGreen)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 100)
                                    .background(
                                        selectedMood == mood.name
                                        ? sageMist
                                        : warmCream
                                    )
                                    .clipShape(
                                        RoundedRectangle(
                                            cornerRadius: 18
                                        )
                                    )
                                    .overlay {

                                        RoundedRectangle(
                                            cornerRadius: 18
                                        )
                                        .stroke(
                                            selectedMood == mood.name
                                            ? forestGreen
                                            : Color.clear,
                                            lineWidth: 2
                                        )
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(18)
                    .background(Color.white)
                    .clipShape(
                        RoundedRectangle(cornerRadius: 22)
                    )

                    // MARK: - Factors Selection

                    VStack(alignment: .leading, spacing: 14) {

                        Text("What's affecting you?")
                            .font(.system(
                                size: 18,
                                weight: .bold
                            ))
                            .foregroundStyle(forestGreen)

                        Text("Select all that apply.")
                            .font(.system(size: 13))
                            .foregroundStyle(.gray)

                        LazyVGrid(
                            columns: [
                                GridItem(.flexible(), spacing: 10),
                                GridItem(.flexible(), spacing: 10)
                            ],
                            spacing: 10
                        ) {

                            ForEach(factors, id: \.self) { factor in

                                Button {

                                    if selectedFactors.contains(factor) {
                                        selectedFactors.remove(factor)
                                    } else {
                                        selectedFactors.insert(factor)
                                    }

                                } label: {

                                    HStack(spacing: 8) {

                                        Image(
                                            systemName:
                                                selectedFactors.contains(factor)
                                                ? "checkmark.circle.fill"
                                                : "circle"
                                        )
                                        .font(.system(size: 16))

                                        Text(factor)
                                            .font(.system(
                                                size: 13,
                                                weight: .medium
                                            ))

                                        Spacer(minLength: 0)
                                    }
                                    .foregroundStyle(forestGreen)
                                    .padding(.horizontal, 12)
                                    .frame(height: 48)
                                    .background(
                                        selectedFactors.contains(factor)
                                        ? sageMist
                                        : warmCream
                                    )
                                    .clipShape(
                                        RoundedRectangle(
                                            cornerRadius: 14
                                        )
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(18)
                    .background(Color.white)
                    .clipShape(
                        RoundedRectangle(cornerRadius: 22)
                    )

                    // MARK: - Save Button

                    Button {

                        saveCheckIn()

                    } label: {

                        Text("Save check-in")
                            .font(.system(
                                size: 16,
                                weight: .semibold
                            ))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                selectedMood == nil
                                ? Color.gray
                                : forestGreen
                            )
                            .clipShape(Capsule())
                    }
                    .disabled(selectedMood == nil)

                    Text(
                        "Every feeling is welcome in your garden. 🌱"
                    )
                    .font(.system(size: 12))
                    .foregroundStyle(.gray)
                    .frame(maxWidth: .infinity)

                    Spacer(minLength: 20)
                }
                .padding(18)
            }
        }

        // MARK: - Show Check-in Response

        .fullScreenCover(isPresented: $showResponse) {

            CheckInResponseView(
                mood: selectedMood ?? "Okay"
            )
        }
    }

    // MARK: - Save Check-in

    private func saveCheckIn() {

        guard let selectedMood else {
            return
        }

        let checkIn: [String: Any] = [
            "mood": selectedMood,
            "factors": Array(selectedFactors).sorted(),
            "date": Date().timeIntervalSince1970
        ]

        var history = UserDefaults.standard.array(
            forKey: "sproutCheckInHistory"
        ) as? [[String: Any]] ?? []

        history.append(checkIn)

        UserDefaults.standard.set(
            history,
            forKey: "sproutCheckInHistory"
        )

        // Open the response screen after saving
        showResponse = true
    }
}

// MARK: - Preview

#Preview {
    CheckInView()
}
