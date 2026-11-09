
import SwiftUI

struct CreateChallengeView: View {

    @Environment(\.dismiss) private var dismiss

    @State private var challengeName = ""
    @State private var selectedCategory = "Physical"
    @State private var duration = 10
    @State private var showSuccess = false

    private let categories = [
        "Physical",
        "Mental",
        "Social"
    ]

    private let durations = [5, 10, 15, 20, 30, 45, 60]

    private let forestGreen = Color(
        red: 88/255,
        green: 123/255,
        blue: 61/255
    )

    private let warmCream = Color(
        red: 247/255,
        green: 243/255,
        blue: 233/255
    )

    private let sageMist = Color(
        red: 220/255,
        green: 233/255,
        blue: 197/255
    )

    private var categoryIcon: String {
        switch selectedCategory {
        case "Physical": return "figure.walk"
        case "Mental": return "brain.head.profile"
        default: return "person.2.fill"
        }
    }

    var body: some View {

        ZStack {

            warmCream.ignoresSafeArea()

            ScrollView {

                VStack(alignment: .leading, spacing: 25) {

                    // Header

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

                        Text("CREATE CHALLENGE")
                            .font(.system(size: 12, weight: .bold))
                            .tracking(1.5)
                            .foregroundStyle(forestGreen)

                        Spacer()

                        Color.clear
                            .frame(width: 42, height: 42)
                    }

                    // Title

                    VStack(alignment: .leading, spacing: 8) {

                        Text("Grow your own way 🌱")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundStyle(forestGreen)

                        Text("Create a small challenge that feels right for you.")
                            .font(.system(size: 15))
                            .foregroundStyle(.secondary)
                    }

                    // Challenge name

                    VStack(alignment: .leading, spacing: 12) {

                        Text("Challenge name")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(forestGreen)

                        TextField(
                            "e.g. Take a mindful walk",
                            text: $challengeName
                        )
                        .padding(16)
                        .background(.white)
                        .clipShape(
                            RoundedRectangle(cornerRadius: 16)
                        )
                    }

                    // Category

                    VStack(alignment: .leading, spacing: 12) {

                        Text("Wellbeing category")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(forestGreen)

                        HStack(spacing: 10) {

                            ForEach(categories, id: \.self) { category in

                                Button {

                                    selectedCategory = category

                                } label: {

                                    VStack(spacing: 10) {

                                        Image(systemName: icon(for: category))
                                            .font(.system(size: 24))

                                        Text(category)
                                            .font(.system(
                                                size: 13,
                                                weight: .semibold
                                            ))
                                    }
                                    .foregroundStyle(forestGreen)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 20)
                                    .background(
                                        selectedCategory == category
                                        ? sageMist
                                        : .white
                                    )
                                    .clipShape(
                                        RoundedRectangle(cornerRadius: 18)
                                    )
                                    .overlay {

                                        RoundedRectangle(cornerRadius: 18)
                                            .stroke(
                                                selectedCategory == category
                                                ? forestGreen
                                                : .clear,
                                                lineWidth: 2
                                            )
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    // Duration

                    VStack(alignment: .leading, spacing: 12) {

                        Text("Duration")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(forestGreen)

                        HStack {

                            Image(systemName: "clock")
                                .foregroundStyle(forestGreen)

                            Text("\(duration) minutes")
                                .font(.system(size: 16))
                                .foregroundStyle(forestGreen)

                            Spacer()

                            Picker("Duration", selection: $duration) {

                                ForEach(durations, id: \.self) { minute in

                                    Text("\(minute) min")
                                        .tag(minute)
                                }
                            }
                            .tint(forestGreen)
                        }
                        .padding(16)
                        .background(.white)
                        .clipShape(
                            RoundedRectangle(cornerRadius: 16)
                        )
                    }

                    // Reward

                    HStack(spacing: 14) {

                        Image(systemName: "leaf.fill")
                            .font(.system(size: 26))
                            .foregroundStyle(forestGreen)

                        VStack(alignment: .leading, spacing: 4) {

                            Text("+10 Growth Points")
                                .font(.system(
                                    size: 17,
                                    weight: .bold
                                ))
                                .foregroundStyle(forestGreen)

                            Text("A little progress for your garden")
                                .font(.system(size: 13))
                                .foregroundStyle(.secondary)
                        }

                        Spacer()
                    }
                    .padding(20)
                    .background(sageMist)
                    .clipShape(
                        RoundedRectangle(cornerRadius: 20)
                    )

                    // Create button

                    Button {

                        showSuccess = true

                    } label: {

                        Text("Create Challenge")
                            .font(.system(
                                size: 16,
                                weight: .semibold
                            ))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 17)
                            .background(
                                challengeName.trimmingCharacters(
                                    in: .whitespacesAndNewlines
                                ).isEmpty
                                ? forestGreen.opacity(0.4)
                                : forestGreen
                            )
                            .clipShape(Capsule())
                    }
                    .disabled(
                        challengeName.trimmingCharacters(
                            in: .whitespacesAndNewlines
                        ).isEmpty
                    )
                    .padding(.top, 10)
                }
                .padding(22)
            }
        }
        .alert("Challenge Created! 🌱", isPresented: $showSuccess) {

            Button("Done") {
                dismiss()
            }

        } message: {

            Text("Your new challenge is ready to grow with you.")
        }
    }

    private func icon(for category: String) -> String {

        switch category {

        case "Physical":
            return "figure.walk"

        case "Mental":
            return "brain.head.profile"

        case "Social":
            return "person.2.fill"

        default:
            return "leaf.fill"
        }
    }
}

#Preview {
    CreateChallengeView()
}

