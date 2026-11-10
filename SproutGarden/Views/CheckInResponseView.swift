import SwiftUI

// MARK: - Check-in Response

/// Shown straight after saving a check-in: the new sky, a gentle message and one small suggestion.
struct CheckInResponseView: View {

    @Environment(AppState.self) private var appState

    var checkIn: CheckIn
    var onDone: () -> Void = {}

    @State private var openChallenge: Challenge?

    private var weather: Weather {
        appState.moodWeatherOn ? WeatherLogic.weather(for: checkIn.mood) : .neutral
    }

    var body: some View {
        let suggestion = appState.suggestion(for: checkIn)

        ScrollView {
            VStack(spacing: 20) {

                // Sky
                ZStack {
                    Circle()
                        .fill(weather.skyColor)
                        .frame(width: 220, height: 220)
                    Circle()
                        .stroke(Color.white.opacity(0.8), lineWidth: 6)
                        .frame(width: 236, height: 236)
                    if let icon = weather.assetName {
                        Image(icon)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 130, height: 130)
                    } else {
                        MoodFace(mood: checkIn.mood, size: 120)
                    }
                }
                .bubblePopIn()
                .padding(.top, 12)
                .accessibilityHidden(true)

                VStack(spacing: 10) {
                    Text(weather == .neutral ? "Saved" : "\(weather.label) in your garden")
                        .font(.sprout(28, .bold))
                        .foregroundStyle(Color.sproutGreenDark)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)

                    Text(CheckInLogic.response(for: checkIn.mood))
                        .font(.sprout(17, .semibold))
                        .foregroundStyle(Color.sproutInk)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)

                    if !checkIn.factors.isEmpty {
                        Text("You mentioned: " + checkIn.factors.map { CheckInLogic.label(for: $0).lowercased() }.joined(separator: ", "))
                            .font(.sprout(13, .semibold))
                            .foregroundStyle(Color.sproutMuted)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.horizontal, 8)

                if let suggestion {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("SOMETHING SMALL TO TRY")
                            .font(.sprout(11, .heavy))
                            .tracking(0.8)
                            .foregroundStyle(suggestion.challenge.tree.tint)
                        Text(suggestion.reason)
                            .font(.sprout(13, .semibold))
                            .foregroundStyle(Color.sproutMuted)
                            .fixedSize(horizontal: false, vertical: true)
                        Button {
                            openChallenge = suggestion.challenge
                        } label: {
                            ChallengeRow(challenge: suggestion.challenge, isDone: appState.isDoneToday(suggestion.challenge))
                        }
                        .buttonStyle(.plain)
                        Text("Only if it feels right. Rest counts too.")
                            .font(.sprout(12, .semibold))
                            .foregroundStyle(Color.sproutMuted)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(suggestion.challenge.tree.background, in: RoundedRectangle(cornerRadius: 22))
                }

                PillButton(title: "Back to garden", fullWidth: true) {
                    onDone()
                }
                .padding(.top, 4)
            }
            .padding(20)
        }
        .background(Color.sproutCream)
        .sheet(item: $openChallenge) { challenge in
            ChallengeDetailView(challenge: challenge) {
                onDone()
            }
            .environment(appState)
        }
    }
}

#Preview {
    CheckInResponseView(
        checkIn: CheckIn(userId: UUID(), date: Date(), mood: .tired, factors: [.workShifts, .sleep])
    )
    .environment(AppState(preview: true))
}
