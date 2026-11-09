import SwiftUI
 
// Landing page (first tab).

struct GardenView: View {
	
	@State var showCheckIn: Bool = false
	
	var body: some View {
		ZStack {
			
			// Sky (colour will change with the weather later)
			Color.blue.opacity(0.15)
				.ignoresSafeArea()
			
			VStack(alignment: .leading, spacing: 16) {
				
				// Top bar
				HStack {
					Image(systemName: "person.circle.fill")
						.font(.largeTitle)
					Spacer()
					Text("Sprout")
						.font(.title)
						.fontWeight(.semibold)
					Spacer()
					Image(systemName: "bell.fill")
						.font(.title2)
				}
				
				// Today bubble
				VStack(alignment: .leading, spacing: 8) {
					Text("TODAY")
						.font(.caption)
						.fontWeight(.bold)
					Text("Good to see you")
						.font(.title)
						.fontWeight(.bold)
					Text("Check in whenever you're ready, and your garden's sky will reflect your day.")
					Button("Check in") {
						showCheckIn = true
					}
					.buttonStyle(.borderedProminent)
				}
				.padding(16)
				.frame(maxWidth: .infinity, alignment: .leading)
				.background(Color.white)
				.clipShape(RoundedRectangle(cornerRadius: 22))
				
				Spacer()
				
				// Three trees
				HStack(spacing: 16) {
					ForEach(TreeKind.allCases, id: \.self) { tree in
						VStack(spacing: 4) {
							Image(systemName: "leaf.fill")
								.font(.system(size: 56))
								.foregroundStyle(Color.green)
							Text(String(describing: tree).capitalized)
								.fontWeight(.semibold)
							Text("Seed")
								.font(.caption)
							ProgressView(value: 0)
						}
						.frame(maxWidth: .infinity)
					}
				}
				
				// Sprout on the stump
				Text("Sprout on the stump goes here")
					.frame(maxWidth: .infinity)
			}
			.padding(.horizontal, 16)
		}
		.sheet(isPresented: $showCheckIn) {
			CheckInView()
		}
	}
}
 
#Preview {
	GardenView()
}
 
