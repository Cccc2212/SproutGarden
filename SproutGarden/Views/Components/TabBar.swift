import SwiftUI

/// The three tabs in Sprout.
enum SproutTab: CaseIterable {
    case garden, challenges, reflect

    var title: String {
        switch self {
        case .garden: return "Garden"
        case .challenges: return "Challenges"
        case .reflect: return "Reflect"
        }
    }

    var icon: String {
        switch self {
        case .garden: return "leaf"
        case .challenges: return "flag"
        case .reflect: return "book"
        }
    }
}

/// A custom bottom bar styled like the prototype (green pill behind the selected tab).
/// ContentView currently uses the system TabView, so this is optional.
/// Usage: TabBar(selection: $tab)
struct TabBar: View {
    @Binding var selection: SproutTab

    var body: some View {
        HStack(spacing: 0) {
            ForEach(SproutTab.allCases, id: \.self) { tab in
                let isOn = selection == tab
                Button {
                    selection = tab
                } label: {
                    VStack(spacing: 2) {
                        Image(systemName: isOn ? "\(tab.icon).fill" : tab.icon)
                            .font(.system(size: 19, weight: .semibold))
                            .frame(width: 50, height: 30)
                            .background(isOn ? Color.sproutGreenSoft : Color.clear, in: Capsule())
                        Text(tab.title)
                            .font(.sprout(12, .heavy))
                    }
                    .foregroundStyle(isOn ? Color.sproutGreenDark : Color.sproutMuted)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
        .padding(.horizontal, 12)
        .padding(.top, 6)
        .background(
            Color.sproutCard
                .shadow(color: .black.opacity(0.06), radius: 8, y: -2)
                .ignoresSafeArea(edges: .bottom)
        )
    }
}

#Preview {
    VStack {
        Spacer()
        TabBar(selection: .constant(.garden))
    }
    .background(Color.sproutCream)
}
