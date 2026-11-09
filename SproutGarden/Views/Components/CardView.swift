import SwiftUI

/// A soft white card used across Sprout.
/// Usage:
/// CardView {
///     Text("Growth progress")
///     ProgressView(value: 0.65)
/// }
struct CardView<Content: View>: View {
    var padding: CGFloat = Spacing.l
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            content
        }
        .padding(padding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.sproutCard, in: RoundedRectangle(cornerRadius: Spacing.cardRadius))
        .overlay(
            RoundedRectangle(cornerRadius: Spacing.cardRadius)
                .stroke(Color.sproutBorder, lineWidth: 1)
        )
    }
}

#Preview {
    CardView {
        Text("Growth progress")
            .font(.sprout(17, .heavy))
            .foregroundStyle(Color.sproutInk)
        Text("25 more points to become a Blooming tree.")
            .font(.sprout(14))
            .foregroundStyle(Color.sproutMuted)
    }
    .padding()
    .background(Color.sproutCream)
}
