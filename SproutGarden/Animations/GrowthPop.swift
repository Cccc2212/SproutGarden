import SwiftUI

struct GrowthPop<Trigger: Equatable>: ViewModifier {
    var trigger: Trigger
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var plays = 0

    private struct Values {
        var scale: CGFloat = 0.86
        var opacity: Double = 0.4
    }

    func body(content: Content) -> some View {
        content
            // Start from the "seedling" values so the first frame isn't full size.
            .keyframeAnimator(initialValue: Values(scale: reduceMotion ? 1 : 0.86), trigger: plays) { content, value in
                content
                    .scaleEffect(value.scale, anchor: .bottom)
                    .opacity(value.opacity)
            } keyframes: { _ in
                // Each play snaps back to the start values, then grows to full size.
                KeyframeTrack(\.scale) {
                    MoveKeyframe(reduceMotion ? 1 : 0.86)
                    LinearKeyframe(1, duration: reduceMotion ? 0.2 : 0.7, timingCurve: .easeOut)
                }
                KeyframeTrack(\.opacity) {
                    MoveKeyframe(0.4)
                    LinearKeyframe(1, duration: reduceMotion ? 0.2 : 0.7, timingCurve: .easeOut)
                }
            }
            .onAppear { plays += 1 }
            .onChange(of: trigger) { plays += 1 }
    }
}

extension View {
    /// Usage: TreeView().growthPop(trigger: tree.stage)
    func growthPop(trigger: some Equatable) -> some View {
        modifier(GrowthPop(trigger: trigger))
    }
}

#Preview {
    @Previewable @State var stage = 0

    VStack(spacing: 24) {
        Spacer()

        RoundedRectangle(cornerRadius: 24)
            .fill(Color(red: 0.37, green: 0.49, blue: 0.26))
            .frame(width: 80 + CGFloat(stage) * 20, height: 120 + CGFloat(stage) * 30)
            .growthPop(trigger: stage)

        Button("Grow") {
            stage = (stage + 1) % 5
        }
        .font(.headline)
        .foregroundStyle(.white)
        .padding(.horizontal, 28).padding(.vertical, 12)
        .background(Color(red: 0.37, green: 0.49, blue: 0.26), in: Capsule())
    }
    .padding(24)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color(red: 0.80, green: 0.88, blue: 0.92))
}
