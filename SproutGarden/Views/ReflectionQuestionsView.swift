import SwiftUI

// MARK: - Reflection after a challenge

struct ReflectionQuestionsView: View {

    @Environment(\.dismiss) private var dismiss
    @Environment(AppState.self) private var appState

    /// The challenge being reflected on. nil = a general reflection.
    var challenge: Challenge? = nil
    /// Called after saving. If set, the screen that opened this closes too.
    var onSaved: (() -> Void)? = nil

    @State private var feel: Feel?
    @State private var helped: Helped?
    @State private var again: Again?
    @State private var note = ""
    @State private var saved = false
    @State private var saving = false
    @State private var loaded = false
    @FocusState private var noteFocused: Bool

    private let feelColumns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 3)

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("A moment to reflect")
                            .font(.sprout(28, .bold))
                            .foregroundStyle(Color.sproutGreenDark)
                        if let challenge {
                            Text("After “\(challenge.title)”")
                                .font(.sprout(15, .semibold))
                                .foregroundStyle(Color.sproutMuted)
                        }
                        if appState.todaysReflection != nil && !saved {
                            Label("You’ve reflected today. Saving will update it, not add a new one.", systemImage: "pencil.circle.fill")
                                .font(.sprout(13, .bold))
                                .foregroundStyle(Color.sproutGreenDark)
                                .padding(10)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color.sproutGreenSoft, in: RoundedRectangle(cornerRadius: 12))
                        }
                    }

                    question(1, "How do you feel now?") {
                        LazyVGrid(columns: feelColumns, spacing: 10) {
                            ForEach(Feel.allCases, id: \.self) { option in
                                Button {
                                    pickFeel(option)
                                } label: {
                                    VStack(spacing: 6) {
                                        MoodFace(feel: option, size: 40)
                                        Text(ReflectionLogic.label(for: option))
                                            .font(.sprout(13, .heavy))
                                            .foregroundStyle(Color.sproutInk)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(feel == option ? Color.sproutGreenSoft : Color.sproutCream, in: RoundedRectangle(cornerRadius: 16))
                                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(feel == option ? Color.sproutGreen : Color.clear, lineWidth: 2))
                                }
                                .buttonStyle(.plain)
                                .accessibilityAddTraits(feel == option ? .isSelected : [])
                            }
                        }
                    }

                    // Each question opens after the one before is answered
                    // Questions 2-4 change with the feeling picked above
                    if let feel {
                    question(2, ReflectionPrompts.helpedQuestion(for: feel)) {
                        chips(ReflectionPrompts.helpedOptions(for: feel), selection: helped,
                              label: { ReflectionPrompts.helpedLabel($0, for: feel) }) { helped = $0 }
                    }
                    .id("helped-\(feel)")
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                    }

                    if let feel, helped != nil {
                    question(3, ReflectionPrompts.againQuestion(for: feel)) {
                        chips(ReflectionPrompts.againOptions(for: feel), selection: again,
                              label: { ReflectionPrompts.againLabel($0, for: feel) }) { again = $0 }
                    }
                    .id("again-\(feel)")
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                    }

                    if let feel, again != nil {
                    question(4, ReflectionPrompts.notePrompt(for: feel) + " (optional)") {
                        TagChips(tags: ReflectionPrompts.tags(for: feel), note: $note)
                        TextEditor(text: $note)
                            .font(.sprout(15, .semibold))
                            .focused($noteFocused)
                            .frame(minHeight: 110)
                            .scrollContentBackground(.hidden)
                            .padding(8)
                            .background(Color.sproutCream, in: RoundedRectangle(cornerRadius: 14))
                        if noteFocused {
                            Button("Done typing") { noteFocused = false }
                                .font(.sprout(14, .heavy))
                                .foregroundStyle(Color.sproutGreenDark)
                                .frame(maxWidth: .infinity, alignment: .trailing)
                        }
                    }
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                    }

                    if saved {
                        Label(
                            challenge == nil ? "Saved" : "Saved. Your tree grew a little",
                            systemImage: "checkmark.circle.fill"
                        )
                        .font(.sprout(16, .heavy))
                        .foregroundStyle(Color.sproutGreen)
                        .frame(maxWidth: .infinity)
                    } else if saving {
                        HStack(spacing: 10) {
                            ProgressView()
                            Text("Saving…")
                                .font(.sprout(16, .heavy))
                                .foregroundStyle(Color.sproutGreenDark)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                    } else if again != nil {
                        PillButton(title: "Save reflection", fullWidth: true) {
                            save()
                        }
                        .transition(.opacity)
                    }
                }
                .padding(20)
                .animation(.easeInOut(duration: 0.3), value: feel)
                .animation(.easeInOut(duration: 0.3), value: helped)
                .animation(.easeInOut(duration: 0.3), value: again)
            }
            .sensoryFeedback(.selection, trigger: feel)
            .sensoryFeedback(.success, trigger: saved) { _, done in done }
            .scrollDismissesKeyboard(.interactively)
            .background(Color.sproutCream)
            .onAppear(perform: loadToday)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(saved ? "Done" : "Skip") { dismiss() }
                        .foregroundStyle(Color.sproutGreenDark)
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { noteFocused = false }
                }
            }
        }
    }

    private func question<Content: View>(_ number: Int, _ text: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("QUESTION \(number)")
                .font(.sprout(11, .heavy))
                .tracking(1)
                .foregroundStyle(Color.sproutMuted)
            Text(text)
                .font(.sprout(17, .heavy))
                .foregroundStyle(Color.sproutInk)
            content()
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.sproutCard, in: RoundedRectangle(cornerRadius: 22))
    }

    private func chips<Option: Hashable>(_ options: [Option], selection: Option?, label: @escaping (Option) -> String, pick: @escaping (Option) -> Void) -> some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: options.count > 3 ? 2 : options.count)
        return LazyVGrid(columns: columns, spacing: 8) {
            ForEach(options, id: \.self) { option in
                let isOn = selection == option
                Button {
                    pick(option)
                } label: {
                    Text(label(option))
                        .font(.sprout(14, .bold))
                        .foregroundStyle(isOn ? Color.white : Color.sproutGreenDark)
                        .frame(maxWidth: .infinity, minHeight: 40)
                        .background(isOn ? Color.sproutGreen : Color.sproutChip, in: Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
    }

    /// Picking a new feeling clears answers that don't fit it any more.
    private func pickFeel(_ option: Feel) {
        feel = option
        if let current = helped, !ReflectionPrompts.helpedOptions(for: option).contains(current) { helped = nil }
        if let current = again, !ReflectionPrompts.againOptions(for: option).contains(current) { again = nil }
    }

    private func save() {
        guard let feel, !saving else { return }
        noteFocused = false
        withAnimation { saving = true }
        Task {
            try? await Task.sleep(for: .seconds(0.7))
            appState.reflect(
                on: challenge,
                feel: feel,
                helped: helped ?? .notSure,
                again: again ?? .maybe,
                note: note
            )
            withAnimation {
                saving = false
                saved = true
            }
            // Close automatically after a moment, so there's no extra tap
            try? await Task.sleep(for: .seconds(0.9))
            if let onSaved {
                onSaved()
            } else {
                dismiss()
            }
        }
    }

    /// Fill in today's reflection so it can be edited.
    private func loadToday() {
        guard !loaded else { return }
        loaded = true
        if let today = appState.todaysReflection {
            feel = today.feel
            helped = today.helped
            again = today.again
            note = today.note
        }
    }
}

#Preview {
    ReflectionQuestionsView(challenge: SeedData.challenges[0])
        .environment(AppState(preview: true))
}
