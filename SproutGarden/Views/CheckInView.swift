import SwiftUI

// MARK: - Daily Check-in

struct CheckInView: View {

    @Environment(\.dismiss) private var dismiss
    @Environment(AppState.self) private var appState

    @State private var selectedMood: Mood?
    @State private var selectedFactors: Set<Factor> = []
    @State private var saved: CheckIn?

    private let moodColumns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 3)
    private let factorColumns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 2)

    var body: some View {
        if let saved {
            CheckInResponseView(checkIn: saved) {
                dismiss()
            }
        } else {
            form
        }
    }

    // MARK: - Form

    private var form: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {

                VStack(alignment: .leading, spacing: 6) {
                    Text("How are you feeling?")
                        .font(.sprout(28, .bold))
                        .foregroundStyle(Color.sproutGreenDark)
                    Text("Take a little moment to check in with yourself. Your garden’s sky will reflect your day.")
                        .font(.sprout(15, .semibold))
                        .foregroundStyle(Color.sproutMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }

                // Mood
                VStack(alignment: .leading, spacing: 12) {
                    Text("Choose your mood")
                        .font(.sprout(17, .heavy))
                        .foregroundStyle(Color.sproutInk)

                    LazyVGrid(columns: moodColumns, spacing: 10) {
                        ForEach(Mood.allCases, id: \.self) { mood in
                            moodTile(mood)
                        }
                    }
                }
                .padding(16)
                .background(Color.sproutCard, in: RoundedRectangle(cornerRadius: 22))

                // Factors
                VStack(alignment: .leading, spacing: 12) {
                    Text("What’s affecting you?")
                        .font(.sprout(17, .heavy))
                        .foregroundStyle(Color.sproutInk)
                    Text("Optional. Pick any that apply.")
                        .font(.sprout(13, .semibold))
                        .foregroundStyle(Color.sproutMuted)

                    LazyVGrid(columns: factorColumns, spacing: 10) {
                        ForEach(Factor.allCases, id: \.self) { factor in
                            factorTile(factor)
                        }
                    }
                }
                .padding(16)
                .background(Color.sproutCard, in: RoundedRectangle(cornerRadius: 22))

                PillButton(title: "Save check-in", fullWidth: true) {
                    save()
                }
                .opacity(selectedMood == nil ? 0.45 : 1)
                .disabled(selectedMood == nil)

                Text("Every feeling is welcome in your garden.")
                    .font(.sprout(12, .semibold))
                    .foregroundStyle(Color.sproutMuted)
                    .frame(maxWidth: .infinity)
            }
            .padding(18)
        }
        .background(Color.sproutCream)
        .safeAreaInset(edge: .top, spacing: 0) {
            HStack {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(Color.sproutGreenDark)
                        .frame(width: 42, height: 42)
                        .background(Color.sproutCard, in: Circle())
                }
                .accessibilityLabel("Close")
                Spacer()
                Text("DAILY CHECK-IN")
                    .font(.sprout(12, .heavy))
                    .tracking(1.2)
                    .foregroundStyle(Color.sproutGreenDark)
                Spacer()
                Color.clear.frame(width: 42, height: 42)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Color.sproutCream.ignoresSafeArea(edges: .top))
        }
    }

    private func moodTile(_ mood: Mood) -> some View {
        let isOn = selectedMood == mood
        return Button {
            selectedMood = mood
        } label: {
            VStack(spacing: 6) {
                MoodFace(mood: mood, size: 44)
                Text(CheckInLogic.label(for: mood))
                    .font(.sprout(14, .heavy))
                    .foregroundStyle(Color.sproutInk)
                Text(subtitle(for: mood))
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

    private func factorTile(_ factor: Factor) -> some View {
        let isOn = selectedFactors.contains(factor)
        return Button {
            if isOn {
                selectedFactors.remove(factor)
            } else {
                selectedFactors.insert(factor)
            }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 17))
                Text(CheckInLogic.label(for: factor))
                    .font(.sprout(14, .bold))
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .foregroundStyle(Color.sproutGreenDark)
            .padding(.horizontal, 12)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: 50, alignment: .leading)
            .background(isOn ? Color.sproutGreenSoft : Color.sproutCream, in: RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    private func subtitle(for mood: Mood) -> String {
        switch mood {
        case .happy: return "Light and energised"
        case .calm: return "Steady and settled"
        case .okay: return "Getting through"
        case .stressed: return "Too much on"
        case .tired: return "Low energy"
        case .down: return "Heavy or flat"
        }
    }

    private func save() {
        guard let mood = selectedMood else { return }
        let factors = Factor.allCases.filter { selectedFactors.contains($0) }
        let checkIn = appState.checkIn(mood: mood, factors: factors)
        withAnimation(.easeOut(duration: 0.25)) {
            saved = checkIn
        }
    }
}

#Preview {
    CheckInView()
        .environment(AppState(preview: true))
}
