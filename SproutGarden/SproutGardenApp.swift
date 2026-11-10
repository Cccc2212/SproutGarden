//
//  SproutGardenApp.swift
//  SproutGarden
//
//  Created by Chris on 6/11/2026.
//

import SwiftUI
#if canImport(FirebaseCore)
import FirebaseCore
#endif

@main
struct SproutGardenApp: App {
	// Shared app data (check-ins, challenges, growth). See Logic/AppState.swift.
	@State private var appState = AppState()
	// Sign up / log in. See Logic/AccountService.swift for where data is saved.
	@State private var account = AccountService()
	@Environment(\.scenePhase) private var scenePhase

	init() {
		#if canImport(FirebaseCore)
		FirebaseApp.configure()
		#endif
	}

	var body: some Scene {
		WindowGroup {
			RootView()
				.environment(appState)
				.environment(account)
				.onAppear { account.connect(to: appState) }
				// Re-plan reminders when the app is closed (skips ones already done today)
				.onChange(of: scenePhase) { _, phase in
					if phase == .background { Reminders.refresh(for: appState) }
				}
		}
	}
}
