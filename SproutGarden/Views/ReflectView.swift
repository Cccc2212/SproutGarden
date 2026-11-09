import SwiftUI

struct ReflectView: View {
	var body: some View {
		ScrollView {
			VStack(alignment: .leading, spacing: 16) {
				Text("Reflect")
					.font(.largeTitle)
					.fontWeight(.bold)
				
				Text("Week strip goes here")
			}
			.padding(.horizontal, 16)
		}
	}
}

#Preview {
	ReflectView()
}
