import Foundation

enum Mood: String, CaseIterable, Codable {
	case happy, calm, okay, stressed, tired, down
}

enum TreeKind: String, CaseIterable, Codable {
	case physical, mental, social
}

enum BuddyKind: String, CaseIterable, Codable {
	case sprout, puppy, kitty, bunny, bear, panda, cow, pigtails, glasses
}

enum Factor: String, CaseIterable, Codable {
	case study, deadlines, workShifts, sleep, friends, health, money, somethingElse
}

// How you felt after a challenge (Reflection)
enum Feel: String, CaseIterable, Codable {
	case calm, happy, energised, okay, tired, notSure
}

enum Helped: String, CaseIterable, Codable {
	case yes, aLittle, notReally, notSure
}

enum Again: String, CaseIterable, Codable {
	case yes, maybe, no
}

// Challenge difficulty (Easy, Medium, Bigger step)
enum Level: String, CaseIterable, Codable {
	case easy, medium, biggerStep
}

// Habit options on the Done screen
enum HabitPlan: String, CaseIterable, Codable {
	case tomorrow, twice, custom, none
}
