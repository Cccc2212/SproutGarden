import SwiftUI

// MARK: - Daily Check-in

struct CheckInView: View {

    @Environment(\.dismiss) private var dismiss
    @Environment(AppState.self) private var appState

    @State private var selectedMood: Mood?
    @State private var selectedFactors: Set<Factor> = []
    @State private var saved: CheckIn?
    @State private var saving = false

    private let moodColumns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 3)
    private let factorColumns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 2)

    var body: some View {
        Group {
            if let saved {
                CheckInResponseView(checkIn: saved) {
                    dismiss()
                }
            } else if saving, let mood = selectedMood {
                SavingView(
                    message: "Updating your sky…",
                    imageName: WeatherLogic.weather(for: mood).assetName
                )
            } else {
                form
            }
        }
        .sensoryFeedback(.success, trigger: saved != nil) { _, done in done }
        .onAppear {
            // Updating today's check-in: start from what was picked before
            if let today = appState.todaysCheckIn, selectedMood == nil {
                selectedMood = today.mood
                selectedFactors = Set(today.factors)
            }
        }
    }

    /// Only the factors that fit the chosen mood.
    private func factors(for mood: Mood) -> [Factor] {
        switch mood {
        case .happy: return [.friends, .sleep, .health, .study, .somethingElse]
        case .calm: return [.sleep, .health, .friends, .study, .somethingElse]
        case .okay: return Factor.allCases
        case .stressed: return [.study, .deadlines, .workShifts, .money, .sleep, .somethingElse]
        case .tired: return [.sleep, .workShifts, .study, .deadlines, .health, .somethingElse]
        case .down: return [.friends, .health, .money, .study, .sleep, .somethingElse]
        }
    }

    private func isPositive(_ mood: Mood) -> Bool {
        mood == .happy || mood == .calm
    }

    // MARK: - Form

    private var form: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {

                VStack(alignment: .leading, spacing: 6) {
                    Text("How are you feeling?")
                        .font(.sprout(28, .bold))
                        .foregroundStyle(Color.sproutGreenDark)
                    Text("Pick a mood. It becomes the weather in your garden today.")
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

                    if let mood = selectedMood {
                        let weather = WeatherLogic.weather(for: mood)
                        HStack(spacing: 8) {
                            if let icon = weather.assetName {
                                Image(icon).resizable().scaledToFit().frame(width: 26, height: 26)
                            }
                            Text("Your garden sky: \(weather.label.lowercased())")
                                .font(.sprout(13, .bold))
                                .foregroundStyle(Color.sproutGreenDark)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(weather.skyColor.opacity(0.35), in: RoundedRectangle(cornerRadius: 12))
                        .transition(.opacity)
                        .id(weather)
                    }
                }
                .padding(16)
                .background(Color.sproutCard, in: RoundedRectangle(cornerRadius: 22))

                if let mood = selectedMood {

                // Factors (only after a mood is picked, and only ones that fit it)
                VStack(alignment: .leading, spacing: 12) {
                    Text(isPositive(mood) ? "What’s helping today?" : "What’s affecting you?")
                        .font(.sprout(17, .heavy))
                        .foregroundStyle(Color.sproutInk)
                    Text("Optional. Pick any that apply.")
                        .font(.sprout(13, .semibold))
                        .foregroundStyle(Color.sproutMuted)

                    LazyVGrid(columns: factorColumns, spacing: 10) {
                        ForEach(factors(for: mood), id: \.self) { factor in
                            factorTile(factor)
                        }
                    }
                }
                .padding(16)
                .background(Color.sproutCard, in: RoundedRectangle(cornerRadius: 22))

                .transition(.opacity.combined(with: .move(edge: .bottom)))

                PillButton(title: "Save check-in", fullWidth: true) {
                    save()
                }
                .transition(.opacity)
                }
            }
            .padding(18)
            .animation(.easeInOut(duration: 0.3), value: selectedMood)
        }
        .sensoryFeedback(.selection, trigger: selectedMood)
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
            // Drop factors that don't fit the new mood
            selectedFactors = selectedFactors.filter { factors(for: mood).contains($0) }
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
        guard let mood = selectedMood, !saving else { return }
        let picked = factors(for: mood).filter { selectedFactors.contains($0) }
        withAnimation(.easeInOut(duration: 0.2)) { saving = true }
        // A short pause so the change of sky is noticeable
        Task {
            try? await Task.sleep(for: .seconds(1.2))
            let checkIn = appState.checkIn(mood: mood, factors: picked)
            withAnimation(.easeOut(duration: 0.25)) {
                saving = false
                saved = checkIn
            }
        }
    }
}

#Preview {
    CheckInView()
        .environment(AppState(preview: true))
}
