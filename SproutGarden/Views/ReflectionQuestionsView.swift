
import SwiftUI

// MARK: - Reflection Questions View

struct ReflectionQuestionsView: View {

    @Environment(\.dismiss) private var dismiss

    @State private var selectedMood: String?
    @State private var selectedBenefit: String?
    @State private var reflectionNote = ""
    @State private var selectedRetry: String?
    @State private var showSavedAlert = false

    // MARK: - Colour Palette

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

    private let moods: [(name: String, emoji: String)] = [
        ("Happy", "😊"),
        ("Calm", "😌"),
        ("Okay", "🙂"),
        ("Tired", "😴"),
        ("Stressed", "😣"),
        ("Energised", "✨")
    ]

    private let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    private var canSave: Bool {
        selectedMood != nil &&
        selectedBenefit != nil &&
        selectedRetry != nil
    }

    // MARK: - Main View

    var body: some View {

        ZStack {

            warmCream
                .ignoresSafeArea()

            ScrollView {

                VStack(alignment: .leading, spacing: 18) {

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

                        Text("REFLECTION")
                            .font(.system(
                                size: 11,
                                weight: .bold
                            ))
                            .tracking(1.5)
                            .foregroundStyle(forestGreen)

                        Spacer()

                        Button("Skip") {
                            dismiss()
                        }
                        .font(.system(
                            size: 13,
                            weight: .medium
                        ))
                        .foregroundStyle(.gray)
                    }

                    // MARK: - Title

                    VStack(spacing: 10) {

                        Text("🌷")
                            .font(.system(size: 52))

                        Text("A moment to reflect")
                            .font(.system(
                                size: 27,
                                weight: .bold
                            ))
                            .foregroundStyle(forestGreen)

                        Text(
                            "You did something good for yourself today. How did it feel?"
                        )
                        .font(.system(size: 14))
                        .foregroundStyle(.gray)
                        .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)

                    // MARK: - Question 1: Mood

                    VStack(alignment: .leading, spacing: 14) {

                        questionHeader(
                            number: "01",
                            title: "How do you feel now?",
                            subtitle: "Choose what feels closest to you."
                        )

                        LazyVGrid(
                            columns: columns,
                            spacing: 10
                        ) {

                            ForEach(moods, id: \.name) { mood in

                                Button {
                                    selectedMood = mood.name
                                } label: {

                                    VStack(spacing: 8) {

                                        Text(mood.emoji)
                                            .font(.system(size: 28))

                                        Text(mood.name)
                                            .font(.system(
                                                size: 11,
                                                weight: .medium
                                            ))
                                            .foregroundStyle(forestGreen)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 85)
                                    .background(
                                        selectedMood == mood.name
                                        ? lightGreen
                                        : warmCream
                                    )
                                    .clipShape(
                                        RoundedRectangle(
                                            cornerRadius: 15
                                        )
                                    )
                                    .overlay(
                                        RoundedRectangle(
                                            cornerRadius: 15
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

                    // MARK: - Question 2: Benefit

                    VStack(alignment: .leading, spacing: 14) {

                        questionHeader(
                            number: "02",
                            title: "Did this activity help you?",
                            subtitle: "There's no right or wrong answer."
                        )

                        HStack(spacing: 8) {

                            ForEach(
                                ["Yes", "A little", "Not really"],
                                id: \.self
                            ) { answer in

                                optionButton(
                                    title: answer,
                                    isSelected: selectedBenefit == answer
                                ) {
                                    selectedBenefit = answer
                                }
                            }
                        }
                    }
                    .padding(18)
                    .background(Color.white)
                    .clipShape(
                        RoundedRectangle(cornerRadius: 22)
                    )

                    // MARK: - Question 3: Reflection Note

                    VStack(alignment: .leading, spacing: 14) {

                        questionHeader(
                            number: "03",
                            title: "What did you notice?",
                            subtitle: "Share a thought or feeling. Optional."
                        )

                        ZStack(alignment: .topLeading) {

                            if reflectionNote.isEmpty {
                                Text(
                                    "I noticed that..."
                                )
                                .font(.system(size: 14))
                                .foregroundStyle(.gray)
                                .padding(.top, 18)
                                .padding(.leading, 15)
                                .allowsHitTesting(false)
                            }

                            TextEditor(text: $reflectionNote)
                                .font(.system(size: 14))
                                .frame(height: 110)
                                .scrollContentBackground(.hidden)
                                .padding(8)
                        }
                        .background(warmCream)
                        .clipShape(
                            RoundedRectangle(cornerRadius: 16)
                        )
                    }
                    .padding(18)
                    .background(Color.white)
                    .clipShape(
                        RoundedRectangle(cornerRadius: 22)
                    )

                    // MARK: - Question 4: Try Again

                    VStack(alignment: .leading, spacing: 14) {

                        questionHeader(
                            number: "04",
                            title: "Would you try this again?",
                            subtitle: "Every little step counts."
                        )

                        HStack(spacing: 10) {

                            optionButton(
                                title: "Yes, I'd love to",
                                isSelected:
                                    selectedRetry == "Yes"
                            ) {
                                selectedRetry = "Yes"
                            }

                            optionButton(
                                title: "Maybe later",
                                isSelected:
                                    selectedRetry == "Maybe"
                            ) {
                                selectedRetry = "Maybe"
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
                        showSavedAlert = true
                    } label: {

                        HStack(spacing: 8) {

                            Image(systemName: "checkmark.circle.fill")

                            Text("Save Reflection")
                        }
                        .font(.system(
                            size: 15,
                            weight: .semibold
                        ))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .foregroundStyle(Color.white)
                        .background(
                            canSave ? forestGreen : Color.gray
                        )
                        .clipShape(Capsule())
                    }
                    .disabled(!canSave)

                    Text(
                        "Your reflection is a small step towards understanding yourself."
                    )
                    .font(.system(size: 12))
                    .foregroundStyle(.gray)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)

                    Spacer(minLength: 24)
                }
                .padding(18)
            }
        }
        .navigationBarBackButtonHidden(true)

        // MARK: - Save Confirmation

        .alert(
            "Reflection Complete! 🌱",
            isPresented: $showSavedAlert
        ) {
            Button("Done") {
                dismiss()
            }
        } message: {
            Text(
                "Thank you for taking a moment to reflect."
            )
        }
    }

    // MARK: - Question Header

    private func questionHeader(
        number: String,
        title: String,
        subtitle: String
    ) -> some View {

        VStack(alignment: .leading, spacing: 6) {

            Text("QUESTION \(number)")
                .font(.system(
                    size: 10,
                    weight: .bold
                ))
                .tracking(1)
                .foregroundStyle(forestGreen)

            Text(title)
                .font(.system(
                    size: 18,
                    weight: .bold
                ))
                .foregroundStyle(forestGreen)

            Text(subtitle)
                .font(.system(size: 12))
                .foregroundStyle(.gray)
        }
    }

    // MARK: - Selectable Option

    private func optionButton(
        title: String,
        isSelected: Bool,
        action: @escaping () -> Void
    ) -> some View {

        Button(action: action) {

            Text(title)
                .font(.system(
                    size: 12,
                    weight: .semibold
                ))
                .foregroundStyle(
                    isSelected
                    ? Color.white
                    : forestGreen
                )
                .frame(maxWidth: .infinity)
                .padding(.vertical, 13)
                .background(
                    isSelected
                    ? forestGreen
                    : warmCream
                )
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        ReflectionQuestionsView()
    }
}

