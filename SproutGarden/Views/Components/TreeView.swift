import SwiftUI

/// A wellbeing tree at its growth stage, using the images in Assets.xcassets/Trees.
/// Usage: TreeView(kind: .physical, stage: 2)
///        TreeView(kind: .mental, stage: stage).growthPop(trigger: stage).treeSway()
struct TreeView: View {
    var kind: TreeKind
    var stage: Int          // 0 Seed, 1 Sprout, 2 Sapling, 3 Blooming
    var width: CGFloat = 128

    var body: some View {
        Image(TreeView.assetName(kind: kind, stage: stage))
            .resizable()
            .scaledToFit()
            .frame(width: width, height: width * 1.25)
            .accessibilityLabel("\(TreeView.name(for: kind)) tree, \(TreeView.stageName(stage))")
    }

    /// e.g. "tree-physical-2"
    static func assetName(kind: TreeKind, stage: Int) -> String {
        "tree-\(kind)-\(min(max(stage, 0), 3))"
    }

    static func stageName(_ stage: Int) -> String {
        ["Seed", "Sprout", "Sapling", "Blooming"][min(max(stage, 0), 3)]
    }

    static func name(for kind: TreeKind) -> String {
        String(describing: kind).capitalized
    }
}

#Preview {
    VStack(spacing: 16) {
        ForEach(TreeKind.allCases, id: \.self) { kind in
            HStack(alignment: .bottom, spacing: 8) {
                ForEach(0..<4, id: \.self) { stage in
                    TreeView(kind: kind, stage: stage, width: 80)
                }
            }
        }
    }
    .padding()
    .background(Color.sproutCream)
}
