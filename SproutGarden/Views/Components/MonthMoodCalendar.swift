import SwiftUI

/// A month of check-in moods. Arrows move between months.
struct MonthMoodCalendar: View {
    @Environment(AppState.self) private var appState
    @State private var month = Date()

    private var calendar: Calendar { Calendar.current }

    private var isCurrentMonth: Bool {
        calendar.isDate(month, equalTo: Date(), toGranularity: .month)
    }

    private var monthTitle: String {
        month.formatted(.dateTime.month(.wide).year())
    }

    /// Blank cells first so day 1 lands on the right weekday.
    private var days: [Date?] {
        guard let interval = calendar.dateInterval(of: .month, for: month),
              let count = calendar.range(of: .day, in: .month, for: month)?.count else { return [] }
        let firstWeekday = calendar.component(.weekday, from: interval.start)
        let offset = (firstWeekday - calendar.firstWeekday + 7) % 7
        let blanks: [Date?] = Array(repeating: nil, count: offset)
        let dates: [Date?] = (0..<count).map { calendar.date(byAdding: .day, value: $0, to: interval.start) }
        return blanks + dates
    }

    private var weekdayLetters: [String] {
        let symbols = calendar.veryShortWeekdaySymbols
        let start = calendar.firstWeekday - 1
        return Array(symbols[start...] + symbols[..<start])
    }

    private var moodsByDay: [Date: Mood] {
        var result: [Date: Mood] = [:]
        for checkIn in appState.checkIns(inMonthOf: month) {
            result[calendar.startOfDay(for: checkIn.date)] = checkIn.mood
        }
        return result
    }

    var body: some View {
        let moods = moodsByDay
        VStack(spacing: 12) {
            HStack {
                Button {
                    if let previous = calendar.date(byAdding: .month, value: -1, to: month) { month = previous }
                } label: {
                    Image(systemName: "chevron.left")
                }
                .accessibilityLabel("Previous month")

                Spacer()

                Text(monthTitle)
                    .font(.sprout(16, .heavy))
                    .foregroundStyle(Color.sproutInk)

                Spacer()

                Button {
                    if let next = calendar.date(byAdding: .month, value: 1, to: month) { month = next }
                } label: {
                    Image(systemName: "chevron.right")
                }
                .disabled(isCurrentMonth)
                .accessibilityLabel("Next month")
            }
            .font(.system(size: 15, weight: .bold))
            .foregroundStyle(Color.sproutGreenDark)

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 7), spacing: 6) {
                ForEach(Array(weekdayLetters.enumerated()), id: \.offset) { _, letter in
                    Text(letter)
                        .font(.sprout(11, .heavy))
                        .foregroundStyle(Color.sproutMuted)
                }

                ForEach(Array(days.enumerated()), id: \.offset) { _, day in
                    if let day {
                        VStack(spacing: 2) {
                            if let mood = appState.latestReflection(on: day)?.displayMood {
                                MoodFace(mood: mood, size: 28)
                            } else if let mood = moods[calendar.startOfDay(for: day)] {
                                MoodFace(mood: mood, size: 28)
                            } else {
                                Circle()
                                    .stroke(Color.sproutBorder, style: StrokeStyle(lineWidth: 1.5, dash: [3, 3]))
                                    .frame(width: 26, height: 26)
                                    .padding(1)
                            }
                            Text("\(calendar.component(.day, from: day))")
                                .font(.sprout(10, .bold))
                                .foregroundStyle(calendar.isDateInToday(day) ? Color.sproutGreenDark : Color.sproutMuted)
                        }
                    } else {
                        Color.clear.frame(height: 40)
                    }
                }
            }

            Text("\(moods.count) check-in\(moods.count == 1 ? "" : "s") this month")
                .font(.sprout(12, .bold))
                .foregroundStyle(Color.sproutMuted)
        }
    }
}

#Preview {
    MonthMoodCalendar()
        .padding()
        .environment(AppState(preview: true))
}
