//
//  ContentView.swift
//  SproutGarden
//
//  Created by Chris on 6/11/2026.
//

import SwiftUI

// Bottom bar: Garden, Challenges, Reflect

struct ContentView: View {
	@Environment(AppState.self) private var appState

	var body: some View {
		TabView(selection: Bindable(appState).selectedTab) {
			GardenView()
				.tabItem {
					Label("Garden", systemImage: "leaf.fill")
				}
				.tag(SproutTab.garden)

			ChallengesView()
				.tabItem {
					Label("Challenges", systemImage: "flag.fill")
				}
				.tag(SproutTab.challenges)

			ReflectView()
				.tabItem {
					Label("Reflect", systemImage: "book.fill")
				}
				.tag(SproutTab.reflect)
		}
		.tint(Color.sproutGreenDark)
	}
}

#Preview {
	ContentView()
		.environment(AppState(preview: true))
		.environment(AccountService())
}
