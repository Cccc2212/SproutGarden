import SwiftUI

struct SproutBob: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var up = false

    func body(content: Content) -> some View {
        content
            .offset(y: up && !reduceMotion ? -3 : 0)
            .onAppear {
                guard !reduceMotion else { return }
                // Autoreversing halves of 1.8s make one full up-and-back loop 3.6s.
                withAnimation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true)) {
                    up = true
                }
            }
    }
}

extension View {
    /// Usage: SproutView().sproutBob()
    func sproutBob() -> some View {
        modifier(SproutBob())
    }
}

#Preview {
    VStack(spacing: -6) {
        // Leaves
        HStack(spacing: -4) {
            Ellipse()
                .fill(Color(red: 0.55, green: 0.73, blue: 0.42))
                .frame(width: 26, height: 12)
                .rotationEffect(.degrees(-25))
            Ellipse()
                .fill(Color(red: 0.65, green: 0.80, blue: 0.51))
                .frame(width: 26, height: 12)
                .rotationEffect(.degrees(25))
        }
        // Body and face
        ZStack {
            Ellipse()
                .fill(Color(red: 0.98, green: 0.96, blue: 0.89))
                .overlay(Ellipse().stroke(Color(red: 0.88, green: 0.82, blue: 0.70), lineWidth: 2))
            VStack(spacing: 5) {
                HStack(spacing: 18) {
                    Capsule().frame(width: 8, height: 3)
                    Capsule().frame(width: 8, height: 3)
                }
                Capsule().frame(width: 9, height: 3)
            }
            .foregroundStyle(Color(red: 0.23, green: 0.18, blue: 0.16))
            HStack(spacing: 34) {
                Circle().fill(Color(red: 0.95, green: 0.64, blue: 0.60).opacity(0.8)).frame(width: 9)
                Circle().fill(Color(red: 0.95, green: 0.64, blue: 0.60).opacity(0.8)).frame(width: 9)
            }
            .offset(y: 8)
        }
        .frame(width: 80, height: 70)
    }
    .sproutBob()
    .padding(24)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color(red: 0.80, green: 0.88, blue: 0.92))
}
