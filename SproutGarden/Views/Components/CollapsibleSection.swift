import SwiftUI

/// A section that stays folded until the user taps it, so screens feel less busy.
/// Usage:
/// CollapsibleSection("How growth works", summary: "3 tips") {
///     Text("Each challenge adds points to its tree.")
/// }
struct CollapsibleSection<Content: View>: View {
    private let title: String
    private let summary: String?
    private let content: Content
    @State private var isOpen: Bool

    init(_ title: String, summary: String? = nil, startsOpen: Bool = false, @ViewBuilder content: () -> Content) {
        self.title = title
        self.summary = summary
        self.content = content()
        _isOpen = State(initialValue: startsOpen)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Button {
                withAnimation(.easeOut(duration: 0.2)) {
                    isOpen.toggle()
                }
            } label: {
                HStack(spacing: 8) {
                    Text(title)
                        .font(.sprout(16, .heavy))
                        .foregroundStyle(Color.sproutInk)
                    Spacer(minLength: 8)
                    if let summary, !isOpen {
                        Text(summary)
                            .font(.sprout(13, .bold))
                            .foregroundStyle(Color.sproutMuted)
                            .lineLimit(1)
                    }
                    Image(systemName: "chevron.down")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(Color.sproutGreenDark)
                        .rotationEffect(.degrees(isOpen ? 180 : 0))
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityValue(isOpen ? "Expanded" : "Collapsed")

            if isOpen {
                content
                    .transition(.opacity)
            }
        }
    }
}

#Preview {
    CardView {
        CollapsibleSection("How growth works", summary: "3 tips") {
            Text("Each challenge you finish adds points to its tree.")
            Text("Reading a guide adds learning points.")
            Text("Trees grow from Seed to Blooming.")
        }
    }
    .padding()
    .background(Color.sproutCream)
}
