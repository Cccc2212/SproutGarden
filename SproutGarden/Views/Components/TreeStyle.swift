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
        case .physical: return Color(sproutHex: 0x587B3D)
        case .mental: return Color(sproutHex: 0xB66D86)
        case .social: return Color(sproutHex: 0x4F84A3)
        }
    }

    /// Soft page / card background.
    var background: Color {
        switch self {
        case .physical: return Color(sproutHex: 0xE6EFD6)
        case .mental: return Color(sproutHex: 0xF8E4EA)
        case .social: return Color(sproutHex: 0xDDEBF3)
        }
    }

    /// Deeper shade for cards that sit on the tree background (guides), so they don't blend in.
    var cardColor: Color {
        switch self {
        case .physical: return Color(sproutHex: 0xD2E3B6)
        case .mental: return Color(sproutHex: 0xF2CAD6)
        case .social: return Color(sproutHex: 0xC3DCEB)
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
