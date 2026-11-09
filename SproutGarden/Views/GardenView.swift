
import SwiftUI

// Garden Home - First Tab
struct GardenView: View {

    @State var showCheckIn: Bool = false

    // Sprout colour palette
    private let forestGreen = Color(
        red: 88/255,
        green: 123/255,
        blue: 61/255
    )

    private let warmCream = Color(
        red: 247/255,
        green: 243/255,
        blue: 233/255
    )

    var body: some View {

        ZStack {

            // Background - Warm Cream
            warmCream
                .ignoresSafeArea()

            VStack(spacing: 16) {

                // MARK: - Top Bar
                HStack {

                    // Profile Picture
                    Image(systemName: "person.crop.circle.fill")
                        .font(.system(size: 28))
                        .foregroundStyle(forestGreen)
                        .frame(width: 48, height: 48)
                        .background(Color.white)
                        .clipShape(Circle())

                    Spacer()

                    // Notification Bell
                    Image(systemName: "bell.fill")
                        .font(.system(size: 22))
                        .foregroundStyle(forestGreen)
                        .frame(width: 48, height: 48)
                        .background(Color.white)
                        .clipShape(Circle())
                }
                .padding(.top, 8)

                // MARK: - App Title
                Text("Sprout")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundStyle(forestGreen)

                Text("Grow at your own pace.")
                    .font(.system(size: 16))
                    .foregroundStyle(.gray)

                // MARK: - Today / Check-in
                VStack(alignment: .leading, spacing: 10) {

                    Text("TODAY")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundStyle(forestGreen)

                    Text("Good to see you")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(forestGreen)

                    Text("Check in whenever you're ready, and your garden's sky will reflect your day.")
                        .font(.system(size: 14))
                        .foregroundStyle(.gray)

                    Button {
                        showCheckIn = true
                    } label: {
                        Text("Check in")
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(forestGreen)
                    .checkInPulse()
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 22))
                .bubblePopIn()

                // MARK: - Three Wellbeing Trees
                HStack(spacing: 10) {

                    ForEach(
                        Array(TreeKind.allCases.enumerated()),
                        id: \.offset
                    ) { index, tree in

                        VStack(spacing: 10) {

                            // Temporary tree illustration
                            
                            Image(systemName: "leaf.fill")
                                .font(.system(size: 56))
                                .foregroundStyle(Color.green)
                                .treeSway(delay: Double(index) * 1.6)

                            Text(String(describing: tree).capitalized)
                                .font(.system(
                                    size: 13,
                                    weight: .semibold
                                ))
                                .foregroundStyle(forestGreen)

                            Text("Seed")
                                .font(.caption2)
                                .foregroundStyle(.gray)

                            // Placeholder progress
                            ProgressView(
                                value: treeProgress(for: index)
                            )
                            .tint(forestGreen)

                            Text(
                                "\(Int(treeProgress(for: index) * 100))%"
                            )
                            .font(.caption2)
                            .foregroundStyle(.gray)

                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 220)
                        .padding(.horizontal, 8)
                        .background(treeBackground(for: index))
                        .clipShape(
                            RoundedRectangle(cornerRadius: 20)
                        )
                    }
                }

                Spacer(minLength: 8)

                // MARK: - Sprout on the Stump
                Text("🌱")
                    .font(.system(size: 52))
                    .sproutBob()
                    
                Text("Your little Sprout is growing!")
                    .font(.system(size: 13))
                    .foregroundStyle(forestGreen)

            }
            .padding(.horizontal, 16)
            .padding(.bottom, 12)
        }

        // Preserve Chris's Check-in functionality
        .sheet(isPresented: $showCheckIn) {
            CheckInView()
        }
    }

    // MARK: - Tree Illustrations
    private func treeEmoji(for index: Int) -> String {
        switch index {
        case 0:
            return "🌷"
        case 1:
            return "🌸"
        default:
            return "🌼"
        }
    }

    // MARK: - Placeholder Progress
    private func treeProgress(for index: Int) -> Double {
        switch index {
        case 0:
            return 0.65
        case 1:
            return 0.40
        default:
            return 0.80
        }
    }

    // MARK: - Pastel Card Colours
    private func treeBackground(for index: Int) -> Color {
        switch index {
        case 0:
            return Color(
                red: 230/255,
                green: 240/255,
                blue: 220/255
            )
        case 1:
            return Color(
                red: 250/255,
                green: 230/255,
                blue: 235/255
            )
        default:
            return Color(
                red: 225/255,
                green: 238/255,
                blue: 250/255
            )
        }
    }
}

#Preview {
    GardenView()
}
