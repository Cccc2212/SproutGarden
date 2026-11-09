import SwiftUI

struct TreeSway: ViewModifier {
    var delay: Double = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var swayed = false

    func body(content: Content) -> some View {
        content
            // Starts tilted at -1.2° so there's no jump when the sway begins.
            .rotationEffect(.degrees(reduceMotion ? 0 : (swayed ? 1.2 : -1.2)), anchor: .bottom)
            .onAppear {
                guard !reduceMotion else { return }
                // Autoreversing halves of 2.5s make one full side-to-side loop 5s.
                withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true).delay(delay)) {
                    swayed = true
                }
            }
    }
}

extension View {
    /// Usage: TreeView().treeSway(delay: 1.6)
    func treeSway(delay: Double = 0) -> some View {
        modifier(TreeSway(delay: delay))
    }
}

#Preview {
    let canopies: [(color: Color, delay: Double)] = [
        (Color(red: 0.66, green: 0.79, blue: 0.39), 0),    // physical
        (Color(red: 0.95, green: 0.70, blue: 0.74), 1.6),  // mental
        (Color(red: 0.56, green: 0.75, blue: 0.42), 3.2)   // social
    ]

    VStack(spacing: 0) {
        Spacer()

        HStack(alignment: .bottom, spacing: 32) {
            ForEach(canopies.indices, id: \.self) { index in
                VStack(spacing: -10) {
                    Circle()
                        .fill(canopies[index].color)
                        .frame(width: 70, height: 70)
                        .zIndex(1)
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color(red: 0.55, green: 0.40, blue: 0.27))
                        .frame(width: 16, height: 50)
                }
                .treeSway(delay: canopies[index].delay)
            }
        }

        // Grass strip
        Rectangle()
            .fill(Color(red: 0.55, green: 0.73, blue: 0.42))
            .frame(height: 40)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color(red: 0.80, green: 0.88, blue: 0.92))
}
