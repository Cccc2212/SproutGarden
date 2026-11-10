import SwiftUI

/// Pick a character and an icon background. Used in onboarding and Customise.
/// Usage: AvatarPicker(buddy: $buddy, background: $background)
struct AvatarPicker: View {
    @Binding var buddy: BuddyKind
    @Binding var background: IconBackground

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 3)

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 12) {
                Text("Character")
                    .font(.sprout(17, .heavy))
                    .foregroundStyle(Color.sproutInk)

                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(BuddyKind.allCases, id: \.self) { option in
                        Button {
                            withAnimation(.easeInOut(duration: 0.2)) { buddy = option }
                        } label: {
                            VStack(spacing: 4) {
                                BuddyView(kind: option, size: 58)
                                Text(BuddyView.name(for: option))
                                    .font(.sprout(12, .heavy))
                                    .foregroundStyle(Color.sproutInk)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(buddy == option ? Color.sproutGreenSoft : Color.sproutCream, in: RoundedRectangle(cornerRadius: 16))
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(buddy == option ? Color.sproutGreen : Color.sproutBorder, lineWidth: buddy == option ? 2 : 1)
                            )
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(buddy == option ? .isSelected : [])
                    }
                }
            }

            VStack(alignment: .leading, spacing: 12) {
                Text("Icon background")
                    .font(.sprout(17, .heavy))
                    .foregroundStyle(Color.sproutInk)

                HStack(spacing: 0) {
                    ForEach(IconBackground.allCases, id: \.self) { option in
                        Button {
                            withAnimation(.easeInOut(duration: 0.2)) { background = option }
                        } label: {
                            ZStack {
                                Circle().fill(option.color).frame(width: 40, height: 40)
                                if background == option {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundStyle(Color(sproutHex: 0x2F4523))
                                }
                            }
                            .overlay(
                                Circle()
                                    .stroke(background == option ? Color.sproutGreen : Color.sproutBorder, lineWidth: background == option ? 2 : 1)
                                    .frame(width: 46, height: 46)
                            )
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(option.label)
                        .accessibilityAddTraits(background == option ? .isSelected : [])
                    }
                }
            }
        }
    }
}

#Preview {
    AvatarPicker(buddy: .constant(.sprout), background: .constant(.cream))
        .padding()
        .background(Color.sproutCard)
}
