import SwiftUI

/// The top bar on every main screen: Sprout logo, title and optional buttons.
/// It sits above the scrolling content and paints behind the status bar,
/// so content never shows through under the time and battery.
///
/// Usage:
/// ScrollView { ... }
///     .safeAreaInset(edge: .top, spacing: 0) { SproutHeader(title: "Challenges") }
struct SproutHeader<Trailing: View>: View {
    @Environment(AppState.self) private var appState
    var title: String = "Sprout"
    /// Optional: tapping the logo runs this (the Garden uses it to open Customise).
    var onLogoTap: (() -> Void)? = nil
    @ViewBuilder var trailing: Trailing

    var body: some View {
        ZStack {
            // Title, centred
            Text(title)
                .font(.sprout(24, .bold))
                .foregroundStyle(Color.sproutGreenDark)

            // Logo on the left, optional button on the right
            HStack {
                if let onLogoTap {
                    Button(action: onLogoTap) { logo }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Profile")
                } else {
                    logo
                        .accessibilityHidden(true)
                }
                Spacer()
                trailing
            }
        }
        .frame(minHeight: 46)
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

    /// The user's own character (updates as soon as they save in Customise).
    private var logo: some View {
        ProfileAvatar(
            buddy: appState.user.buddyKind,
            background: appState.user.colour,
            size: 44
        )
        .sproutBob()
    }
}

extension SproutHeader where Trailing == EmptyView {
    init(title: String = "Sprout") {
        self.title = title
        self.onLogoTap = nil
        self.trailing = EmptyView()
    }
}

// MARK: - Top bar with profile and notifications
// The same on Garden, Challenges and Reflect: tap your character for Profile,
// tap the bell for Notifications.
// Usage: .safeAreaInset(edge: .top, spacing: 0) { SproutTopBar(title: "Challenges") }

struct SproutTopBar: View {
    var title: String = "Sprout"

    @Environment(AppState.self) private var appState
    @Environment(AccountService.self) private var account
    @State private var showProfile = false
    @State private var showNotifications = false

    var body: some View {
        SproutHeader(title: title, onLogoTap: { showProfile = true }) {
            Button {
                showNotifications = true
            } label: {
                Image(systemName: "bell.fill")
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundStyle(Color.sproutGreenDark)
                    .frame(width: 44, height: 44)
                    .background(Color.sproutCard, in: Circle())
                    .overlay(Circle().stroke(Color.sproutBorder, lineWidth: 1))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Notifications")
        }
        .sheet(isPresented: $showProfile) {
            CustomiseView()
                .environment(appState)
                .environment(account)
        }
        .sheet(isPresented: $showNotifications) {
            NotificationsView()
                .environment(appState)
        }
    }
}

#Preview {
    ScrollView {
        Text("Content")
    }
    .safeAreaInset(edge: .top, spacing: 0) {
        SproutTopBar(title: "Challenges")
    }
    .environment(AppState(preview: true))
    .environment(AccountService())
}
