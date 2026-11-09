
import SwiftUI

// MARK: - Reflection View

struct ReflectView: View {

    @State private var selectedMood: String? = nil
    @State private var reflectionNote = ""
    @State private var savedReflections: [ReflectionEntry] = []
    @State private var showSavedMessage = false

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

    private let moods: [(name: String, emoji: String)] = [
        ("Calm", "😌"),
        ("Happy", "😊"),
        ("Energised", "⚡️"),
        ("Okay", "🙂"),
        ("Tired", "😴"),
        ("Not sure", "🤔")
    ]

    private let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    var body: some View {

        ZStack {

            warmCream.ignoresSafeArea()

            ScrollView {

                VStack(alignment: .leading, spacing: 20) {

                    // MARK: - Header

                    VStack(spacing: 8) {

                        Text("Reflection")
                            .font(.system(
                                size: 30,
                                weight: .bold
                            ))
                            .foregroundStyle(forestGreen)

                        Text("Every feeling is part of your growth.")
                            .font(.system(size: 14))
                            .foregroundStyle(.gray)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 16)

                    // MARK: - Daily Reflection

                    VStack(alignment: .leading, spacing: 16) {

                        Text("DAILY REFLECTION")
                            .font(.system(
                                size: 11,
                                weight: .bold
                            ))
                            .tracking(1.5)
                            .foregroundStyle(forestGreen)

                        Text("How are you feeling today?")
                            .font(.system(
                                size: 21,
                                weight: .bold
                            ))
                            .foregroundStyle(forestGreen)

                        Text(
                            "Take a moment to check in with yourself."
                        )
                        .font(.system(size: 13))
                        .foregroundStyle(.gray)

                        // MARK: - Mood Grid

                        LazyVGrid(
                            columns: columns,
                            spacing: 12
                        ) {

                            ForEach(moods, id: \.name) { mood in

                                Button {

                                    selectedMood = mood.name

                                } label: {

                                    VStack(spacing: 8) {

                                        Text(mood.emoji)
                                            .font(.system(size: 30))

                                        Text(mood.name)
                                            .font(.system(
                                                size: 12,
                                                weight: .medium
                                            ))
                                            .foregroundStyle(forestGreen)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 90)
                                    .background(
                                        selectedMood == mood.name
                                        ? Color(
                                            red: 230.0 / 255,
                                            green: 240.0 / 255,
                                            blue: 220.0 / 255
                                        )
                                        : warmCream
                                    )
                                    .clipShape(
                                        RoundedRectangle(
                                            cornerRadius: 16
                                        )
                                    )
                                    .overlay(
                                        RoundedRectangle(
                                            cornerRadius: 16
                                        )
                                        .stroke(
                                            selectedMood == mood.name
                                            ? forestGreen
                                            : Color.clear,
                                            lineWidth: 2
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

                    // MARK: - Reflection Note

                    VStack(alignment: .leading, spacing: 12) {

                        Text("What made you feel this way?")
                            .font(.system(
                                size: 18,
                                weight: .bold
                            ))
                            .foregroundStyle(forestGreen)

                        Text(
                            "Write down anything on your mind."
                        )
                        .font(.system(size: 13))
                        .foregroundStyle(.gray)

                        TextEditor(text: $reflectionNote)
                            .frame(height: 120)
                            .scrollContentBackground(.hidden)
                            .padding(10)
                            .background(warmCream)
                            .clipShape(
                                RoundedRectangle(cornerRadius: 16)
                            )

                        Button {

                            saveReflection()

                        } label: {

                            Text("Save Reflection")
                                .font(.system(
                                    size: 15,
                                    weight: .semibold
                                ))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .foregroundStyle(Color.white)
                                .background(
                                    selectedMood == nil
                                    ? Color.gray
                                    : forestGreen
                                )
                                .clipShape(Capsule())
                        }
                        .disabled(selectedMood == nil)
                    }
                    .padding(18)
                    .background(Color.white)
                    .clipShape(
                        RoundedRectangle(cornerRadius: 22)
                    )

                    // MARK: - Weekly Mood Review

                    VStack(alignment: .leading, spacing: 16) {

                        Text("Your weekly mood")
                            .font(.system(
                                size: 19,
                                weight: .bold
                            ))
                            .foregroundStyle(forestGreen)

                        Text(
                            "A little look at how you've been feeling."
                        )
                        .font(.system(size: 13))
                        .foregroundStyle(.gray)

                        HStack(spacing: 8) {

                            ForEach(0..<7, id: \.self) { index in

                                VStack(spacing: 8) {

                                    Text(
                                        ["M", "T", "W", "T", "F", "S", "S"][index]
                                    )
                                    .font(.system(
                                        size: 11,
                                        weight: .semibold
                                    ))
                                    .foregroundStyle(.gray)

                                    Text(
                                        weeklyEmoji(for: index)
                                    )
                                    .font(.system(size: 22))
                                    .frame(
                                        maxWidth: .infinity
                                    )
                                    .frame(height: 42)
                                    .background(warmCream)
                                    .clipShape(Circle())
                                }
                            }
                        }

                        Text(
                            "Every day is different, and that's okay."
                        )
                        .font(.system(size: 12))
                        .foregroundStyle(forestGreen)
                    }
                    .padding(18)
                    .background(Color.white)
                    .clipShape(
                        RoundedRectangle(cornerRadius: 22)
                    )

                    // MARK: - Recent Reflections

                    if !savedReflections.isEmpty {

                        VStack(alignment: .leading, spacing: 12) {

                            Text("Recent reflections")
                                .font(.system(
                                    size: 19,
                                    weight: .bold
                                ))
                                .foregroundStyle(forestGreen)

                            ForEach(savedReflections.reversed()) { entry in

                                HStack(alignment: .top, spacing: 12) {

                                    Text(
                                        emojiForMood(entry.mood)
                                    )
                                    .font(.system(size: 28))

                                    VStack(
                                        alignment: .leading,
                                        spacing: 5
                                    ) {

                                        Text(entry.mood)
                                            .font(.system(
                                                size: 14,
                                                weight: .semibold
                                            ))
                                            .foregroundStyle(forestGreen)

                                        Text(
                                            entry.note.isEmpty
                                            ? "No note added"
                                            : entry.note
                                        )
                                        .font(.system(size: 13))
                                        .foregroundStyle(.gray)

                                        Text(
                                            entry.date,
                                            style: .date
                                        )
                                        .font(.caption2)
                                        .foregroundStyle(.gray)
                                    }

                                    Spacer()
                                }
                                .padding(14)
                                .background(Color.white)
                                .clipShape(
                                    RoundedRectangle(
                                        cornerRadius: 16
                                    )
                                )
                            }
                        }
                    }

                    Spacer(minLength: 24)
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 20)
            }
        }
        .alert(
            "Reflection Saved!",
            isPresented: $showSavedMessage
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Your little moment has been recorded.")
        }
    }

    // MARK: - Save Reflection

    private func saveReflection() {

        guard let selectedMood else {
            return
        }

        let newEntry = ReflectionEntry(
            mood: selectedMood,
            note: reflectionNote,
            date: Date()
        )

        savedReflections.append(newEntry)

        reflectionNote = ""
        self.selectedMood = nil

        showSavedMessage = true
    }

    // MARK: - Weekly Emoji
    // Placeholder data for UI demonstration

    private func weeklyEmoji(for index: Int) -> String {

        let sampleMoods = [
            "😊", "😌", "🙂", "😴",
            "😊", "⚡️", "🌱"
        ]

        return sampleMoods[index]
    }

    // MARK: - Mood Emoji

    private func emojiForMood(_ mood: String) -> String {

        switch mood {

        case "Calm":
            return "😌"

        case "Happy":
            return "😊"

        case "Energised":
            return "⚡️"

        case "Okay":
            return "🙂"

        case "Tired":
            return "😴"

        default:
            return "🤔"
        }
    }
	var body: some View {
		ScrollView {
			VStack(alignment: .leading, spacing: 16) {
				Text("Reflection")
					.font(.largeTitle)
					.fontWeight(.bold)
				
				Text("reflect")
			}
			.padding(.horizontal, 16)
		}
	}
}

// MARK: - Reflection Entry Model
// Local UI model, separate from team's Reflection model

private struct ReflectionEntry: Identifiable {

    let id = UUID()
    let mood: String
    let note: String
    let date: Date
}

// MARK: - Preview

#Preview {
    ReflectView()
}
