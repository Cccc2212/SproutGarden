
import SwiftUI

// MARK: - Check-in Response View

struct CheckInResponseView: View {

    @Environment(\.dismiss) private var dismiss

    // Mood received from CheckInView
    var mood: String = "Happy"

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

    // MARK: - Mood Content

    private var moodTitle: String {

        switch mood {

        case "Happy":
            return "Sunny in your garden"

        case "Calm":
            return "Soft sunshine today"

        case "Okay":
            return "Partly cloudy today"

        case "Stressed":
            return "A rainy day in your garden"

        case "Tired":
            return "An overcast day in your garden"

        case "Down":
            return "A quiet, cloudy day"

        default:
            return "Every feeling belongs here"
        }
    }

    private var moodSubtitle: String {

        switch mood {

        case "Happy":
            return "Enjoy the good moment today."

        case "Calm":
            return "A steady day is worth noticing."

        case "Okay":
            return "Ordinary days are part of growing, too."

        case "Stressed":
            return "Difficult days are part of growing, too."

        case "Tired":
            return "Rest is part of growing, too."

        case "Down":
            return "Go gently. There's nothing you need to fix today."

        default:
            return "Take things at your own pace."
        }
    }

    private var weatherIcon: String {

        switch mood {

        case "Happy":
            return "sun.max.fill"

        case "Calm":
            return "sun.horizon.fill"

        case "Okay":
            return "cloud.sun.fill"

        case "Stressed":
            return "cloud.rain.fill"

        case "Tired":
            return "cloud.fill"

        case "Down":
            return "cloud.fog.fill"

        default:
            return "leaf.fill"
        }
    }

    private var weatherColour: Color {

        switch mood {

        case "Happy":
            return Color(
                red: 232/255,
                green: 193/255,
                blue: 141/255
            )

        case "Calm":
            return Color(
                red: 250/255,
                green: 213/255,
                blue: 145/255
            )

        case "Okay":
            return Color(
                red: 174/255,
                green: 198/255,
                blue: 214/255
            )

        case "Stressed":
            return Color(
                red: 94/255,
                green: 145/255,
                blue: 175/255
            )

        case "Tired", "Down":
            return Color(
                red: 153/255,
                green: 166/255,
                blue: 175/255
            )

        default:
            return forestGreen
        }
    }

    // MARK: - Main View

    var body: some View {

        ZStack {

            warmCream.ignoresSafeArea()

            VStack(spacing: 24) {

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

                Spacer()

                // MARK: - Weather Illustration

                ZStack {

                    Circle()
                        .fill(sageMist.opacity(0.65))
                        .frame(width: 235, height: 235)

                    Circle()
                        .stroke(
                            forestGreen.opacity(0.15),
                            lineWidth: 2
                        )
                        .frame(width: 255, height: 255)

                    Image(systemName: weatherIcon)
                        .font(.system(size: 110))
                        .foregroundStyle(weatherColour)
                        .symbolRenderingMode(.hierarchical)
                }

                // MARK: - Mood Response

                VStack(spacing: 14) {

                    Text(moodTitle)
                        .font(.system(
                            size: 29,
                            weight: .bold
                        ))
                        .foregroundStyle(forestGreen)
                        .multilineTextAlignment(.center)

                    Text(moodSubtitle)
                        .font(.system(size: 16))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .fixedSize(
                            horizontal: false,
                            vertical: true
                        )
                }

                // MARK: - Encouragement Card

                VStack(spacing: 10) {

                    Image(systemName: "leaf.fill")
                        .font(.system(size: 24))
                        .foregroundStyle(forestGreen)

                    Text("Your garden grows with you.")
                        .font(.system(
                            size: 17,
                            weight: .semibold
                        ))
                        .foregroundStyle(forestGreen)

                    Text(
                        "Every day is different, and every feeling is welcome here."
                    )
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(20)
                .background(Color.white)
                .clipShape(
                    RoundedRectangle(cornerRadius: 22)
                )

                Spacer()

                // MARK: - Continue Button

                Button {

                    dismiss()

                } label: {

                    Text("Back to Garden")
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

                Spacer()
                    .frame(height: 10)
            }
            .padding(22)
        }
    }
}

// MARK: - Preview

#Preview {
    CheckInResponseView(mood: "Happy")
}

