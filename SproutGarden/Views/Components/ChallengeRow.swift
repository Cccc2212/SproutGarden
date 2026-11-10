import SwiftUI

/// One challenge in a list. Usage: ChallengeRow(challenge: c, isDone: appState.isDoneToday(c))
struct ChallengeRow: View {
    var challenge: Challenge
    var isDone: Bool = false

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: challenge.tree.symbol)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(challenge.tree.tint)
                .frame(width: 46, height: 46)
                .background(challenge.tree.background, in: RoundedRectangle(cornerRadius: 14))

            VStack(alignment: .leading, spacing: 3) {
                Text("\(ChallengeLogic.label(for: challenge.level).uppercased()) · \(challenge.minutes) MIN")
                    .font(.sprout(11, .heavy))
                    .tracking(0.5)
                    .foregroundStyle(Color.sproutMuted)
                Text(challenge.title)
                    .font(.sprout(15, .heavy))
                    .foregroundStyle(Color.sproutInk)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 4)

            Image(systemName: isDone ? "checkmark.circle.fill" : "chevron.right")
                .font(.system(size: isDone ? 20 : 14, weight: .bold))
                .foregroundStyle(isDone ? Color.sproutGreen : Color.sproutMuted)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.sproutCard, in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.sproutBorder, lineWidth: 1))
        .accessibilityElement(children: .combine)
        .accessibilityValue(isDone ? "Done today" : "")
    }
}
