import SwiftUI

struct BubblePopIn: ViewModifier {
    var delay: Double = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = false

    func body(content: Content) -> some View {
        content
            .scaleEffect(shown || reduceMotion ? 1 : 0.92)
            .opacity(shown ? 1 : 0)
            .onAppear {
                withAnimation(reduceMotion
                              ? .easeOut(duration: 0.2)
                              : .spring(response: 0.45, dampingFraction: 0.6).delay(delay)) {
                    shown = true
                }
            }
    }
}

extension View {
    /// Usage: TodayBubble().bubblePopIn()
    func bubblePopIn(delay: Double = 0) -> some View {
        modifier(BubblePopIn(delay: delay))
    }
}

struct CheckInPulse: ViewModifier {
    var delay: Double = 0.3
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = false
    @State private var breathing = false

    func body(content: Content) -> some View {
        content
            .scaleEffect(reduceMotion ? 1 : (shown ? (breathing ? 1.06 : 1) : 0.6))
            .opacity(shown || reduceMotion ? 1 : 0)
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.spring(response: 0.5, dampingFraction: 0.45).delay(delay)) {
                    shown = true
                }
                withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true).delay(delay + 0.7)) {
                    breathing = true
                }
            }
    }
}

extension View {
    /// Usage: CheckInButton().checkInPulse()
    func checkInPulse(delay: Double = 0.3) -> some View {
        modifier(CheckInPulse(delay: delay))
    }
}

#Preview {
    VStack(spacing: 10) {
        Text("TODAY · SOFT SUNSHINE")
            .font(.caption.weight(.heavy))
            .tracking(1)
            .foregroundStyle(Color(red: 0.18, green: 0.27, blue: 0.14))
            .padding(.horizontal, 14).padding(.vertical, 6)
            .background(Color(red: 0.89, green: 0.92, blue: 0.82), in: Capsule())

        Text("Soft sunshine today")
            .font(.system(.title, design: .rounded).weight(.bold))
            .foregroundStyle(Color(red: 0.18, green: 0.27, blue: 0.14))

        Text("A steady day is worth noticing.")
            .foregroundStyle(Color(red: 0.23, green: 0.23, blue: 0.17))

        Text("Check in")
            .font(.headline)
            .foregroundStyle(.white)
            .padding(.horizontal, 28).padding(.vertical, 12)
            .background(Color(red: 0.37, green: 0.49, blue: 0.26), in: Capsule())
            .checkInPulse()
    }
    .padding(24)
    .background(.white, in: RoundedRectangle(cornerRadius: 44))
    .shadow(color: .black.opacity(0.15), radius: 16, y: 10)
    .bubblePopIn()
    .padding(24)
    .background(Color(red: 0.80, green: 0.88, blue: 0.92))
}
