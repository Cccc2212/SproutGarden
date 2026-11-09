import SwiftUI

/// A round mood face, using the images in Assets.xcassets/MoodFaces.
/// Usage: MoodFace(mood: .happy)          // check-in moods
///        MoodFace(feel: .energised)      // how a challenge felt
struct MoodFace: View {
    private let assetName: String
    private let label: String
    let size: CGFloat

    init(mood: Mood, size: CGFloat = 44) {
        self.assetName = "mood-\(mood)"
        self.label = MoodFace.readable("\(mood)")
        self.size = size
    }

    init(feel: Feel, size: CGFloat = 44) {
        self.assetName = "mood-\(feel)"
        self.label = MoodFace.readable("\(feel)")
        self.size = size
    }

    var body: some View {
        Image(assetName)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .accessibilityLabel(label)
    }

    /// "notSure" -> "Not sure", "happy" -> "Happy"
    private static func readable(_ raw: String) -> String {
        raw == "notSure" ? "Not sure" : raw.capitalized
    }
}

#Preview {
    VStack(spacing: 16) {
        HStack {
            ForEach(Mood.allCases, id: \.self) { MoodFace(mood: $0) }
        }
        HStack {
            ForEach(Feel.allCases, id: \.self) { MoodFace(feel: $0) }
        }
    }
    .padding()
    .background(Color.sproutCream)
}
