import SwiftUI

/// The background colours a user can pick for their character icon.
/// The rawValue is what's saved in User.colour.
enum IconBackground: String, CaseIterable {
    case cream, green, blue, orange, purple, pink

    var label: String { rawValue.capitalized }

    var color: Color {
        switch self {
        case .cream: return Color(sproutHex: 0xF4ECD8)
        case .green: return Color(sproutHex: 0xCFE3B4)
        case .blue: return Color(sproutHex: 0xCFE2EE)
        case .orange: return Color(sproutHex: 0xF3D2B0)
        case .purple: return Color(sproutHex: 0xE2D5F2)
        case .pink: return Color(sproutHex: 0xF6D6DF)
        }
    }
}

/// The user's character head in a round icon. Used for the profile button.
/// Usage: ProfileAvatar(buddy: appState.user.buddyKind, background: appState.user.colour, size: 52)
struct ProfileAvatar: View {
    var buddy: BuddyKind
    var background: String
    var size: CGFloat = 52

    private var fill: Color {
        (IconBackground(rawValue: background) ?? .cream).color
    }

    var body: some View {
        // The head art sits slightly low in its image, so nudge it up to centre it
        BuddyView(kind: buddy, size: size * 0.86, headOnly: true)
            .offset(y: -size * 0.035)
            .frame(width: size, height: size)
            .background(fill, in: Circle())
            .clipShape(Circle())
            .overlay(Circle().stroke(Color.white, lineWidth: max(2, size * 0.04)))
            .shadow(color: .black.opacity(0.08), radius: 3, y: 2)
    }
}

#Preview {
    HStack {
        ForEach(IconBackground.allCases, id: \.self) { colour in
            ProfileAvatar(buddy: .sprout, background: colour.rawValue, size: 52)
        }
    }
    .padding()
    .background(Color.sproutCream)
}
