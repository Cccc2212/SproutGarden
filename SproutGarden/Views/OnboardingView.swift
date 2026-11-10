import SwiftUI

// MARK: - Root
// First launch: Welcome → Sign up / Log in → Profile → Quick tour → Garden.
// After that the app opens straight to the Garden.

struct RootView: View {
    @AppStorage("sprout.hasOnboarded") private var hasOnboarded = false

    var body: some View {
        ZStack {
            if hasOnboarded {
                ContentView()
                    .transition(.opacity)
            } else {
                OnboardingView {
                    withAnimation(.easeInOut(duration: 0.35)) { hasOnboarded = true }
                }
                .transition(.opacity)
            }
        }
    }
}

// MARK: - Onboarding

struct OnboardingView: View {
    var onFinish: () -> Void

    private enum Step { case welcome, signUp, logIn, profile, tour }
    @State private var step: Step = .welcome

    var body: some View {
        ZStack {
            Color.sproutCream.ignoresSafeArea()

            switch step {
            case .welcome:
                WelcomeStep(
                    onStart: { go(.signUp) },
                    onLogIn: { go(.logIn) }
                )
            case .signUp, .logIn:
                AccountFormStep(
                    isSignUp: step == .signUp,
                    onSwitch: { go(step == .signUp ? .logIn : .signUp) },
                    onBack: { go(.welcome) },
                    onSignedUp: { go(.profile) },
                    onLoggedIn: onFinish
                )
            case .profile:
                ProfileStep { go(.tour) }
            case .tour:
                TutorialView(onDone: onFinish)
            }
        }
    }

    private func go(_ next: Step) {
        withAnimation(.easeInOut(duration: 0.3)) { step = next }
    }
}

// MARK: Welcome

private struct WelcomeStep: View {
    var onStart: () -> Void
    var onLogIn: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            BuddyView(kind: .sprout, size: 150)
                .sproutBob()
            Text("Sprout")
                .font(.sprout(40, .heavy))
                .foregroundStyle(Color.sproutGreenDark)
                .padding(.top, 18)
            Text("Small steps for a calmer uni week.")
                .font(.sprout(17, .semibold))
                .foregroundStyle(Color.sproutMuted)
                .multilineTextAlignment(.center)
                .padding(.top, 6)
            Spacer()
            VStack(spacing: 12) {
                PillButton(title: "Get started", fullWidth: true, action: onStart)
                Button("I already have an account", action: onLogIn)
                    .font(.sprout(15, .bold))
                    .foregroundStyle(Color.sproutGreenDark)
                    .padding(.vertical, 8)
            }
        }
        .padding(24)
    }
}

// MARK: Sign up / Log in

private struct AccountFormStep: View {
    var isSignUp: Bool
    var onSwitch: () -> Void
    var onBack: () -> Void
    var onSignedUp: () -> Void
    var onLoggedIn: () -> Void

    @Environment(AccountService.self) private var account

    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var error: String?
    @State private var working = false
    @FocusState private var focus: Field?

    private enum Field { case name, email, password }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(Color.sproutGreenDark)
                        .frame(width: 42, height: 42)
                        .background(Color.sproutCard, in: Circle())
                }
                .accessibilityLabel("Back")

                VStack(alignment: .leading, spacing: 6) {
                    Text(isSignUp ? "Create your account" : "Welcome back")
                        .font(.sprout(28, .heavy))
                        .foregroundStyle(Color.sproutGreenDark)
                    Text(isSignUp ? "So your garden can follow you to any device." : "Log in to pick up your garden.")
                        .font(.sprout(15, .semibold))
                        .foregroundStyle(Color.sproutMuted)
                }

                VStack(spacing: 12) {
                    if isSignUp {
                        field("First name", text: $name, field: .name)
                            .textContentType(.givenName)
                    }
                    field("Email", text: $email, field: .email)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    SecureField(isSignUp ? "Password (6+ characters)" : "Password", text: $password)
                        .textContentType(isSignUp ? .newPassword : .password)
                        .focused($focus, equals: .password)
                        .submitLabel(.go)
                        .onSubmit(submit)
                        .modifier(FieldStyle())
                }

                if let error {
                    Label(error, systemImage: "exclamationmark.circle")
                        .font(.sprout(13, .semibold))
                        .foregroundStyle(Color.red.opacity(0.85))
                        .transition(.opacity)
                }

                Button(action: submit) {
                    HStack(spacing: 8) {
                        if working { ProgressView().tint(.white) }
                        Text(working ? (isSignUp ? "Creating account…" : "Logging in…") : (isSignUp ? "Create account" : "Log in"))
                    }
                    .font(.sprout(16, .heavy))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .foregroundStyle(.white)
                    .background(Color.sproutGreen, in: Capsule())
                }
                .buttonStyle(.plain)
                .disabled(working)

                Button(action: onSwitch) {
                    (isSignUp ? Text("Already have an account? **Log in**") : Text("New here? **Create an account**"))
                        .font(.sprout(14, .semibold))
                        .foregroundStyle(Color.sproutGreenDark)
                        .frame(maxWidth: .infinity)
                }

                if isSignUp {
                    Button {
                        account.continueAsGuest()
                        onSignedUp()
                    } label: {
                        Text("Continue without an account")
                            .font(.sprout(13, .semibold))
                            .foregroundStyle(Color.sproutMuted)
                            .underline()
                            .frame(maxWidth: .infinity)
                    }
                }

                Text(AccountService.storageNote)
                    .font(.sprout(12, .medium))
                    .foregroundStyle(Color.sproutMuted)
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(.center)
                    .padding(.top, 4)
            }
            .padding(24)
            .animation(.easeInOut(duration: 0.2), value: error)
        }
        .scrollDismissesKeyboard(.interactively)
        .sensoryFeedback(.error, trigger: error) { _, new in new != nil }
        .onAppear { focus = isSignUp ? .name : .email }
    }

    private func field(_ title: String, text: Binding<String>, field: Field) -> some View {
        TextField(title, text: text)
            .focused($focus, equals: field)
            .submitLabel(.next)
            .onSubmit { focus = field == .name ? .email : .password }
            .modifier(FieldStyle())
    }

    private func submit() {
        guard !working else { return }
        focus = nil
        error = nil
        working = true
        Task {
            do {
                if isSignUp {
                    try await account.signUp(name: name, email: email, password: password)
                    working = false
                    onSignedUp()
                } else {
                    try await account.logIn(email: email, password: password)
                    working = false
                    onLoggedIn()
                }
            } catch {
                working = false
                self.error = AccountError.from(error).errorDescription
            }
        }
    }
}

private struct FieldStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.sprout(16, .semibold))
            .padding(14)
            .background(Color.sproutCard, in: RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.sproutBorder))
    }
}

// MARK: Profile (name + character)

private struct ProfileStep: View {
    var onNext: () -> Void

    @Environment(AppState.self) private var appState
    @State private var name = ""
    @State private var buddy: BuddyKind = .sprout
    @State private var background: IconBackground = .cream

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Make it yours")
                        .font(.sprout(28, .heavy))
                        .foregroundStyle(Color.sproutGreenDark)
                    Text("Pick a buddy to look after your garden.")
                        .font(.sprout(15, .semibold))
                        .foregroundStyle(Color.sproutMuted)
                }

                HStack(spacing: 14) {
                    ProfileAvatar(buddy: buddy, background: background.rawValue, size: 76)
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Your name")
                            .font(.sprout(13, .heavy))
                            .foregroundStyle(Color.sproutMuted)
                        TextField("First name", text: $name)
                            .font(.sprout(18, .bold))
                            .textContentType(.givenName)
                            .submitLabel(.done)
                    }
                }
                .padding(16)
                .background(Color.sproutCard, in: RoundedRectangle(cornerRadius: 22))

                AvatarPicker(buddy: $buddy, background: $background)
                    .padding(16)
                    .background(Color.sproutCard, in: RoundedRectangle(cornerRadius: 22))
            }
            .padding(24)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom) {
            PillButton(title: "Next", fullWidth: true) {
                appState.updateProfile(name: name, buddy: buddy, colour: background.rawValue)
                onNext()
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .background(Color.sproutCream)
        }
        .onAppear {
            name = appState.displayName.isEmpty ? "" : appState.user.name
            buddy = appState.user.buddyKind
            background = IconBackground(rawValue: appState.user.colour) ?? .cream
        }
    }
}

// MARK: - Tutorial (also opened from Profile → How Sprout works)

struct TutorialView: View {
    var onDone: () -> Void

    @State private var page = 0
    private let lastPage = 3

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                if page < lastPage {
                    Button("Skip", action: onDone)
                        .font(.sprout(15, .bold))
                        .foregroundStyle(Color.sproutMuted)
                }
            }
            .frame(height: 44)
            .padding(.horizontal, 24)

            TabView(selection: $page) {
                TourPage(
                    title: "Your mood sets the sky",
                    text: "Check in once a day. How you feel becomes the weather over your garden. Sunny, cloudy or rainy, all of it is okay."
                ) {
                    HStack(spacing: 16) {
                        Image("weather-sunny").resizable().scaledToFit().frame(width: 84)
                        Image("weather-partly").resizable().scaledToFit().frame(width: 84)
                        Image("weather-rain").resizable().scaledToFit().frame(width: 84)
                    }
                }
                .tag(0)

                TourPage(
                    title: "Three trees to grow",
                    text: "Physical, mental and social. Tap a tree to find short guides and small challenges for it."
                ) {
                    HStack(alignment: .bottom, spacing: 6) {
                        ForEach(TreeKind.allCases, id: \.self) { kind in
                            TreeView(kind: kind, stage: 3, width: 96)
                        }
                    }
                }
                .tag(1)

                TourPage(
                    title: "Small steps add up",
                    text: "Challenges and guides give your trees points. Each week starts fresh, with a slightly bigger goal."
                ) {
                    HStack(alignment: .bottom, spacing: 10) {
                        ForEach(0..<4) { stage in
                            TreeView(kind: .physical, stage: stage, width: 70)
                        }
                    }
                }
                .tag(2)

                TourPage(
                    title: "Reflect once a day",
                    text: "Note how a challenge went. Your week calendar fills in as you go, so you can see what helps."
                ) {
                    BuddyView(kind: .sprout, size: 120).sproutBob()
                }
                .tag(3)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            HStack(spacing: 8) {
                ForEach(0...lastPage, id: \.self) { index in
                    Capsule()
                        .fill(index == page ? Color.sproutGreen : Color.sproutBorder)
                        .frame(width: index == page ? 22 : 8, height: 8)
                }
            }
            .animation(.easeInOut(duration: 0.2), value: page)
            .padding(.bottom, 20)

            PillButton(title: page == lastPage ? "Start growing" : "Next", fullWidth: true) {
                if page == lastPage {
                    onDone()
                } else {
                    withAnimation { page += 1 }
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 16)
        }
        .background(Color.sproutCream.ignoresSafeArea())
        .sensoryFeedback(.selection, trigger: page)
    }
}

private struct TourPage<Art: View>: View {
    var title: String
    var text: String
    @ViewBuilder var art: Art

    var body: some View {
        VStack(spacing: 22) {
            Spacer()
            art
                .frame(height: 180)
            VStack(spacing: 10) {
                Text(title)
                    .font(.sprout(26, .heavy))
                    .foregroundStyle(Color.sproutGreenDark)
                    .multilineTextAlignment(.center)
                Text(text)
                    .font(.sprout(16, .semibold))
                    .foregroundStyle(Color.sproutMuted)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 28)
            Spacer()
        }
    }
}

#Preview("Onboarding") {
    OnboardingView {}
        .environment(AppState(preview: true))
        .environment(AccountService())
}

#Preview("Tour") {
    TutorialView {}
}
