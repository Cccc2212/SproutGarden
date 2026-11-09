
import SwiftUI

// MARK: - Garden Home

struct GardenView: View {

    @State private var showCheckIn = false
    @State private var showProfile = false
    @State private var showNotifications = false
    @State private var selectedTree: GardenTreeSelection?

    // MARK: - Colours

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

    // MARK: - Main View

    var body: some View {

        ZStack {

            warmCream.ignoresSafeArea()

            gardenContent
        }

        // MARK: - Open Check-in

        .sheet(isPresented: $showCheckIn) {
            CheckInView()
        }

        // MARK: - Open Profile

        .sheet(isPresented: $showProfile) {
            CustomiseView()
        }

        // MARK: - Open Notifications

        .sheet(isPresented: $showNotifications) {
            NotificationsView()
        }

        // MARK: - Open Tree Detail

        .sheet(item: $selectedTree) { selection in
            NavigationStack {
                TreeDetailView(treeIndex: selection.index)
            }
        }
    }

    // MARK: - Garden Content

    private var gardenContent: some View {

        ScrollView {

            VStack(spacing: 16) {

                // MARK: - Top Bar

                HStack {

                    // Profile Button

                    Button {
                        showProfile = true
                    } label: {

                        Image(systemName: "person.crop.circle.fill")
                            .font(.system(size: 28))
                            .foregroundStyle(forestGreen)
                            .frame(width: 48, height: 48)
                            .background(Color.white)
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    // Notifications Button

                    Button {
                        showNotifications = true
                    } label: {

                        Image(systemName: "bell.fill")
                            .font(.system(size: 22))
                            .foregroundStyle(forestGreen)
                            .frame(width: 48, height: 48)
                            .background(Color.white)
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 8)

                // MARK: - App Title

                Text("Sprout")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundStyle(forestGreen)

                Text("Grow at your own pace.")
                    .font(.system(size: 16))
                    .foregroundStyle(.gray)

                // MARK: - Check-in Card

                VStack(alignment: .leading, spacing: 10) {

                    Text("TODAY")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundStyle(forestGreen)

                    Text("Good to see you")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(forestGreen)

                    Text(
                        "Check in whenever you're ready, and your garden's sky will reflect your day."
                    )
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
                .frame(
                    maxWidth: .infinity,
                    alignment: .leading
                )
                .background(Color.white)
                .clipShape(
                    RoundedRectangle(cornerRadius: 22)
                )
                .bubblePopIn()

                // MARK: - Three Trees

                HStack(spacing: 10) {

                    ForEach(0..<3, id: \.self) { index in

                        Button {
                            selectedTree = GardenTreeSelection(
                                index: index
                            )

                        } label: {

                            VStack(spacing: 10) {

                                TreeView(
                                    kind: treeKind(for: index),
                                    stage: treeStage(for: index),
                                    width: 80
                                )
                                .growthPop(trigger: treeStage(for: index))
                                .treeSway(delay: Double(index) * 1.6)

                                Text(treeName(for: index))
                                    .font(.system(
                                        size: 13,
                                        weight: .semibold
                                    ))
                                    .foregroundStyle(
                                        treeColor(for: index)
                                    )

                                Text(treeStageName(for: index))
                                    .font(.caption2)
                                    .foregroundStyle(.gray)

                                ProgressView(
                                    value: treeProgress(for: index)
                                )
                                .tint(treeColor(for: index))

                                Text(
                                    "\(treePoints(for: index)) pts"
                                )
                                .font(.caption2)
                                .foregroundStyle(.gray)
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 230)
                            .padding(.horizontal, 8)
                            .background(
                                treeBackground(for: index)
                            )
                            .clipShape(
                                RoundedRectangle(
                                    cornerRadius: 20
                                )
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }

                Text("Tap a tree to see how it's growing 🌱")
                    .font(.system(size: 12))
                    .foregroundStyle(.gray)
                Spacer(minLength: 8)

                // MARK: - Sprout on the Stump
                Text("🌱")
                    .font(.system(size: 52))
                    .sproutBob()
                    
                Text("Your little Sprout is growing!")
                    .font(.system(size: 13))
                    .foregroundStyle(forestGreen)

                Spacer(minLength: 12)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
        }
    }

    // MARK: - Tree Data

    private func treeName(for index: Int) -> String {

        switch index {

        case 0:
            return "Physical"

        case 1:
            return "Mental"

        default:
            return "Social"
        }
    }

    private func treeKind(for index: Int) -> TreeKind {
        TreeKind.allCases[min(max(index, 0), 2)]
    }

    /// Growth from the tree's points, using the rules in Logic/GrowthLogic.swift.
    private func treeGrowth(for index: Int) -> TreeGrowth {
        TreeGrowth(
            tree: treeKind(for: index),
            learningPoints: treePoints(for: index),
            practicePoints: 0,
            reflectionPoints: 0
        )
    }

    /// 0 Seed, 1 Sprout, 2 Sapling, 3 Blooming – picks the tree image.
    private func treeStage(for index: Int) -> Int {
        treeGrowth(for: index).stage.rawValue
    }

    private func treeStageName(for index: Int) -> String {
        treeGrowth(for: index).stage.name
    }

    // Placeholder points until the screens use AppState
    private func treePoints(for index: Int) -> Int {

        switch index {

        case 0:
            return 25

        case 1:
            return 15

        default:
            return 5
        }
    }

    /// Progress towards the next stage (full when blooming).
    private func treeProgress(for index: Int) -> Double {
        treeGrowth(for: index).progressToNextStage
    }

    private func treeColor(for index: Int) -> Color {

        switch index {

        case 0:
            return Color(
                red: 88.0 / 255,
                green: 123.0 / 255,
                blue: 61.0 / 255
            )

        case 1:
            return Color(
                red: 182.0 / 255,
                green: 109.0 / 255,
                blue: 134.0 / 255
            )

        default:
            return Color(
                red: 94.0 / 255,
                green: 145.0 / 255,
                blue: 175.0 / 255
            )
        }
    }

    private func treeBackground(for index: Int) -> Color {

        switch index {

        case 0:
            return Color(
                red: 220.0 / 255,
                green: 233.0 / 255,
                blue: 197.0 / 255
            )

        case 1:
            return Color(
                red: 246.0 / 255,
                green: 220.0 / 255,
                blue: 227.0 / 255
            )

        default:
            return Color(
                red: 213.0 / 255,
                green: 230.0 / 255,
                blue: 239.0 / 255
            )
        }
    }
}

// MARK: - Selected Tree

private struct GardenTreeSelection: Identifiable {

    let index: Int

    var id: Int {
        index
    }
}

// MARK: - Preview

#Preview {
    GardenView()
}
