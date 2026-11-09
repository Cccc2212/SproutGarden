//
//  SproutGardenApp.swift
//  SproutGarden
//
//  Created by Chris on 6/11/2026.
//

import SwiftUI
 
@main
struct SproutGardenApp: App {
	// Shared app data (check-ins, challenges, growth). See Logic/AppState.swift.
	@State private var appState = AppState()

	var body: some Scene {
		WindowGroup {
			ContentView()
				.environment(appState)
		}
	}
}
