
import SwiftUI

// MARK: - Done View

struct DoneView: View {

    @Environment(\.dismiss) private var dismiss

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

    private let sageMist = Color(
        red: 220.0 / 255,
        green: 233.0 / 255,
        blue: 197.0 / 255
    )

    private let leafGreen = Color(
        red: 166.0 / 255,
        green: 200.0 / 255,
        blue: 120.0 / 255
    )

    var body: some View {

        ZStack {

            warmCream.ignoresSafeArea()

            VStack(spacing: 25) {

                Spacer()

                // MARK: - Celebration Illustration

                ZStack {

                    Circle()
                        .fill(sageMist)
                        .frame(width: 210, height: 210)

                    Circle()
                        .stroke(
                            leafGreen.opacity(0.5),
                            lineWidth: 2
                        )
                        .frame(width: 230, height: 230)

                    Text("🌱")
                        .font(.system(size: 105))
                }

                // MARK: - Congratulations

                VStack(spacing: 12) {

                    Text("You did it! 🎉")
                        .font(.system(
                            size: 34,
                            weight: .bold
                        ))
                        .foregroundStyle(forestGreen)

                    Text("Another little step towards your wellbeing.")
                        .font(.system(size: 15))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }

                // MARK: - Growth Points

                VStack(spacing: 10) {

                    Image(systemName: "leaf.fill")
                        .font(.system(size: 28))
                        .foregroundStyle(forestGreen)

                    Text("+10 Growth Points")
                        .font(.system(
                            size: 21,
                            weight: .bold
                        ))
                        .foregroundStyle(forestGreen)

                    Text("Your garden is growing with you!")
                        .font(.system(size: 13))
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(24)
                .background(sageMist)
                .clipShape(
                    RoundedRectangle(cornerRadius: 22)
                )

                Spacer()

                // MARK: - Reflection Invitation

                VStack(spacing: 10) {

                    Text("Want to reflect on your experience?")
                        .font(.system(
                            size: 18,
                            weight: .semibold
                        ))
                        .foregroundStyle(forestGreen)
                        .multilineTextAlignment(.center)

                    Text("Take a moment to notice how you feel.")
                        .font(.system(size: 13))
                        .foregroundStyle(.gray)
                        .multilineTextAlignment(.center)
                }

                // MARK: - Reflect Now

                Button {

                    showReflection = true

                } label: {

                    HStack(spacing: 10) {

                        Image(systemName: "square.and.pencil")

                        Text("Reflect Now")
                    }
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

                // MARK: - Maybe Later

                Button {

                    dismiss()

                } label: {

                    Text("Maybe Later")
                        .font(.system(
                            size: 15,
                            weight: .semibold
                        ))
                        .foregroundStyle(forestGreen)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }

                Spacer()
                    .frame(height: 15)
            }
            .padding(.horizontal, 24)
        }

        // MARK: - Open Reflection

        .sheet(isPresented: $showReflection) {

            ReflectionQuestionsView()
        }
    }
}

// MARK: - Preview

#Preview {
    DoneView()
}

