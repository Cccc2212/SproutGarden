import SwiftUI

// MARK: - Create Challenge

struct CreateChallengeView: View {

    @Environment(\.dismiss) private var dismiss
    @Environment(AppState.self) private var appState

    private enum Field: Hashable {
        case title, why, minutes, step(Int)
    }

    @State private var title = ""
    @State private var tree: TreeKind = .physical
    @State private var level: Level = .easy
    @State private var hasTime = true
    @State private var minutes = 5
    @State private var isCustomTime = false
    @State private var customMinutes = 15
    @State private var why = ""
    @State private var steps: [String] = ["", ""]
    @FocusState private var focus: Field?

    private let quickMinutes = [1, 2, 3, 5, 10]

    /// 0 means no timer.
    private var chosenMinutes: Int {
        guard hasTime else { return 0 }
        return isCustomTime ? min(max(customMinutes, 1), 180) : minutes
    }

    private var cleanTitle: String {
        title.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var cleanSteps: [String] {
        steps
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Grow your own way")
                            .font(.sprout(28, .bold))
                            .foregroundStyle(Color.sproutGreenDark)
                        Text("Make a small challenge that fits your day.")
                            .font(.sprout(15, .semibold))
                            .foregroundStyle(Color.sproutMuted)
                    }

                    // Name
                    field("Challenge name") {
                        TextField("e.g. Stretch between lectures", text: $title)
                            .font(.sprout(16, .semibold))
                            .focused($focus, equals: .title)
                            .submitLabel(.done)
                            .inputBox()
                    }

                    // Tree
                    field("Which tree does it grow?") {
                        HStack(spacing: 10) {
                            ForEach(TreeKind.allCases, id: \.self) { option in
                                Button {
                                    tree = option
                                } label: {
                                    VStack(spacing: 6) {
                                        TreeView(kind: option, stage: 2, width: 52)
                                        Text(option.name)
                                            .font(.sprout(13, .heavy))
                                            .foregroundStyle(option.tint)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(tree == option ? option.background : Color.sproutCard, in: RoundedRectangle(cornerRadius: 18))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 18)
                                            .stroke(tree == option ? option.tint : Color.sproutBorder, lineWidth: tree == option ? 2 : 1)
                                    )
                                }
                                .buttonStyle(.plain)
                                .accessibilityAddTraits(tree == option ? .isSelected : [])
                            }
                        }
                    }

                    // Level
                    field("How big a step?") {
                        Picker("Level", selection: $level) {
                            ForEach(Level.allCases, id: \.self) { option in
                                Text(ChallengeLogic.label(for: option)).tag(option)
                            }
                        }
                        .pickerStyle(.segmented)
                    }

                    // Time
                    VStack(alignment: .leading, spacing: 10) {
                        Toggle(isOn: $hasTime.animation()) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Add a timer")
                                    .font(.sprout(16, .heavy))
                                    .foregroundStyle(Color.sproutInk)
                                Text("Turn off for things you just do, like drinking water.")
                                    .font(.sprout(12, .semibold))
                                    .foregroundStyle(Color.sproutMuted)
                            }
                        }
                        .tint(Color.sproutGreen)

                        if hasTime {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(quickMinutes, id: \.self) { value in
                                        ChipView(title: "\(value) min", isSelected: !isCustomTime && minutes == value) {
                                            isCustomTime = false
                                            minutes = value
                                            focus = nil
                                        }
                                    }
                                    ChipView(title: isCustomTime ? "Custom: \(chosenMinutes) min" : "Custom", isSelected: isCustomTime) {
                                        isCustomTime = true
                                        focus = .minutes
                                    }
                                }
                            }
                            if isCustomTime {
                                HStack(spacing: 8) {
                                    TextField("Minutes", value: $customMinutes, format: .number)
                                        .keyboardType(.numberPad)
                                        .font(.sprout(16, .semibold))
                                        .focused($focus, equals: .minutes)
                                        .frame(width: 80)
                                        .inputBox()
                                    Text("minutes")
                                        .font(.sprout(15, .semibold))
                                        .foregroundStyle(Color.sproutMuted)
                                }
                            }
                        }
                    }

                    // Why
                    field("Why it helps you (optional)") {
                        TextField("e.g. My back gets stiff after long lectures", text: $why, axis: .vertical)
                            .font(.sprout(16, .semibold))
                            .lineLimit(2...4)
                            .focused($focus, equals: .why)
                            .inputBox()
                    }

                    // Steps
                    field("Steps (optional)") {
                        VStack(spacing: 8) {
                            ForEach(steps.indices, id: \.self) { index in
                                HStack(spacing: 10) {
                                    Text("\(index + 1)")
                                        .font(.sprout(13, .heavy))
                                        .foregroundStyle(.white)
                                        .frame(width: 26, height: 26)
                                        .background(tree.tint, in: Circle())
                                    TextField("Step \(index + 1)", text: $steps[index])
                                        .font(.sprout(15, .semibold))
                                        .focused($focus, equals: .step(index))
                                        .inputBox()
                                    if steps.count > 1 {
                                        Button {
                                            focus = nil
                                            steps.remove(at: index)
                                        } label: {
                                            Image(systemName: "minus.circle.fill")
                                                .font(.system(size: 22))
                                                .foregroundStyle(Color.sproutMuted)
                                        }
                                        .accessibilityLabel("Remove step \(index + 1)")
                                    }
                                }
                            }
                            if steps.count < 6 {
                                Button {
                                    steps.append("")
                                    focus = .step(steps.count - 1)
                                } label: {
                                    Label("Add a step", systemImage: "plus.circle.fill")
                                        .font(.sprout(14, .heavy))
                                        .foregroundStyle(Color.sproutGreenDark)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                    }

                    // Preview
                    VStack(alignment: .leading, spacing: 8) {
                        Text("PREVIEW")
                            .font(.sprout(11, .heavy))
                            .tracking(1)
                            .foregroundStyle(Color.sproutMuted)
                        ChallengeRow(
                            challenge: Challenge(
                                tree: tree,
                                level: level,
                                title: cleanTitle.isEmpty ? "Your challenge" : cleanTitle,
                                minutes: chosenMinutes,
                                why: why,
                                steps: cleanSteps
                            )
                        )
                        Text("Finishing it adds +\(GrowthLogic.challengePoints) points to your \(tree.name.lowercased()) tree.")
                            .font(.sprout(12, .semibold))
                            .foregroundStyle(Color.sproutMuted)
                    }

                    PillButton(title: "Create challenge", systemImage: "plus", fullWidth: true) {
                        create()
                    }
                    .opacity(cleanTitle.isEmpty ? 0.45 : 1)
                    .disabled(cleanTitle.isEmpty)
                }
                .padding(20)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Color.sproutCream)
            .navigationTitle("New challenge")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { focus = nil }
                }
            }
        }
    }

    private func create() {
        guard !cleanTitle.isEmpty else { return }
        let reason = why.trimmingCharacters(in: .whitespacesAndNewlines)
        appState.createChallenge(
            title: cleanTitle,
            tree: tree,
            level: level,
            minutes: chosenMinutes,
            why: reason.isEmpty ? "A small step for your wellbeing." : reason,
            steps: cleanSteps
        )
        dismiss()
    }

    private func field<Content: View>(_ label: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(label)
                .font(.sprout(16, .heavy))
                .foregroundStyle(Color.sproutInk)
            content()
        }
    }
}

private extension View {
    func inputBox() -> some View {
        self
            .padding(12)
            .background(Color.sproutCard, in: RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.sproutBorder, lineWidth: 1))
    }
}

#Preview {
    CreateChallengeView()
        .environment(AppState(preview: true))
}
