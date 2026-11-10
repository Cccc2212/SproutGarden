
import SwiftUI

// MARK: - Tree Detail View

struct TreeDetailView: View {

    @Environment(\.dismiss) private var dismiss

    var treeIndex: Int = 0

    @State private var showGrowthInfo = false
    @State private var showGuide = false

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

    private let lightGreen = Color(
        red: 220.0 / 255,
        green: 233.0 / 255,
        blue: 197.0 / 255
    )

    // MARK: - Tree Data (UI Demo)

    private var treeName: String {
        switch treeIndex {
        case 0: return "Physical wellbeing"
        case 1: return "Mental wellbeing"
        default: return "Social wellbeing"
        }
    }

    private var treeDescription: String {
        switch treeIndex {
        case 0:
            return "Moving, drinking water and resting well."
        case 1:
            return "Taking care of your mind and emotions."
        default:
            return "Building meaningful connections."
        }
    }

    private var points: Int {
        switch treeIndex {
        case 0: return 25
        case 1: return 15
        default: return 5
        }
    }

    private var kind: TreeKind {
        TreeKind.allCases[min(max(treeIndex, 0), 2)]
    }

    /// Growth from the points, using the rules in Logic/GrowthLogic.swift
    /// (Seed 0, Sprout 15, Sapling 45, Blooming 90).
    private var growth: TreeGrowth {
        TreeGrowth(tree: kind, learningPoints: points, practicePoints: 0, reflectionPoints: 0)
    }

    private var stage: Int {
        growth.stage.rawValue
    }

    private var treeStatus: String {
        growth.stage.name
    }

    private var pointsToNextStage: Int {
        growth.pointsToNextStage ?? 0
    }

    private var nextStageName: String {
        growth.stage.next?.name ?? ""
    }

    private var isFullyGrown: Bool {
        growth.stage.next == nil
    }

    private var progress: Double {
        growth.progressToNextStage
    }

    private var guideTitle: String {
        switch treeIndex {
        case 0:
            return "Why moving helps your wellbeing"
        case 1:
            return "Why taking breaks matters"
        default:
            return "Why connection matters"
        }
    }

    private var guideText: String {
        switch treeIndex {
        case 0:
            return "Small amounts of movement throughout the day can support your physical health. You can begin with a short walk, gentle stretching or another activity that feels comfortable."
        case 1:
            return "Taking short breaks can help you step away from demanding tasks and give yourself time to recharge. Try a gentle breathing exercise or a quiet moment."
        default:
            return "Social connection can support your sense of belonging. Small actions, like checking in with a friend or having a conversation, can help you maintain relationships."
        }
    }

    // MARK: - Main View

    var body: some View {

        ZStack {

            warmCream.ignoresSafeArea()

            ScrollView {

                VStack(alignment: .leading, spacing: 20) {

                    // MARK: - Back Button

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

                        Text("WELLBEING CATEGORY")
                            .font(.system(
                                size: 11,
                                weight: .bold
                            ))
                            .tracking(1)
                            .foregroundStyle(forestGreen)

                        Spacer()

                        Color.clear
                            .frame(width: 42, height: 42)
                    }

                    // MARK: - Tree Header

                    HStack(spacing: 16) {

                        TreeView(kind: kind, stage: stage, width: 84)
                            .growthPop(trigger: stage)
                            .treeSway()
                            .frame(width: 100, height: 120)
                            .background(lightGreen)
                            .clipShape(
                                RoundedRectangle(cornerRadius: 22)
                            )

                        VStack(alignment: .leading, spacing: 8) {

                            Text(treeName)
                                .font(.system(
                                    size: 23,
                                    weight: .bold
                                ))
                                .foregroundStyle(forestGreen)

                            Text(treeStatus)
                                .font(.system(
                                    size: 13,
                                    weight: .semibold
                                ))
                                .foregroundStyle(forestGreen)

                            Text(treeDescription)
                                .font(.system(size: 12))
                                .foregroundStyle(.gray)
                        }
                    }
                    .padding(16)
                    .background(Color.white)
                    .clipShape(
                        RoundedRectangle(cornerRadius: 22)
                    )

                    // MARK: - Growth Progress

                    VStack(alignment: .leading, spacing: 14) {

                        HStack {

                            Text("Growth progress")
                                .font(.system(
                                    size: 18,
                                    weight: .bold
                                ))
                                .foregroundStyle(forestGreen)

                            Spacer()

                            Text("\(points) points")
                                .font(.system(
                                    size: 13,
                                    weight: .semibold
                                ))
                                .foregroundStyle(forestGreen)
                        }

                        ProgressView(value: progress)
                            .tint(forestGreen)

                        if isFullyGrown {
                            Text("Your tree is blooming!")
                                .font(.system(size: 12))
                                .foregroundStyle(.gray)
                        } else {
                            Text(
                                "\(pointsToNextStage) more points to become a \(nextStageName)."
                            )
                            .font(.system(size: 12))
                            .foregroundStyle(.gray)
                        }

                        Divider()

                        // MARK: - Expandable Growth Info

                        Button {
                            withAnimation(.easeInOut) {
                                showGrowthInfo.toggle()
                            }
                        } label: {

                            HStack {

                                Text("How growth works")
                                    .font(.system(
                                        size: 14,
                                        weight: .semibold
                                    ))
                                    .foregroundStyle(forestGreen)

                                Spacer()

                                Image(
                                    systemName: showGrowthInfo
                                    ? "chevron.up"
                                    : "chevron.down"
                                )
                                .foregroundStyle(forestGreen)
                            }
                        }
                        .buttonStyle(.plain)

                        if showGrowthInfo {

                            HStack(spacing: 8) {

                                pointBox(
                                    title: "LEARNING",
                                    value: "+20"
                                )

                                pointBox(
                                    title: "PRACTICE",
                                    value: "+10"
                                )

                                pointBox(
                                    title: "REFLECTION",
                                    value: "+5"
                                )
                            }

                            Text(
                                "Growth shows your learning and practice, not a wellbeing score. Your tree never loses points."
                            )
                            .font(.system(size: 12))
                            .foregroundStyle(.gray)
                            .fixedSize(
                                horizontal: false,
                                vertical: true
                            )
                        }
                    }
                    .padding(18)
                    .background(Color.white)
                    .clipShape(
                        RoundedRectangle(cornerRadius: 22)
                    )

                    // MARK: - Read Guide

                    VStack(alignment: .leading, spacing: 14) {

                        Text("Suggested learning")
                            .font(.system(
                                size: 18,
                                weight: .bold
                            ))
                            .foregroundStyle(forestGreen)

                        Text(guideTitle)
                            .font(.system(
                                size: 15,
                                weight: .semibold
                            ))
                            .foregroundStyle(forestGreen)

                        Text("Learn something small for your wellbeing.")
                            .font(.system(size: 12))
                            .foregroundStyle(.gray)

                        Button {
                            showGuide = true
                        } label: {

                            Text("Read the guide")
                                .font(.system(
                                    size: 14,
                                    weight: .semibold
                                ))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 13)
                                .background(forestGreen)
                                .clipShape(Capsule())
                        }
                    }
                    .padding(18)
                    .background(lightGreen.opacity(0.6))
                    .clipShape(
                        RoundedRectangle(cornerRadius: 22)
                    )

                    Spacer(minLength: 20)
                }
                .padding(18)
            }
        }
        .navigationBarBackButtonHidden(true)

        // MARK: - Guide Sheet

        .sheet(isPresented: $showGuide) {

            NavigationStack {

                ZStack {

                    warmCream.ignoresSafeArea()

                    ScrollView {

                        VStack(alignment: .leading, spacing: 18) {

                            Text("🌱")
                                .font(.system(size: 44))

                            Text(guideTitle)
                                .font(.system(
                                    size: 26,
                                    weight: .bold
                                ))
                                .foregroundStyle(forestGreen)

                            Text(guideText)
                                .font(.system(size: 16))
                                .foregroundStyle(.secondary)
                                .fixedSize(
                                    horizontal: false,
                                    vertical: true
                                )

                            Text("Small steps count.")
                                .font(.system(
                                    size: 15,
                                    weight: .semibold
                                ))
                                .foregroundStyle(forestGreen)
                        }
                        .padding(24)
                    }
                }
                .toolbar {

                    ToolbarItem(
                        placement: .topBarTrailing
                    ) {
                        Button("Done") {
                            showGuide = false
                        }
                        .foregroundStyle(forestGreen)
                    }
                }
            }
        }
    }

    // MARK: - Points Box

    private func pointBox(
        title: String,
        value: String
    ) -> some View {

        VStack(spacing: 6) {

            Text(title)
                .font(.system(
                    size: 9,
                    weight: .bold
                ))
                .foregroundStyle(forestGreen)

            Text(value)
                .font(.system(
                    size: 17,
                    weight: .bold
                ))
                .foregroundStyle(forestGreen)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(warmCream)
        .clipShape(
            RoundedRectangle(cornerRadius: 12)
        )
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        TreeDetailView(treeIndex: 0)
    }
}
