
import SwiftUI

// MARK: - Customise Profile

struct CustomiseView: View {

    @Environment(\.dismiss) private var dismiss

    // Saved profile information
    @AppStorage("sproutAvatar")
    private var savedAvatar = "Sprout"

    @AppStorage("sproutProfileName")
    private var savedName = "Sprout"

    @AppStorage("sproutFrameColour")
    private var savedFrameColour = "Cream"

    // Current editing selections
    @State private var selectedAvatar = "Sprout"
    @State private var profileName = "Sprout"
    @State private var selectedFrameColour = "Cream"
    @State private var showSaved = false

    // MARK: - Brand Colours

    private let forestGreen = Color(
        red: 88.0 / 255,
        green: 123.0 / 255,
        blue: 61.0 / 255
    )

    private let warmCream = Color(
        red: 247.0 / 255,
        green: 243.0 / 255,
        blue: 233.0 / 255
    )

    private let sageMist = Color(
        red: 220.0 / 255,
        green: 233.0 / 255,
        blue: 197.0 / 255
    )

    // MARK: - Avatar Options

    private let avatars = [
        "Sprout",
        "Puppy",
        "Kitty",
        "Cow",
        "Pigtails",
        "Glasses",
        "Bunny",
        "Bear",
        "Panda"
    ]

    // MARK: - Frame Colours

    private let frameColours: [(name: String, colour: Color)] = [
        (
            "Cream",
            Color(red: 247/255, green: 243/255, blue: 233/255)
        ),
        (
            "Green",
            Color(red: 166/255, green: 200/255, blue: 120/255)
        ),
        (
            "Blue",
            Color(red: 213/255, green: 230/255, blue: 239/255)
        ),
        (
            "Orange",
            Color(red: 232/255, green: 193/255, blue: 141/255)
        ),
        (
            "Purple",
            Color(red: 224/255, green: 208/255, blue: 242/255)
        ),
        (
            "Pink",
            Color(red: 246/255, green: 220/255, blue: 227/255)
        )
    ]

    private var currentFrameColour: Color {
        frameColours.first {
            $0.name == selectedFrameColour
        }?.colour ?? warmCream
    }

    private let avatarColumns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    // MARK: - Main View

    var body: some View {

        ZStack {

            warmCream.ignoresSafeArea()

            ScrollView {

                VStack(alignment: .leading, spacing: 24) {

                    // MARK: - Header

                    HStack {

                        Button {
                            dismiss()
                        } label: {

                            Image(systemName: "chevron.left")
                                .font(.system(
                                    size: 18,
                                    weight: .semibold
                                ))
                                .foregroundStyle(forestGreen)
                                .frame(width: 42, height: 42)
                                .background(Color.white)
                                .clipShape(Circle())
                        }

                        Spacer()

                        Text("EDIT PROFILE")
                            .font(.system(
                                size: 11,
                                weight: .bold
                            ))
                            .tracking(1.5)
                            .foregroundStyle(forestGreen)

                        Spacer()

                        Color.clear
                            .frame(width: 42, height: 42)
                    }

                    // MARK: - Title

                    VStack(alignment: .leading, spacing: 8) {

                        Text("Make it yours 🌱")
                            .font(.system(
                                size: 28,
                                weight: .bold
                            ))
                            .foregroundStyle(forestGreen)

                        Text("Choose a little character that feels like you.")
                            .font(.system(size: 14))
                            .foregroundStyle(.gray)
                    }

                    // MARK: - Profile Preview

                    VStack(spacing: 14) {

                        ZStack {

                            Circle()
                                .fill(currentFrameColour)
                                .frame(width: 144, height: 144)

                            Circle()
                                .stroke(
                                    forestGreen.opacity(0.65),
                                    lineWidth: 2
                                )
                                .frame(width: 144, height: 144)

                            Image("buddy-\(selectedAvatar.lowercased())-head")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 112, height: 112)
                                .clipShape(Circle())
                        }

                        Text(
                            profileName.trimmingCharacters(
                                in: .whitespacesAndNewlines
                            ).isEmpty ? "Sprout" : profileName
                        )
                        .font(.system(
                            size: 23,
                            weight: .bold
                        ))
                        .foregroundStyle(forestGreen)

                        Text("Your profile preview")
                            .font(.system(size: 12))
                            .foregroundStyle(.gray)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 24)
                    .background(Color.white)
                    .clipShape(
                        RoundedRectangle(cornerRadius: 24)
                    )

                    // MARK: - Choose Avatar

                    VStack(alignment: .leading, spacing: 16) {

                        Text("Choose your avatar")
                            .font(.system(
                                size: 19,
                                weight: .bold
                            ))
                            .foregroundStyle(forestGreen)

                        LazyVGrid(
                            columns: avatarColumns,
                            spacing: 12
                        ) {

                            ForEach(avatars, id: \.self) { avatar in

                                Button {

                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        selectedAvatar = avatar
                                    }

                                } label: {

                                    VStack(spacing: 8) {

                                        Image("buddy-\(avatar.lowercased())")
                                            .resizable()
                                            .scaledToFit()
                                            .frame(height: 76)

                                        Text(avatar)
                                            .font(.system(
                                                size: 12,
                                                weight: .semibold
                                            ))
                                            .foregroundStyle(forestGreen)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 115)
                                    .background(
                                        selectedAvatar == avatar
                                        ? sageMist.opacity(0.65)
                                        : warmCream
                                    )
                                    .clipShape(
                                        RoundedRectangle(
                                            cornerRadius: 17
                                        )
                                    )
                                    .overlay {

                                        RoundedRectangle(
                                            cornerRadius: 17
                                        )
                                        .stroke(
                                            selectedAvatar == avatar
                                            ? forestGreen
                                            : Color(
                                                red: 232/255,
                                                green: 222/255,
                                                blue: 202/255
                                            ),
                                            lineWidth:
                                                selectedAvatar == avatar
                                                ? 2.5 : 1
                                        )
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(18)
                    .background(Color.white)
                    .clipShape(
                        RoundedRectangle(cornerRadius: 22)
                    )

                    // MARK: - Change Name

                    VStack(alignment: .leading, spacing: 14) {

                        Text("Change your name")
                            .font(.system(
                                size: 19,
                                weight: .bold
                            ))
                            .foregroundStyle(forestGreen)

                        TextField(
                            "Enter your name",
                            text: $profileName
                        )
                        .font(.system(size: 16))
                        .foregroundStyle(forestGreen)
                        .padding(15)
                        .background(warmCream)
                        .clipShape(
                            RoundedRectangle(cornerRadius: 14)
                        )
                        .textInputAutocapitalization(.words)
                        .autocorrectionDisabled()
                    }
                    .padding(18)
                    .background(Color.white)
                    .clipShape(
                        RoundedRectangle(cornerRadius: 22)
                    )

                    // MARK: - Change Frame Colour

                    VStack(alignment: .leading, spacing: 16) {

                        Text("Choose your frame colour")
                            .font(.system(
                                size: 19,
                                weight: .bold
                            ))
                            .foregroundStyle(forestGreen)

                        Text("Pick a pastel colour for your avatar frame.")
                            .font(.system(size: 13))
                            .foregroundStyle(.gray)

                        LazyVGrid(
                            columns: avatarColumns,
                            spacing: 18
                        ) {

                            ForEach(
                                frameColours,
                                id: \.name
                            ) { option in

                                Button {

                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        selectedFrameColour = option.name
                                    }

                                } label: {

                                    VStack(spacing: 10) {

                                        ZStack {

                                            Circle()
                                                .fill(option.colour)
                                                .frame(
                                                    width: 58,
                                                    height: 58
                                                )

                                            if selectedFrameColour == option.name {

                                                Image(
                                                    systemName: "checkmark"
                                                )
                                                .font(.system(
                                                    size: 18,
                                                    weight: .bold
                                                ))
                                                .foregroundStyle(forestGreen)
                                            }
                                        }
                                        .overlay {

                                            Circle()
                                                .stroke(
                                                    selectedFrameColour == option.name
                                                    ? forestGreen
                                                    : Color.clear,
                                                    lineWidth: 2.5
                                                )
                                                .frame(
                                                    width: 65,
                                                    height: 65
                                                )
                                        }

                                        Text(option.name)
                                            .font(.system(
                                                size: 12,
                                                weight: .medium
                                            ))
                                            .foregroundStyle(forestGreen)
                                    }
                                    .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(18)
                    .background(Color.white)
                    .clipShape(
                        RoundedRectangle(cornerRadius: 22)
                    )

                    // MARK: - Save Button

                    Button {

                        saveProfile()

                    } label: {

                        Text("Save Changes")
                            .font(.system(
                                size: 16,
                                weight: .semibold
                            ))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(forestGreen)
                            .clipShape(Capsule())
                    }

                    Spacer(minLength: 20)
                }
                .padding(18)
            }
        }
        .onAppear {

            selectedAvatar = savedAvatar
            profileName = savedName
            selectedFrameColour = savedFrameColour
        }
        .alert(
            "Profile updated! 🌱",
            isPresented: $showSaved
        ) {

            Button("Done") {
                dismiss()
            }

        } message: {

            Text("Your avatar, name and frame colour have been saved.")
        }
    }

    // MARK: - Save Profile

    private func saveProfile() {

        let cleanedName = profileName.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        savedAvatar = selectedAvatar
        savedName = cleanedName.isEmpty ? "Sprout" : cleanedName
        savedFrameColour = selectedFrameColour

        showSaved = true
    }
}

// MARK: - Preview

#Preview {
    CustomiseView()
}
