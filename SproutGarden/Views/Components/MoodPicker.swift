import SwiftUI

/// The six moods in a 3 × 2 grid. Used by the check-in and both reflection screens,
/// so the options, faces and layout are always the same.
/// Usage: MoodPicker(selection: $mood)
///        MoodPicker(selection: $mood) { picked in ... }   // react to a tap
struct MoodPicker: View {
    @Binding var selection: Mood?
    var onPick: (Mood) -> Void = { _ in }

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 3)

    var body: some View {
        LazyVGrid(columns: columns, spacing: 10) {
            ForEach(Mood.allCases, id: \.self) { mood in
                tile(mood)
            }
        }
        .sensoryFeedback(.selection, trigger: selection)
    }

    private func tile(_ mood: Mood) -> some View {
        let isOn = selection == mood
        return Button {
            selection = mood
            onPick(mood)
        } label: {
            VStack(spacing: 6) {
                MoodFace(mood: mood, size: 44)
                Text(CheckInLogic.label(for: mood))
                    .font(.sprout(14, .heavy))
                    .foregroundStyle(Color.sproutInk)
                Text(MoodPicker.subtitle(for: mood))
                    .font(.sprout(11, .semibold))
                    .foregroundStyle(Color.sproutMuted)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 6)
            .frame(maxWidth: .infinity, minHeight: 124, alignment: .top)
            .background(isOn ? Color.sproutGreenSoft : Color.sproutCream, in: RoundedRectangle(cornerRadius: 18))
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(isOn ? Color.sproutGreen : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    static func subtitle(for mood: Mood) -> String {
        switch mood {
        case .happy: return "Light and energised"
        case .calm: return "Steady and settled"
        case .okay: return "Getting through"
        case .stressed: return "Too much on"
        case .tired: return "Low energy"
        case .down: return "Heavy or flat"
        }
    }
}

#Preview {
    MoodPicker(selection: .constant(.calm))
        .padding()
        .environment(AppState(preview: true))
}
