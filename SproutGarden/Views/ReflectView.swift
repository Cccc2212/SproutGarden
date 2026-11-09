import SwiftUI

struct ReflectView: View {
	var body: some View {
		ScrollView {
			VStack(alignment: .leading, spacing: 16) {
				Text("Reflection")
					.font(.largeTitle)
					.fontWeight(.bold)
				
				Text("reflect")
			}
			.padding(.horizontal, 16)
		}
	}
}

#Preview {
	ReflectView()
}
