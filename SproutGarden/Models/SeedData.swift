import Foundation

// Built-in content. Fixed UUIDs so saved data (completions, habits)
// still points at the right challenge after the app restarts.

struct SeedData {

	static let guides: [Guide] = [
		Guide(id: UUID(uuidString: "C8F3CB9E-24FE-4B7D-A0B2-C1003AC97F95")!, tree: .physical, title: "Why moving helps your study"),
		Guide(id: UUID(uuidString: "8B2C5CD1-9BF7-4F49-99DB-FABD7BE47B9B")!, tree: .mental, title: "Why short pauses help"),
		Guide(id: UUID(uuidString: "E1AE1B49-7A31-4DC7-AF3B-EE6B2A683856")!, tree: .social, title: "Why connection matters"),
	]

	static let challenges: [Challenge] = [
		Challenge(
			id: UUID(uuidString: "06FD0947-FA5B-4059-B37C-AB21510447C0")!,
			userId: nil,
			tree: .physical,
			level: .easy,
			title: "Drink a glass of water",
			minutes: 1,
			why: "Small sips through the day can help you stay alert in class.",
			steps: ["Fill a glass or bottle now.", "Drink it with your next meal.", "Refill it before you leave."]
		),
		Challenge(
			id: UUID(uuidString: "7A353D18-F4F4-499D-BCE8-1F9778A41EA6")!,
			userId: nil,
			tree: .physical,
			level: .medium,
			title: "Stretch after class",
			minutes: 2,
			why: "Sitting for a long time can make your shoulders and back feel tight.",
			steps: ["Roll your shoulders back five times.", "Reach your arms up and hold for ten seconds.", "Gently turn your head side to side. Stop if anything hurts."]
		),
		Challenge(
			id: UUID(uuidString: "EACA14A6-40EB-4D90-AF8A-D833322605A9")!,
			userId: nil,
			tree: .physical,
			level: .biggerStep,
			title: "10-minute campus walk",
			minutes: 10,
			why: "A short walk away from your desk can help you reset before studying again.",
			steps: ["Leave your laptop behind.", "Walk somewhere green on campus at an easy pace.", "Notice three things you can see, hear and smell."]
		),
		Challenge(
			id: UUID(uuidString: "6664BE8B-5F98-41F7-A995-C881B1705E62")!,
			userId: nil,
			tree: .mental,
			level: .easy,
			title: "3-minute breathing reset",
			minutes: 3,
			why: "Slowing your breathing may help you feel calmer and less tense.",
			steps: ["Sit comfortably and drop your shoulders.", "Breathe in slowly for a count of 3, then out for a count of 3.", "If it feels okay, make the out-breath a little longer. Keep going until the timer ends."]
		),
		Challenge(
			id: UUID(uuidString: "E662C46B-6622-4D0E-8B34-5FD2E1A773EF")!,
			userId: nil,
			tree: .mental,
			level: .medium,
			title: "20-20-20 eye break",
			minutes: 1,
			why: "A short screen break gives your eyes and mind a pause.",
			steps: ["Every 20 minutes of screen time, pause.", "Look at something about 6 metres away.", "Count slowly to 20, then carry on."]
		),
		Challenge(
			id: UUID(uuidString: "09FA16EE-056B-41C2-9AD1-6872A8D72CEA")!,
			userId: nil,
			tree: .mental,
			level: .biggerStep,
			title: "Phone-free wind-down",
			minutes: 30,
			why: "A calmer last half hour can make it easier to settle before sleep.",
			steps: ["Put your phone on charge across the room.", "Read, stretch or tidy for a few minutes.", "Lights off when you start to feel sleepy."]
		),
		Challenge(
			id: UUID(uuidString: "3CDEAC4F-748D-4359-A5B4-4A37596BD651")!,
			userId: nil,
			tree: .social,
			level: .easy,
			title: "Message a friend you miss",
			minutes: 2,
			why: "A quick hello helps keep friendships going, even in busy weeks.",
			steps: ["Pick one person you haven’t talked to in a while.", "Send a short message or a photo that reminded you of them.", "No need to plan anything big."]
		),
		Challenge(
			id: UUID(uuidString: "CA67CA03-77E8-4EB7-8622-7B4EF602DAA1")!,
			userId: nil,
			tree: .social,
			level: .medium,
			title: "Invite someone for a coffee or walk",
			minutes: 15,
			why: "Doing something together, even briefly, can feel more connecting than scrolling.",
			steps: ["Ask a classmate or friend if they’re free for 15 minutes.", "Grab a coffee or walk a loop of campus.", "Keep it short and easy."]
		),
		Challenge(
			id: UUID(uuidString: "E9B2C8ED-A676-4AC7-9F60-3B4D8E86F85C")!,
			userId: nil,
			tree: .social,
			level: .biggerStep,
			title: "Start a chat with someone new",
			minutes: 5,
			why: "Small conversations can help you feel more at home on campus.",
			steps: ["Sit next to someone you haven’t met.", "Ask what they thought of the last lecture.", "That’s it. One question counts."]
		),
	]

	// Which challenge each check-in factor suggests
	static let challengeForFactor: [Factor: UUID] = [
		.study: UUID(uuidString: "6664BE8B-5F98-41F7-A995-C881B1705E62")!,
		.deadlines: UUID(uuidString: "6664BE8B-5F98-41F7-A995-C881B1705E62")!,
		.workShifts: UUID(uuidString: "7A353D18-F4F4-499D-BCE8-1F9778A41EA6")!,
		.sleep: UUID(uuidString: "09FA16EE-056B-41C2-9AD1-6872A8D72CEA")!,
		.friends: UUID(uuidString: "3CDEAC4F-748D-4359-A5B4-4A37596BD651")!,
		.health: UUID(uuidString: "06FD0947-FA5B-4059-B37C-AB21510447C0")!,
		.money: UUID(uuidString: "EACA14A6-40EB-4D90-AF8A-D833322605A9")!,
		.somethingElse: UUID(uuidString: "6664BE8B-5F98-41F7-A995-C881B1705E62")!,
	]
}
