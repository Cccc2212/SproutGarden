
import SwiftUI


struct ChallengesView: View {
	var body: some View {
		ScrollView {
			VStack(alignment: .leading, spacing: 16) {
				Text("Challenges")
					.font(.largeTitle)
					.fontWeight(.bold)
				
				Text("No challenges yet")
			}
			.padding(.horizontal, 16)
		}
	}
}

#Preview {
	ChallengesView()
}
