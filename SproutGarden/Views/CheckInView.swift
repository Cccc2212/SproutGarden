import SwiftUI

struct CheckInView: View {
	var body: some View {
		ScrollView {
			VStack(alignment: .leading, spacing: 16) {
				Text("How are you feeling?")
					.font(.largeTitle)
					.fontWeight(.bold)
				
				ForEach(Mood.allCases, id: \.self) { mood in
					Text(String(describing: mood).capitalized)
				}
				
				Text("What's affecting you?")
					.font(.title2)
					.fontWeight(.semibold)
				
				ForEach(Factor.allCases, id: \.self) { factor in
					Text(String(describing: factor).capitalized)
				}
			}
			.padding(.horizontal, 16)
		}
	}
}

#Preview {
	CheckInView()
}
