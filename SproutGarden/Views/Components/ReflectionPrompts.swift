import SwiftUI

/// Questions, answers and quick tags that change with the mood the user picks.
/// Uses the same six moods as the check-in.
/// Used by ReflectionQuestionsView (after a challenge) and ReflectView (daily).
enum ReflectionPrompts {

    private static func isPositive(_ mood: Mood) -> Bool {
        mood == .happy || mood == .calm
    }

    // MARK: Question 2: did it help?

    static func helpedQuestion(for mood: Mood) -> String {
        switch mood {
        case .happy, .calm: return "Did it lift your day?"
        case .okay: return "Did it help at all?"
        case .tired: return "Did it help, even a bit?"
        case .stressed: return "Did it take the edge off?"
        case .down: return "Did it make things a little lighter?"
        }
    }

    static func helpedOptions(for mood: Mood) -> [Helped] {
        switch mood {
        case .happy, .calm: return [.yes, .aLittle]
        case .okay: return [.yes, .aLittle, .notReally]
        case .tired, .stressed, .down: return [.aLittle, .notReally, .notSure]
        }
    }

    static func helpedLabel(_ helped: Helped, for mood: Mood) -> String {
        switch (helped, mood) {
        case (.yes, .happy), (.yes, .calm): return "Yes, a lot"
        case (.aLittle, .tired): return "A bit"
        case (.aLittle, .stressed): return "A little calmer"
        case (.aLittle, .down): return "A little lighter"
        case (.notSure, .tired): return "Too tired to tell"
        case (.notSure, .stressed), (.notSure, .down): return "Hard to say"
        default: return ReflectionLogic.label(for: helped)
        }
    }

    // MARK: Question 3: again?

    static func againQuestion(for mood: Mood) -> String {
        switch mood {
        case .happy, .calm: return "Do it again soon?"
        case .okay: return "Would you do it again?"
        case .tired, .stressed, .down: return "Try it again on another day?"
        }
    }

    static func againOptions(for mood: Mood) -> [Again] {
        isPositive(mood) ? [.yes, .maybe] : [.yes, .maybe, .no]
    }

    static func againLabel(_ again: Again, for mood: Mood) -> String {
        switch (again, mood) {
        case (.yes, .happy), (.yes, .calm): return "Yes, soon"
        case (.no, .tired), (.no, .stressed), (.no, .down): return "Probably not"
        default: return ReflectionLogic.label(for: again)
        }
    }

    // MARK: Note

    static func notePrompt(for mood: Mood) -> String {
        switch mood {
        case .happy: return "What made today good?"
        case .calm: return "What helped you feel calm?"
        case .okay: return "Anything stand out today?"
        case .stressed: return "What’s weighing on you?"
        case .tired: return "What wore you out?"
        case .down: return "What made today feel heavy?"
        }
    }

    /// Quick tags that add a few words to the note.
    static func tags(for mood: Mood) -> [String] {
        switch mood {
        case .happy: return ["Time with friends", "Got things done", "Good weather"]
        case .calm: return ["Slowed down", "Quiet time", "Less on my plate"]
        case .okay: return ["Pretty normal day", "Hard to start", "Glad I did it"]
        case .stressed: return ["Deadlines", "Too much on", "Money worries"]
        case .tired: return ["Bad sleep", "Long shift", "Too much study"]
        case .down: return ["Felt alone", "Missing home", "Hard day"]
        }
    }
}

/// Tap a tag to add it to the note (tap again to remove it).
/// Usage: TagChips(tags: ReflectionPrompts.tags(for: feel), note: $note)
struct TagChips: View {
    var tags: [String]
    @Binding var note: String

    private let columns = [GridItem(.adaptive(minimum: 120), spacing: 8)]

    var body: some View {
        LazyVGrid(columns: columns, alignment: .leading, spacing: 8) {
            ForEach(tags, id: \.self) { tag in
                let isOn = note.localizedCaseInsensitiveContains(tag)
                Button {
                    toggle(tag)
                } label: {
                    Label(tag, systemImage: isOn ? "checkmark" : "plus")
                        .font(.sprout(13, .bold))
                        .foregroundStyle(isOn ? Color.white : Color.sproutGreenDark)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                        .frame(maxWidth: .infinity, minHeight: 36)
                        .padding(.horizontal, 6)
                        .background(isOn ? Color.sproutGreen : Color.sproutChip, in: Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
    }

    private func toggle(_ tag: String) {
        if let range = note.range(of: tag, options: .caseInsensitive) {
            note.removeSubrange(range)
            note = note
                .replacingOccurrences(of: ", ,", with: ",")
                .trimmingCharacters(in: CharacterSet(charactersIn: ", ").union(.whitespacesAndNewlines))
        } else {
            let trimmed = note.trimmingCharacters(in: .whitespacesAndNewlines)
            note = trimmed.isEmpty ? tag : trimmed + ", " + tag.lowercased()
        }
    }
}

#Preview {
    TagChips(tags: ReflectionPrompts.tags(for: .tired), note: .constant("Bad sleep"))
        .padding()
}
