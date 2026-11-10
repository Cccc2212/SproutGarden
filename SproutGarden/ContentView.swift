//
//  ContentView.swift
//  SproutGarden
//
//  Created by Chris on 6/11/2026.
//

import SwiftUI

// Bottom bar: Garden, Challenges, Reflect

struct ContentView: View {
	var body: some View {
		TabView {
			GardenView()
				.tabItem {
					Label("Garden", systemImage: "leaf.fill")
				}
			
			ChallengesView()
				.tabItem {
					Label("Challenges", systemImage: "flag.fill")
				}
			
			ReflectView()
				.tabItem {
					Label("Reflect", systemImage: "book.fill")
				}
		}
		.tint(Color.sproutGreenDark)
	}
}

#Preview {
	ContentView()
		.environment(AppState(preview: true))
}
