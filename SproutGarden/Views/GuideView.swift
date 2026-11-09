
import SwiftUI

// MARK: - Wellbeing Guide Model

private struct SproutGuide: Identifiable {

    let id: Int
    let title: String
    let subtitle: String
    let icon: String
    let category: String

    let introduction: String
    let learningPoints: [String]
    let challengeTitle: String
    let challengeDescription: String
}

// MARK: - Guide View

struct GuideView: View {

    @Environment(\.dismiss) private var dismiss

    @State private var selectedGuide: SproutGuide?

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

    // MARK: - Learning Content

    private let guides: [SproutGuide] = [

        SproutGuide(
            id: 0,
            title: "Physical Wellbeing",
            subtitle: "Care for your body",
            icon: "figure.walk",
            category: "Physical",

            introduction:
                "Physical wellbeing is about taking care of your body through movement, rest, and everyday healthy habits.",

            learningPoints: [
                "Small movements throughout the day can help you feel more energised.",
                "Taking regular breaks gives your body time to rest and recover.",
                "Simple habits, like drinking water and stretching, can support your daily wellbeing."
            ],

            challengeTitle: "Take a 10-minute walk",

            challengeDescription:
                "Step away from your desk and enjoy a gentle walk at your own pace."
        ),

        SproutGuide(
            id: 1,
            title: "Mental Wellbeing",
            subtitle: "Make space for your mind",
            icon: "heart.fill",
            category: "Mental",

            introduction:
                "Mental wellbeing involves recognising your emotions, managing everyday stress, and giving yourself space to recharge.",

            learningPoints: [
                "Checking in with your feelings can help you notice emotional patterns.",
                "Short breathing breaks can create a moment of calm during a busy day.",
                "Reflecting on positive experiences can help you appreciate small moments."
            ],

            challengeTitle: "3-minute breathing reset",

            challengeDescription:
                "Find a comfortable spot and focus on slow, gentle breathing for three minutes."
        ),

        SproutGuide(
            id: 2,
            title: "Social Wellbeing",
            subtitle: "Grow meaningful connections",
            icon: "bubble.left.and.bubble.right.fill",
            category: "Social",

            introduction:
                "Social wellbeing is about feeling connected, supported, and included in the relationships around you.",

            learningPoints: [
                "Small conversations can help maintain meaningful relationships.",
                "Listening and showing interest can make others feel valued.",
                "Reaching out to someone is a simple way to strengthen social connections."
            ],

            challengeTitle: "Check in with a friend",

            challengeDescription:
                "Send a thoughtful message to someone and ask how their day has been."
        )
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

                        Text("SPROUT GUIDE")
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

                    VStack(alignment: .leading, spacing: 10) {

                        Text("Learn & Grow 🌱")
                            .font(.system(
                                size: 30,
                                weight: .bold
                            ))
                            .foregroundStyle(forestGreen)

                        Text(
                            "Discover small ways to nurture your wellbeing, one step at a time."
                        )
                        .font(.system(size: 14))
                        .foregroundStyle(.gray)
                    }

                    // MARK: - Learning Journey

                    VStack(alignment: .leading, spacing: 12) {

                        Text("Your growth journey")
                            .font(.system(
                                size: 17,
                                weight: .bold
                            ))
                            .foregroundStyle(forestGreen)

                        HStack(spacing: 8) {

                            journeyStep("Learn", icon: "book.fill")

                            Image(systemName: "arrow.right")
                                .font(.system(size: 11))
                                .foregroundStyle(.gray)

                            journeyStep("Practise", icon: "figure.walk")

                            Image(systemName: "arrow.right")
                                .font(.system(size: 11))
                                .foregroundStyle(.gray)

                            journeyStep("Reflect", icon: "heart.text.square")

                            Image(systemName: "arrow.right")
                                .font(.system(size: 11))
                                .foregroundStyle(.gray)

                            journeyStep("Grow", icon: "leaf.fill")
                        }
                    }
                    .padding(16)
                    .background(Color.white)
                    .clipShape(
                        RoundedRectangle(cornerRadius: 20)
                    )

                    // MARK: - Guide Categories

                    VStack(alignment: .leading, spacing: 14) {

                        Text("Explore wellbeing")
                            .font(.system(
                                size: 21,
                                weight: .bold
                            ))
                            .foregroundStyle(forestGreen)

                        Text(
                            "Choose an area you'd like to learn more about."
                        )
                        .font(.system(size: 13))
                        .foregroundStyle(.gray)

                        ForEach(guides) { guide in

                            Button {

                                selectedGuide = guide

                            } label: {

                                guideCard(guide)
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    // MARK: - Encouragement

                    VStack(spacing: 10) {

                        Image(systemName: "leaf.fill")
                            .font(.system(size: 25))
                            .foregroundStyle(forestGreen)

                        Text("Growth starts with curiosity.")
                            .font(.system(
                                size: 16,
                                weight: .semibold
                            ))
                            .foregroundStyle(forestGreen)

                        Text(
                            "You don't need to change everything at once. Every small step matters."
                        )
                        .font(.system(size: 13))
                        .foregroundStyle(.gray)
                        .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(20)
                    .background(sageMist)
                    .clipShape(
                        RoundedRectangle(cornerRadius: 20)
                    )

                    Spacer(minLength: 20)
                }
                .padding(18)
            }
        }

        // MARK: - Open Selected Guide

        .sheet(item: $selectedGuide) { guide in

            SproutGuideDetailView(
                guide: guide
            )
        }
    }

    // MARK: - Journey Step

    private func journeyStep(
        _ title: String,
        icon: String
    ) -> some View {

        VStack(spacing: 7) {

            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundStyle(forestGreen)

            Text(title)
                .font(.system(
                    size: 10,
                    weight: .semibold
                ))
                .foregroundStyle(forestGreen)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Guide Card

    private func guideCard(
        _ guide: SproutGuide
    ) -> some View {

        HStack(spacing: 16) {

            Image(systemName: guide.icon)
                .font(.system(size: 28))
                .foregroundStyle(categoryColor(guide.category))
                .frame(width: 62, height: 62)
                .background(Color.white.opacity(0.7))
                .clipShape(
                    RoundedRectangle(cornerRadius: 18)
                )

            VStack(alignment: .leading, spacing: 7) {

                Text(guide.title)
                    .font(.system(
                        size: 17,
                        weight: .bold
                    ))
                    .foregroundStyle(forestGreen)

                Text(guide.subtitle)
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)

                Text("Tap to learn more")
                    .font(.system(
                        size: 11,
                        weight: .medium
                    ))
                    .foregroundStyle(categoryColor(guide.category))
            }

            Spacer(minLength: 0)

            Image(systemName: "chevron.right")
                .font(.system(size: 13))
                .foregroundStyle(forestGreen)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(categoryBackground(guide.category))
        .clipShape(
            RoundedRectangle(cornerRadius: 20)
        )
    }

    // MARK: - Category Colours

    private func categoryColor(
        _ category: String
    ) -> Color {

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

    private func categoryBackground(
        _ category: String
    ) -> Color {

        switch category {

        case "Physical":
            return sageMist

        case "Mental":
            return softPink

        default:
            return skyBlue
        }
    }
}

// MARK: - Guide Detail View

private struct SproutGuideDetailView: View {

    @Environment(\.dismiss) private var dismiss

    let guide: SproutGuide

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

    var body: some View {

        NavigationStack {

            ZStack {

                warmCream.ignoresSafeArea()

                ScrollView {

                    VStack(alignment: .leading, spacing: 22) {

                        // MARK: - Category Header

                        VStack(alignment: .leading, spacing: 12) {

                            Image(systemName: guide.icon)
                                .font(.system(size: 35))
                                .foregroundStyle(forestGreen)
                                .frame(width: 75, height: 75)
                                .background(sageMist)
                                .clipShape(
                                    RoundedRectangle(cornerRadius: 22)
                                )

                            Text(guide.title)
                                .font(.system(
                                    size: 27,
                                    weight: .bold
                                ))
                                .foregroundStyle(forestGreen)

                            Text(guide.subtitle)
                                .font(.system(size: 14))
                                .foregroundStyle(.gray)
                        }

                        // MARK: - Introduction

                        VStack(alignment: .leading, spacing: 12) {

                            Text("Let's learn")
                                .font(.system(
                                    size: 19,
                                    weight: .bold
                                ))
                                .foregroundStyle(forestGreen)

                            Text(guide.introduction)
                                .font(.system(size: 15))
                                .foregroundStyle(.primary)
                                .fixedSize(
                                    horizontal: false,
                                    vertical: true
                                )
                        }
                        .padding(18)
                        .frame(
                            maxWidth: .infinity,
                            alignment: .leading
                        )
                        .background(Color.white)
                        .clipShape(
                            RoundedRectangle(cornerRadius: 20)
                        )

                        // MARK: - Learning Points

                        VStack(alignment: .leading, spacing: 16) {

                            Text("Things to remember")
                                .font(.system(
                                    size: 19,
                                    weight: .bold
                                ))
                                .foregroundStyle(forestGreen)

                            ForEach(
                                Array(guide.learningPoints.enumerated()),
                                id: \.offset
                            ) { index, point in

                                HStack(
                                    alignment: .top,
                                    spacing: 12
                                ) {

                                    Image(systemName: "leaf.fill")
                                        .font(.system(size: 13))
                                        .foregroundStyle(forestGreen)
                                        .padding(.top, 3)

                                    Text(point)
                                        .font(.system(size: 14))
                                        .foregroundStyle(.primary)
                                        .fixedSize(
                                            horizontal: false,
                                            vertical: true
                                        )

                                    Spacer(minLength: 0)
                                }
                            }
                        }
                        .padding(18)
                        .frame(
                            maxWidth: .infinity,
                            alignment: .leading
                        )
                        .background(Color.white)
                        .clipShape(
                            RoundedRectangle(cornerRadius: 20)
                        )

                        // MARK: - Suggested Challenge

                        VStack(alignment: .leading, spacing: 14) {

                            Text("Put it into practice 🌱")
                                .font(.system(
                                    size: 19,
                                    weight: .bold
                                ))
                                .foregroundStyle(forestGreen)

                            Text(guide.challengeTitle)
                                .font(.system(
                                    size: 16,
                                    weight: .semibold
                                ))
                                .foregroundStyle(forestGreen)

                            Text(guide.challengeDescription)
                                .font(.system(size: 14))
                                .foregroundStyle(.secondary)

                            Button {

                                dismiss()

                            } label: {

                                Text("Got it!")
                                    .font(.system(
                                        size: 15,
                                        weight: .semibold
                                    ))
                                    .foregroundStyle(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .background(forestGreen)
                                    .clipShape(Capsule())
                            }
                        }
                        .padding(18)
                        .background(sageMist)
                        .clipShape(
                            RoundedRectangle(cornerRadius: 20)
                        )

                        Spacer(minLength: 20)
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Wellbeing Guide")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {

                ToolbarItem(placement: .topBarTrailing) {

                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Preview

#Preview {
    GuideView()
}

