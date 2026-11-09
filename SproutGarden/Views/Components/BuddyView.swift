import SwiftUI

/// The user's Sprout character, using the images in Assets.xcassets/Characters.
/// Usage: BuddyView(kind: .sprout, size: 86).sproutBob()
///        BuddyView(kind: user.buddyKind, size: 42, headOnly: true)   // profile button
struct BuddyView: View {
    var kind: BuddyKind = .sprout
    var size: CGFloat = 100         // width in points
    var headOnly: Bool = false

    var body: some View {
        Image(BuddyView.assetName(kind: kind, headOnly: headOnly))
            .resizable()
            .scaledToFit()
            .frame(width: size, height: headOnly ? size : size * 1.24)
            .accessibilityLabel(BuddyView.name(for: kind))
    }

    /// e.g. "buddy-sprout" or "buddy-sprout-head"
    static func assetName(kind: BuddyKind, headOnly: Bool) -> String {
        headOnly ? "buddy-\(kind)-head" : "buddy-\(kind)"
    }

    static func name(for kind: BuddyKind) -> String {
        String(describing: kind).capitalized
    }
}

#Preview {
    ScrollView {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 90))], spacing: 16) {
            ForEach(BuddyKind.allCases, id: \.self) { kind in
                VStack(spacing: 6) {
                    BuddyView(kind: kind, size: 80)
                    BuddyView(kind: kind, size: 40, headOnly: true)
                        .background(Color.sproutCard, in: Circle())
                    Text(BuddyView.name(for: kind))
                        .font(.sprout(12, .bold))
                }
            }
        }
        .padding()
    }
    .background(Color.sproutCream)
}
