import SwiftUI

/// Sprout's rounded button.
/// Usage: PillButton(title: "Start challenge") { ... }
///        PillButton(title: "Maybe later", style: .secondary) { ... }
struct PillButton: View {
    enum Style {
        case primary, secondary
    }

    var title: String
    var systemImage: String? = nil
    var style: Style = .primary
    var fullWidth: Bool = false
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Text(title)
                if let systemImage {
                    Image(systemName: systemImage)
                }
            }
            .font(.sprout(16, .heavy))
            .frame(maxWidth: fullWidth ? .infinity : nil)
            .padding(.horizontal, 22)
            .padding(.vertical, 12)
            .foregroundStyle(style == .primary ? Color.white : Color.sproutGreenDark)
            .background(style == .primary ? Color.sproutGreen : Color.sproutGreenSoft, in: Capsule())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    VStack(spacing: 12) {
        PillButton(title: "Read the guide") {}
        PillButton(title: "Start challenge", systemImage: "arrow.right", fullWidth: true) {}
        PillButton(title: "Maybe later", style: .secondary) {}
    }
    .padding()
    .background(Color.sproutCream)
}
