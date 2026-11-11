import SwiftUI

// MARK: - Reflection after a challenge

struct ReflectionQuestionsView: View {

    @Environment(\.dismiss) private var dismiss
    @Environment(AppState.self) private var appState

    /// The challenge being reflected on. nil = a general reflection.
    var challenge: Challenge? = nil
    /// Called after saving. If set, the screen that opened this closes too.
    var onSaved: (() -> Void)? = nil

    @State private var mood: Mood?
    @State private var helped: Helped?
    @State private var again: Again?
    @State private var note = ""
    @State private var saved = false
    @State private var saving = false
    @State private var loaded = false
    @FocusState private var noteFocused: Bool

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
                        MoodPicker(selection: $mood) { pickMood($0) }
                    }

                    // Questions 2-4 change with the mood picked above
                    if let mood {
                    question(2, ReflectionPrompts.helpedQuestion(for: mood)) {
                        chips(ReflectionPrompts.helpedOptions(for: mood), selection: helped,
                              label: { ReflectionPrompts.helpedLabel($0, for: mood) }) { helped = $0 }
                    }
                    .id("helped-\(mood)")
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                    }

                    if let mood, helped != nil {
                    question(3, ReflectionPrompts.againQuestion(for: mood)) {
                        chips(ReflectionPrompts.againOptions(for: mood), selection: again,
                              label: { ReflectionPrompts.againLabel($0, for: mood) }) { again = $0 }
                    }
                    .id("again-\(mood)")
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                    }

                    if let mood, again != nil {
                    question(4, ReflectionPrompts.notePrompt(for: mood) + " (optional)") {
                        TagChips(tags: ReflectionPrompts.tags(for: mood), note: $note)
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
                .animation(.easeInOut(duration: 0.3), value: mood)
                .animation(.easeInOut(duration: 0.3), value: helped)
                .animation(.easeInOut(duration: 0.3), value: again)
            }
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

    /// Picking a new mood clears answers that don't fit it any more.
    private func pickMood(_ option: Mood) {
        if let current = helped, !ReflectionPrompts.helpedOptions(for: option).contains(current) { helped = nil }
        if let current = again, !ReflectionPrompts.againOptions(for: option).contains(current) { again = nil }
    }

    private func save() {
        guard let mood, !saving else { return }
        noteFocused = false
        withAnimation { saving = true }
        Task {
            try? await Task.sleep(for: .seconds(0.7))
            appState.reflect(
                on: challenge,
                mood: mood,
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
            mood = today.displayMood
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
