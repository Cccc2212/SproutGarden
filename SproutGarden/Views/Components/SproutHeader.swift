import SwiftUI

/// The top bar on every main screen: Sprout logo, title and optional buttons.
/// It sits above the scrolling content and paints behind the status bar,
/// so content never shows through under the time and battery.
///
/// Usage:
/// ScrollView { ... }
///     .safeAreaInset(edge: .top, spacing: 0) { SproutHeader(title: "Challenges") }
struct SproutHeader<Trailing: View>: View {
    var title: String = "Sprout"
    /// Optional: tapping the logo runs this (the Garden uses it to open Customise).
    var onLogoTap: (() -> Void)? = nil
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HStack(spacing: 10) {
            if let onLogoTap {
                Button(action: onLogoTap) { logo }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Customise your character")
            } else {
                logo
                    .accessibilityHidden(true)
            }

            Text(title)
                .font(.sprout(26, .bold))
                .foregroundStyle(Color.sproutGreenDark)

            Spacer(minLength: 8)

            trailing
        }
        .padding(.horizontal, 16)
        .padding(.top, 6)
        .padding(.bottom, 10)
        .background(Color.sproutCream.ignoresSafeArea(edges: .top))
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Color.sproutBorder.opacity(0.6))
                .frame(height: 0.5)
        }
    }

    private var logo: some View {
        Image("sprout-logo")
            .resizable()
            .scaledToFit()
            .frame(width: 40, height: 40)
            .clipShape(RoundedRectangle(cornerRadius: 11))
    }
}

extension SproutHeader where Trailing == EmptyView {
    init(title: String = "Sprout") {
        self.title = title
        self.onLogoTap = nil
        self.trailing = EmptyView()
    }
}

#Preview {
    ScrollView {
        Text("Content")
    }
    .safeAreaInset(edge: .top, spacing: 0) {
        SproutHeader(title: "Challenges")
    }
}
