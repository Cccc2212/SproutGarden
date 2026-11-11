import SwiftUI

// MARK: - Customise (profile: name, character, icon background, account)

struct CustomiseView: View {

    @Environment(\.dismiss) private var dismiss
    @Environment(AppState.self) private var appState
    @Environment(AccountService.self) private var account
    @AppStorage("sprout.hasOnboarded") private var hasOnboarded = false

    @State private var name = ""
    @State private var buddy: BuddyKind = .sprout
    @State private var background: IconBackground = .cream
    @State private var showTour = false
    @State private var showPasswordReset = false
    @State private var loggingOut = false
    @State private var confirmLogOut = false
    @State private var confirmReset = false
    @State private var remindersBlocked = false
    @AppStorage(Reminders.enabledKey) private var remindersOn = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {

                // Preview
                VStack(spacing: 8) {
                    ProfileAvatar(buddy: buddy, background: background.rawValue, size: 120)
                    Text(name.isEmpty ? BuddyView.name(for: buddy) : name)
                        .font(.sprout(22, .bold))
                        .foregroundStyle(Color.sproutGreenDark)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(Color.sproutCard, in: RoundedRectangle(cornerRadius: 24))

                // Name
                VStack(alignment: .leading, spacing: 8) {
                    Text("Your name")
                        .font(.sprout(17, .heavy))
                        .foregroundStyle(Color.sproutInk)
                    TextField("First name", text: $name)
                        .font(.sprout(16, .semibold))
                        .textContentType(.givenName)
                        .submitLabel(.done)
                        .padding(12)
                        .background(Color.sproutCream, in: RoundedRectangle(cornerRadius: 14))
                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.sproutBorder))
                    Text("Used in greetings and reminders.")
                        .font(.sprout(12, .semibold))
                        .foregroundStyle(Color.sproutMuted)
                }
                .padding(16)
                .background(Color.sproutCard, in: RoundedRectangle(cornerRadius: 22))

                AvatarPicker(buddy: $buddy, background: $background)
                    .padding(16)
                    .background(Color.sproutCard, in: RoundedRectangle(cornerRadius: 22))

                PillButton(title: "Save", fullWidth: true) {
                    appState.updateProfile(name: name, buddy: buddy, colour: background.rawValue)
                    Reminders.refresh(for: appState)
                    dismiss()
                }

                remindersCard
                accountCard
                resetCard
            }
            .padding(18)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Color.sproutCream)
        .safeAreaInset(edge: .top, spacing: 0) {
            HStack {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(Color.sproutGreenDark)
                        .frame(width: 42, height: 42)
                        .background(Color.sproutCard, in: Circle())
                }
                .accessibilityLabel("Close without saving")
                Spacer()
                Text("Profile")
                    .font(.sprout(17, .heavy))
                    .foregroundStyle(Color.sproutGreenDark)
                Spacer()
                Color.clear.frame(width: 42, height: 42)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Color.sproutCream.ignoresSafeArea(edges: .top))
        }
        .sheet(isPresented: $showPasswordReset) {
            ForgotPasswordView(email: account.account?.email ?? "")
                .environment(account)
                .presentationDetents([.medium])
        }
        .sheet(isPresented: $showTour) {
            TutorialView { showTour = false }
        }
        .confirmationDialog("Reset your garden?", isPresented: $confirmReset, titleVisibility: .visible) {
            Button("Reset garden", role: .destructive) {
                appState.resetGarden()
                Reminders.refresh(for: appState)
                dismiss()
            }
        } message: {
            Text("This clears your check-ins, reflections, challenges and tree growth. Your name, character and account stay. This can’t be undone.")
        }
        .confirmationDialog("Log out of Sprout?", isPresented: $confirmLogOut, titleVisibility: .visible) {
            Button("Log out", role: .destructive) { logOut() }
        } message: {
            Text(account.account?.isGuest == false
                 ? "Your garden stays saved to your account."
                 : "You’re using Sprout without an account, so this garden will be cleared.")
        }
        .onAppear {
            name = appState.displayName.isEmpty ? "" : appState.user.name
            buddy = appState.user.buddyKind
            background = IconBackground(rawValue: appState.user.colour) ?? .cream
        }
    }

    private var accountCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Account")
                .font(.sprout(17, .heavy))
                .foregroundStyle(Color.sproutInk)

            if let current = account.account, !current.isGuest {
                Label(current.email, systemImage: "envelope")
                    .font(.sprout(14, .semibold))
                    .foregroundStyle(Color.sproutMuted)
                Text(AccountService.storageNote)
                    .font(.sprout(12, .semibold))
                    .foregroundStyle(Color.sproutMuted)
            } else {
                Text("You’re using Sprout without an account.")
                    .font(.sprout(14, .semibold))
                    .foregroundStyle(Color.sproutMuted)
            }

            Divider()

            if let current = account.account, !current.isGuest {
                Button {
                    showPasswordReset = true
                } label: {
                    Label("Change password", systemImage: "key")
                        .font(.sprout(15, .bold))
                        .foregroundStyle(Color.sproutGreenDark)
                }
            }

            Button {
                showTour = true
            } label: {
                Label("How Sprout works", systemImage: "questionmark.circle")
                    .font(.sprout(15, .bold))
                    .foregroundStyle(Color.sproutGreenDark)
            }

            Button {
                confirmLogOut = true
            } label: {
                HStack(spacing: 8) {
                    if loggingOut { ProgressView().controlSize(.small) }
                    Label(account.account?.isGuest == false ? "Log out" : "Start over", systemImage: "rectangle.portrait.and.arrow.right")
                        .font(.sprout(15, .bold))
                        .foregroundStyle(Color.red.opacity(0.85))
                }
            }
            .disabled(loggingOut)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color.sproutCard, in: RoundedRectangle(cornerRadius: 22))
    }

    private var remindersCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Toggle(isOn: Binding(get: { remindersOn }, set: setReminders)) {
                Label("Daily reminders", systemImage: "bell")
                    .font(.sprout(16, .heavy))
                    .foregroundStyle(Color.sproutInk)
            }
            .tint(Color.sproutGreen)
            Text(remindersBlocked
                 ? "Notifications are off for Sprout. Turn them on in the iPhone’s Settings → Notifications → Sprout."
                 : "Check-in at 10 am, water at 1 pm, a stretch at 3:30 pm and reflect at 8 pm. Skipped if you’ve already done it.")
                .font(.sprout(12, .semibold))
                .foregroundStyle(Color.sproutMuted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .background(Color.sproutCard, in: RoundedRectangle(cornerRadius: 22))
    }

    private func setReminders(_ on: Bool) {
        guard on else {
            remindersOn = false
            Reminders.turnOff()
            return
        }
        Task {
            let allowed = await Reminders.requestPermission()
            remindersOn = allowed
            remindersBlocked = !allowed
            Reminders.refresh(for: appState)
        }
    }

    private var resetCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button {
                confirmReset = true
            } label: {
                Label("Reset my garden", systemImage: "arrow.counterclockwise")
                    .font(.sprout(15, .bold))
                    .foregroundStyle(Color.red.opacity(0.85))
            }
            Text("Start fresh: clears check-ins, reflections and tree growth.")
                .font(.sprout(12, .semibold))
                .foregroundStyle(Color.sproutMuted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color.sproutCard, in: RoundedRectangle(cornerRadius: 22))
    }

    private func logOut() {
        loggingOut = true
        Task {
            await account.logOut()
            loggingOut = false
            dismiss()
            hasOnboarded = false
        }
    }
}

#Preview {
    CustomiseView()
        .environment(AppState(preview: true))
        .environment(AccountService())
}
