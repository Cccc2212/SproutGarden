import SwiftUI

// MARK: - Challenge look and timer rules

extension Challenge {

    /// Built-in challenges that are done in a moment or at another time, so they don't need a timer.
    private static let noTimerIds: Set<UUID> = [
        UUID(uuidString: "06FD0947-FA5B-4059-B37C-AB21510447C0")!, // Drink a glass of water
        UUID(uuidString: "09FA16EE-056B-41C2-9AD1-6872A8D72CEA")!, // Phone-free wind-down
        UUID(uuidString: "3CDEAC4F-748D-4359-A5B4-4A37596BD651")!, // Message a friend you miss
        UUID(uuidString: "CA67CA03-77E8-4EB7-8622-7B4EF602DAA1")!, // Invite someone for a coffee or walk
        UUID(uuidString: "E9B2C8ED-A676-4AC7-9F60-3B4D8E86F85C")!, // Start a chat with someone new
    ]

    /// Icons for the built-in challenges.
    private static let builtInSymbols: [UUID: String] = [
        UUID(uuidString: "06FD0947-FA5B-4059-B37C-AB21510447C0")!: "drop.fill",
        UUID(uuidString: "7A353D18-F4F4-499D-BCE8-1F9778A41EA6")!: "figure.flexibility",
        UUID(uuidString: "EACA14A6-40EB-4D90-AF8A-D833322605A9")!: "figure.walk",
        UUID(uuidString: "6664BE8B-5F98-41F7-A995-C881B1705E62")!: "wind",
        UUID(uuidString: "E662C46B-6622-4D0E-8B34-5FD2E1A773EF")!: "eye",
        UUID(uuidString: "09FA16EE-056B-41C2-9AD1-6872A8D72CEA")!: "moon.zzz.fill",
        UUID(uuidString: "3CDEAC4F-748D-4359-A5B4-4A37596BD651")!: "message.fill",
        UUID(uuidString: "CA67CA03-77E8-4EB7-8622-7B4EF602DAA1")!: "cup.and.saucer.fill",
        UUID(uuidString: "E9B2C8ED-A676-4AC7-9F60-3B4D8E86F85C")!: "hand.wave.fill",
    ]

    /// Words in a custom challenge's name, matched to an icon.
    private static let keywordSymbols: [(words: [String], symbol: String)] = [
        (["water", "drink", "hydrate"], "drop.fill"),
        (["walk", "steps"], "figure.walk"),
        (["run", "jog"], "figure.run"),
        (["stretch", "yoga"], "figure.flexibility"),
        (["breath", "breathe"], "wind"),
        (["sleep", "bed", "nap"], "moon.zzz.fill"),
        (["eye", "screen"], "eye"),
        (["read", "book", "study"], "book.fill"),
        (["write", "journal", "note"], "pencil"),
        (["music", "song", "listen"], "music.note"),
        (["eat", "food", "fruit", "cook", "meal"], "fork.knife"),
        (["message", "text", "chat"], "message.fill"),
        (["call", "phone"], "phone.fill"),
        (["coffee", "tea"], "cup.and.saucer.fill"),
        (["friend", "someone", "people", "hello"], "person.2.fill"),
        (["outside", "sun", "nature", "park"], "sun.max.fill"),
    ]

    /// The icon shown for this challenge.
    var symbol: String {
        if let symbol = Self.builtInSymbols[id] { return symbol }
        let name = title.lowercased()
        for entry in Self.keywordSymbols where entry.words.contains(where: { name.contains($0) }) {
            return entry.symbol
        }
        return tree.symbol
    }

    /// Whether the detail screen shows a timer.
    var usesTimer: Bool {
        minutes > 0 && !Self.noTimerIds.contains(id)
    }
}

// MARK: - Level badge

/// A small coloured tag for Easy, Medium or Bigger step.
struct LevelBadge: View {
    var level: Level

    private var colors: (fill: Color, text: Color) {
        switch level {
        case .easy:
            return (Color(light: 0xE3EFD3, dark: 0x2E3D24), Color(light: 0x4F6B37, dark: 0xB4D896))
        case .medium:
            return (Color(light: 0xFBEBC8, dark: 0x45391C), Color(light: 0x8A6413, dark: 0xF0CF85))
        case .biggerStep:
            return (Color(light: 0xE6DDF4, dark: 0x352C47), Color(light: 0x5E4A8A, dark: 0xCDBDF0))
        }
    }

    var body: some View {
        Text(ChallengeLogic.label(for: level))
            .font(.sprout(11, .heavy))
            .foregroundStyle(colors.text)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(colors.fill, in: RoundedRectangle(cornerRadius: 7))
    }
}

// MARK: - Row

/// One challenge in a list. Usage: ChallengeRow(challenge: c, isDone: appState.isDoneToday(c))
struct ChallengeRow: View {
    var challenge: Challenge
    var isDone: Bool = false

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: challenge.symbol)
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(challenge.tree.tint)
                .frame(width: 46, height: 46)
                .background(challenge.tree.background, in: RoundedRectangle(cornerRadius: 14))

            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 6) {
                    LevelBadge(level: challenge.level)
                    if challenge.usesTimer {
                        Text("\(challenge.minutes) min")
                            .font(.sprout(12, .bold))
                            .foregroundStyle(Color.sproutMuted)
                    }
                }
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
