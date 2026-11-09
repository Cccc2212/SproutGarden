import SwiftUI

// Sprout uses the rounded system font so the app feels soft and friendly.
// Usage: .font(.sprout(16, .bold))
extension Font {
    static func sprout(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }
}
