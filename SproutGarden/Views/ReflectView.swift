import SwiftUI

// MARK: - Reflect tab

struct ReflectView: View {

    @Environment(AppState.self) private var appState

    @State private var feel: Feel?
    @State private var note = ""
    @State private var showAllReflections = false
    @State private var showMonths = false
    @State private var savedMessage = false
    @State private var saving = false
    @State private var loadedToday = false
    @FocusState private var noteFocused: Bool

    private let feelColumns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 3)

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    weekCard
                    todayCard
                    recentCard
                }
                .padding(16)
                .padding(.bottom, 20)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Color.sproutCream)
            .safeAreaInset(edge: .top, spacing: 0) {
                SproutHeader(title: "Reflect")
            }
            .toolbar(.hidden, for: .navigationBar)
            .onAppear(perform: loadToday)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { noteFocused = false }
                }
            }
        }
    }

    // MARK: - Your week (updates from check-ins)

    private var weekCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Your week")
                .font(.sprout(19, .heavy))
                .foregroundStyle(Color.sproutInk)

            HStack(spacing: 4) {
                ForEach(appState.weekStrip) { day in
                    let isToday = Calendar.current.isDateInToday(day.date)
                    VStack(spacing: 6) {
                        Text(day.date.formatted(.dateTime.weekday(.narrow)))
                            .font(.sprout(11, .heavy))
                            .foregroundStyle(isToday ? Color.sproutGreenDark : Color.sproutMuted)
                        if let feel = day.feel {
                            MoodFace(feel: feel, size: 34)
                        } else if let mood = day.mood {
                            MoodFace(mood: mood, size: 34)
                        } else {
                            Circle()
                                .stroke(Color.sproutBorder, style: StrokeStyle(lineWidth: 1.5, dash: [3, 3]))
                                .frame(width: 32, height: 32)
                                .padding(1)
                        }
                        Text("\(Calendar.current.component(.day, from: day.date))")
                            .font(.sprout(10, .bold))
                            .foregroundStyle(Color.sproutMuted)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                    .background(isToday ? Color.sproutGreenSoft : Color.clear, in: RoundedRectangle(cornerRadius: 12))
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(dayLabel(date: day.date, feel: day.feel, mood: day.mood))
                }
            }

            Text(appState.weeklySummary)
                .font(.sprout(13, .semibold))
                .foregroundStyle(Color.sproutMuted)
                .fixedSize(horizontal: false, vertical: true)

            Button {
                withAnimation(.easeOut(duration: 0.2)) { showMonths.toggle() }
            } label: {
                HStack {
                    Text(showMonths ? "Hide past months" : "See past months")
                        .font(.sprout(14, .heavy))
                    Spacer()
                    Image(systemName: "chevron.down")
                        .rotationEffect(.degrees(showMonths ? 180 : 0))
                }
                .foregroundStyle(Color.sproutGreenDark)
                .frame(minHeight: 40)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if showMonths {
                MonthMoodCalendar()
                    .transition(.opacity)
            }
        }
        .padding(16)
        .background(Color.sproutCard, in: RoundedRectangle(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(Color.sproutBorder, lineWidth: 1))
    }

    private func dayLabel(date: Date, feel: Feel?, mood: Mood?) -> String {
        let weekday = date.formatted(.dateTime.weekday(.wide))
        if let feel { return weekday + ", " + ReflectionLogic.label(for: feel) }
        if let mood { return weekday + ", " + CheckInLogic.label(for: mood) }
        return weekday + ", nothing logged"
    }

    // MARK: - Today's reflection

    private var todayCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("TODAY’S REFLECTION")
                .font(.sprout(11, .heavy))
                .tracking(1)
                .foregroundStyle(Color.sproutMuted)
            Text("How are you feeling right now?")
                .font(.sprout(19, .heavy))
                .foregroundStyle(Color.sproutInk)

            if appState.todaysReflection != nil {
                Label("You’ve reflected today. Saving again will update it, not add a new one.", systemImage: "pencil.circle.fill")
                    .font(.sprout(13, .bold))
                    .foregroundStyle(Color.sproutGreenDark)
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.sproutGreenSoft, in: RoundedRectangle(cornerRadius: 12))
            }

            feelGrid

            // The note and save button open once a feeling is picked
            if feel != nil {
                noteSection
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(16)
        .background(Color.sproutCard, in: RoundedRectangle(cornerRadius: 22))
        .animation(.easeInOut(duration: 0.3), value: feel)
        .sensoryFeedback(.selection, trigger: feel)
        .sensoryFeedback(.success, trigger: savedMessage) { _, done in done }
    }

    private var feelGrid: some View {
            LazyVGrid(columns: feelColumns, spacing: 10) {
                ForEach(Feel.allCases, id: \.self) { option in
                    Button {
                        feel = option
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

    private var noteSection: some View {
            VStack(alignment: .leading, spacing: 14) {
            Text(feel.map { ReflectionPrompts.notePrompt(for: $0) } ?? "What made you feel this way?")
                .font(.sprout(15, .heavy))
                .foregroundStyle(Color.sproutInk)

            if let feel {
                TagChips(tags: ReflectionPrompts.tags(for: feel), note: $note)
                    .id(feel)
            }

            TextEditor(text: $note)
                .font(.sprout(15, .semibold))
                .focused($noteFocused)
                .frame(minHeight: 110)
                .scrollContentBackground(.hidden)
                .padding(8)
                .background(Color.sproutCream, in: RoundedRectangle(cornerRadius: 14))
                .overlay(alignment: .topLeading) {
                    if note.isEmpty && !noteFocused {
                        Text("Write a few words, or skip it.")
                            .font(.sprout(15, .semibold))
                            .foregroundStyle(Color.sproutMuted.opacity(0.7))
                            .padding(16)
                            .allowsHitTesting(false)
                    }
                }

            HStack {
                if noteFocused {
                    Button("Done typing") { noteFocused = false }
                        .font(.sprout(14, .heavy))
                        .foregroundStyle(Color.sproutGreenDark)
                }
                Spacer()
                if savedMessage {
                    Label("Saved", systemImage: "checkmark.circle.fill")
                        .font(.sprout(14, .heavy))
                        .foregroundStyle(Color.sproutGreen)
                }
            }

            if saving {
                HStack(spacing: 10) {
                    ProgressView()
                    Text("Saving…")
                        .font(.sprout(16, .heavy))
                        .foregroundStyle(Color.sproutGreenDark)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
            } else {
                PillButton(title: appState.todaysReflection == nil ? "Save reflection" : "Update today’s reflection", fullWidth: true) {
                    save()
                }
            }
            }
    }

    // MARK: - Recent reflections

    private var recentCard: some View {
        let all = appState.recentReflections()
        let shown = showAllReflections ? all : Array(all.prefix(3))

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent reflections")
                    .font(.sprout(19, .heavy))
                    .foregroundStyle(Color.sproutInk)
                Spacer()
                Text("\(all.count)")
                    .font(.sprout(13, .heavy))
                    .foregroundStyle(Color.sproutMuted)
            }

            if all.isEmpty {
                Text("Your reflections will appear here. After a challenge, a quick reflection adds +\(GrowthLogic.reflectionPoints) points.")
                    .font(.sprout(13, .semibold))
                    .foregroundStyle(Color.sproutMuted)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                ForEach(shown) { reflection in
                    reflectionRow(reflection)
                }
                if all.count > 3 {
                    Button(showAllReflections ? "Show less" : "Show all \(all.count)") {
                        withAnimation { showAllReflections.toggle() }
                    }
                    .font(.sprout(14, .heavy))
                    .foregroundStyle(Color.sproutGreenDark)
                }
            }
        }
        .padding(16)
        .background(Color.sproutCard, in: RoundedRectangle(cornerRadius: 22))
    }

    private func reflectionRow(_ reflection: Reflection) -> some View {
        HStack(alignment: .top, spacing: 12) {
            MoodFace(feel: reflection.feel, size: 36)
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(ReflectionLogic.label(for: reflection.feel))
                        .font(.sprout(14, .heavy))
                        .foregroundStyle(Color.sproutInk)
                    Spacer()
                    Text(reflection.date.formatted(.dateTime.day().month(.abbreviated)))
                        .font(.sprout(12, .bold))
                        .foregroundStyle(Color.sproutMuted)
                }
                if let id = reflection.challengeId, let challenge = appState.challenge(id: id) {
                    Text("After “\(challenge.title)”")
                        .font(.sprout(12, .bold))
                        .foregroundStyle(challenge.tree.tint)
                }
                if !reflection.note.isEmpty {
                    Text(reflection.note)
                        .font(.sprout(14, .semibold))
                        .foregroundStyle(Color.sproutMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(12)
        .background(Color.sproutCream, in: RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Save

    private func save() {
        guard !saving else { return }
        noteFocused = false
        savedMessage = false
        withAnimation { saving = true }
        Task {
            try? await Task.sleep(for: .seconds(0.7))
            let existing = appState.todaysReflection
            appState.reflect(
                on: existing?.challengeId.flatMap { appState.challenge(id: $0) },
                feel: feel ?? existing?.feel ?? .notSure,
                helped: existing?.helped ?? .notSure,
                again: existing?.again ?? .maybe,
                note: note
            )
            withAnimation {
                saving = false
                savedMessage = true
            }
        }
    }

    /// Fill in today's reflection so it can be edited.
    private func loadToday() {
        guard !loadedToday else { return }
        loadedToday = true
        if let today = appState.todaysReflection {
            feel = today.feel
            note = today.note
        }
    }
}

#Preview {
    ReflectView()
        .environment(AppState(preview: true))
}
