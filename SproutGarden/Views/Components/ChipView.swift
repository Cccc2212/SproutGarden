import SwiftUI

/// A small selectable chip, e.g. for check-in factors (Study, Sleep, Money...).
/// Usage: ChipView(title: "Study", isSelected: picked) { picked.toggle() }
struct ChipView: View {
    var title: String
    var isSelected: Bool = false
    var action: () -> Void = {}

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.sprout(14, .bold))
                .foregroundStyle(isSelected ? Color.white : Color.sproutGreenDark)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(isSelected ? Color.sproutGreen : Color.sproutChip, in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    HStack {
        ChipView(title: "Study", isSelected: true)
        ChipView(title: "Sleep")
        ChipView(title: "Money")
    }
    .padding()
    .background(Color.sproutCream)
}
