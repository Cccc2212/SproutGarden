import SwiftUI

/// A short "working on it" screen, so the user sees that something changed.
/// Usage: SavingView(message: "Updating your sky…", imageName: "weather-sunny")
///        SavingView(message: "Growing your tree…", systemImage: "leaf.fill", tint: .green)
struct SavingView: View {
    var message: String
    var imageName: String? = nil
    var systemImage: String = "leaf.fill"
    var tint: Color = .sproutGreen
    var backdrop: Color = .sproutCream

    @State private var grow = false

    var body: some View {
        VStack(spacing: 18) {
            Group {
                if let imageName {
                    Image(imageName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 92, height: 92)
                } else {
                    Image(systemName: systemImage)
                        .font(.system(size: 44, weight: .semibold))
                        .foregroundStyle(tint)
                        .frame(width: 92, height: 92)
                        .background(tint.opacity(0.15), in: Circle())
                }
            }
            .scaleEffect(grow ? 1.06 : 0.92)

            HStack(spacing: 10) {
                ProgressView()
                Text(message)
                    .font(.sprout(17, .heavy))
                    .foregroundStyle(Color.sproutGreenDark)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(backdrop.ignoresSafeArea())
        .accessibilityElement(children: .combine)
        .onAppear {
            withAnimation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true)) { grow = true }
        }
    }
}

#Preview {
    SavingView(message: "Growing your tree…")
}
