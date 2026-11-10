import SwiftUI

/// Names and colours for each wellbeing tree, used across every screen.
extension TreeKind {
    var name: String {
        switch self {
        case .physical: return "Physical"
        case .mental: return "Mental"
        case .social: return "Social"
        }
    }

    var title: String { "\(name) wellbeing" }

    var blurb: String {
        switch self {
        case .physical: return "Moving, drinking water and resting well."
        case .mental: return "Pausing, breathing and giving your mind a break."
        case .social: return "Staying connected with the people around you."
        }
    }

    /// Text and accent colour.
    var tint: Color {
        switch self {
        case .physical: return Color(light: 0x587B3D, dark: 0xA3C981)
        case .mental: return Color(light: 0xB66D86, dark: 0xE7A6BB)
        case .social: return Color(light: 0x4F84A3, dark: 0x92C0DB)
        }
    }

    /// Soft page / card background.
    var background: Color {
        switch self {
        case .physical: return Color(light: 0xE6EFD6, dark: 0x222A1C)
        case .mental: return Color(light: 0xF8E4EA, dark: 0x2D2227)
        case .social: return Color(light: 0xDDEBF3, dark: 0x1E2830)
        }
    }

    /// Deeper shade for cards that sit on the tree background (guides), so they don't blend in.
    var cardColor: Color {
        switch self {
        case .physical: return Color(light: 0xD2E3B6, dark: 0x30402A)
        case .mental: return Color(light: 0xF2CAD6, dark: 0x45303A)
        case .social: return Color(light: 0xC3DCEB, dark: 0x2A3B48)
        }
    }

    var symbol: String {
        switch self {
        case .physical: return "figure.walk"
        case .mental: return "brain.head.profile"
        case .social: return "person.2.fill"
        }
    }
}

/// A rounded progress bar. Used under each tree (always visible, even on a plain button).
struct GrowthBar: View {
    var progress: Double
    var tint: Color
    var height: CGFloat = 7

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.sproutBarTrack)
                Capsule()
                    .fill(tint)
                    .frame(width: max(progress > 0 ? height : 0, geo.size.width * min(max(progress, 0), 1)))
            }
        }
        .frame(height: height)
        .animation(.easeOut(duration: 0.4), value: progress)
        .accessibilityElement()
        .accessibilityValue("\(Int(min(max(progress, 0), 1) * 100)) percent")
    }
}

/// A small ⓘ button. Tapping it shows a short explanation in a bubble.
/// Usage: InfoButton(title: "How growth works", message: "...")
struct InfoButton: View {
    var title: String
    var message: String
    @State private var showing = false

    var body: some View {
        Button {
            showing = true
        } label: {
            Image(systemName: "info.circle")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Color.sproutGreenDark)
                .frame(width: 30, height: 30)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .popover(isPresented: $showing) {
            VStack(alignment: .leading, spacing: 8) {
                Text(title)
                    .font(.sprout(16, .heavy))
                    .foregroundStyle(Color.sproutInk)
                Text(message)
                    .font(.sprout(14, .semibold))
                    .foregroundStyle(Color.sproutMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(16)
            .frame(width: 290, alignment: .leading)
            .presentationCompactAdaptation(.popover)
        }
    }
}
