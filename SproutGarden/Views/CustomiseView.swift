import SwiftUI

// MARK: - Customise

struct CustomiseView: View {

    @Environment(\.dismiss) private var dismiss
    @Environment(AppState.self) private var appState

    @State private var buddy: BuddyKind = .sprout
    @State private var background: IconBackground = .cream

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 3)

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {

                // Preview
                VStack(spacing: 10) {
                    ProfileAvatar(buddy: buddy, background: background.rawValue, size: 150)
                    Text(BuddyView.name(for: buddy))
                        .font(.sprout(22, .bold))
                        .foregroundStyle(Color.sproutGreenDark)
                    Text("This is how your profile icon looks.")
                        .font(.sprout(13, .semibold))
                        .foregroundStyle(Color.sproutMuted)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
                .background(Color.sproutCard, in: RoundedRectangle(cornerRadius: 24))

                // Character
                VStack(alignment: .leading, spacing: 14) {
                    Text("Choose your character")
                        .font(.sprout(19, .heavy))
                        .foregroundStyle(Color.sproutInk)

                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(BuddyKind.allCases, id: \.self) { option in
                            Button {
                                withAnimation(.easeInOut(duration: 0.2)) { buddy = option }
                            } label: {
                                VStack(spacing: 6) {
                                    BuddyView(kind: option, size: 70)
                                    Text(BuddyView.name(for: option))
                                        .font(.sprout(12, .heavy))
                                        .foregroundStyle(Color.sproutInk)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(buddy == option ? Color.sproutGreenSoft : Color.sproutCream, in: RoundedRectangle(cornerRadius: 18))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 18)
                                        .stroke(buddy == option ? Color.sproutGreen : Color.sproutBorder, lineWidth: buddy == option ? 2.5 : 1)
                                )
                            }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(buddy == option ? .isSelected : [])
                        }
                    }
                }
                .padding(16)
                .background(Color.sproutCard, in: RoundedRectangle(cornerRadius: 22))

                // Icon background
                VStack(alignment: .leading, spacing: 14) {
                    Text("Change icon background")
                        .font(.sprout(19, .heavy))
                        .foregroundStyle(Color.sproutInk)
                    Text("Pick a colour to sit behind your character.")
                        .font(.sprout(13, .semibold))
                        .foregroundStyle(Color.sproutMuted)

                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(IconBackground.allCases, id: \.self) { option in
                            Button {
                                withAnimation(.easeInOut(duration: 0.2)) { background = option }
                            } label: {
                                VStack(spacing: 8) {
                                    ZStack {
                                        Circle()
                                            .fill(option.color)
                                            .frame(width: 56, height: 56)
                                        if background == option {
                                            Image(systemName: "checkmark")
                                                .font(.system(size: 18, weight: .bold))
                                                .foregroundStyle(Color.sproutGreenDark)
                                        }
                                    }
                                    .overlay(
                                        Circle()
                                            .stroke(background == option ? Color.sproutGreen : Color.sproutBorder, lineWidth: background == option ? 2.5 : 1)
                                            .frame(width: 64, height: 64)
                                    )
                                    Text(option.label)
                                        .font(.sprout(12, .bold))
                                        .foregroundStyle(Color.sproutInk)
                                }
                                .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(option.label)
                            .accessibilityAddTraits(background == option ? .isSelected : [])
                        }
                    }
                }
                .padding(16)
                .background(Color.sproutCard, in: RoundedRectangle(cornerRadius: 22))

                PillButton(title: "Save", fullWidth: true) {
                    appState.updateProfile(
                        name: appState.user.name,
                        buddy: buddy,
                        colour: background.rawValue
                    )
                    dismiss()
                }
            }
            .padding(18)
        }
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
                Text("CUSTOMISE")
                    .font(.sprout(12, .heavy))
                    .tracking(1.2)
                    .foregroundStyle(Color.sproutGreenDark)
                Spacer()
                Color.clear.frame(width: 42, height: 42)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Color.sproutCream.ignoresSafeArea(edges: .top))
        }
        .onAppear {
            buddy = appState.user.buddyKind
            background = IconBackground(rawValue: appState.user.colour) ?? .cream
        }
    }
}

#Preview {
    CustomiseView()
        .environment(AppState(preview: true))
}
