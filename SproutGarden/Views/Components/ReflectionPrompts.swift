import SwiftUI

/// Questions, answers and quick tags that change with the feeling the user picks.
/// Used by ReflectionQuestionsView (after a challenge) and ReflectView (daily).
enum ReflectionPrompts {

    private static func isPositive(_ feel: Feel) -> Bool {
        feel == .happy || feel == .energised || feel == .calm
    }

    // MARK: Question 2: did it help?

    static func helpedQuestion(for feel: Feel) -> String {
        switch feel {
        case .happy, .energised, .calm: return "Did it lift your day?"
        case .okay: return "Did it help at all?"
        case .tired: return "Did it help, even a bit?"
        case .notSure: return "Did anything change?"
        }
    }

    static func helpedOptions(for feel: Feel) -> [Helped] {
        switch feel {
        case .happy, .energised, .calm: return [.yes, .aLittle]
        case .okay: return [.yes, .aLittle, .notReally]
        case .tired: return [.aLittle, .notReally, .notSure]
        case .notSure: return [.aLittle, .notReally, .notSure]
        }
    }

    static func helpedLabel(_ helped: Helped, for feel: Feel) -> String {
        switch (helped, feel) {
        case (.yes, .happy), (.yes, .energised), (.yes, .calm): return "Yes, a lot"
        case (.aLittle, .tired): return "A bit"
        case (.aLittle, .notSure): return "Something shifted"
        case (.notSure, .tired): return "Too tired to tell"
        case (.notSure, .notSure): return "Still not sure"
        default: return ReflectionLogic.label(for: helped)
        }
    }

    // MARK: Question 3: again?

    static func againQuestion(for feel: Feel) -> String {
        switch feel {
        case .happy, .energised, .calm: return "Do it again soon?"
        case .okay, .notSure: return "Would you do it again?"
        case .tired: return "Try it on a better day?"
        }
    }

    static func againOptions(for feel: Feel) -> [Again] {
        isPositive(feel) ? [.yes, .maybe] : [.yes, .maybe, .no]
    }

    static func againLabel(_ again: Again, for feel: Feel) -> String {
        switch (again, feel) {
        case (.yes, .happy), (.yes, .energised), (.yes, .calm): return "Yes, soon"
        case (.no, .tired): return "Probably not"
        default: return ReflectionLogic.label(for: again)
        }
    }

    // MARK: Note

    static func notePrompt(for feel: Feel) -> String {
        switch feel {
        case .happy: return "What made today good?"
        case .energised: return "What gave you energy?"
        case .calm: return "What helped you feel calm?"
        case .okay: return "Anything stand out today?"
        case .tired: return "What wore you out?"
        case .notSure: return "What’s on your mind?"
        }
    }

    /// Quick tags that add a few words to the note.
    static func tags(for feel: Feel) -> [String] {
        switch feel {
        case .happy: return ["Time with friends", "Got things done", "Good weather"]
        case .energised: return ["Moved my body", "Slept well", "Fresh air"]
        case .calm: return ["Slowed down", "Quiet time", "Less on my plate"]
        case .okay: return ["Pretty normal day", "Hard to start", "Glad I did it"]
        case .tired: return ["Bad sleep", "Long shift", "Too much study"]
        case .notSure: return ["Mixed feelings", "Hard to focus", "A lot on my mind"]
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
