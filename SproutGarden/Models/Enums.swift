import Foundation

enum Mood: CaseIterable {
	case happy, calm, okay, stressed, tired, down
}

enum TreeKind: CaseIterable {
	case physical, mental, social
}

enum BuddyKind: CaseIterable {
	case sprout, puppy, kitty, bunny, bear, panda, cow, pigtails, glasses
}

enum Factor: CaseIterable {
	case study, deadlines, workShifts, sleep, friends, health, money, somethingElse
}

// How you felt after a challenge (Reflection)
enum Feel: CaseIterable {
	case calm, happy, energised, okay, tired, notSure
}

enum Helped: CaseIterable {
	case yes, aLittle, notReally, notSure
}

enum Again: CaseIterable {
	case yes, maybe, no
}

// Challenge difficulty (Easy, Medium, Bigger step)
enum Level: CaseIterable {
	case easy, medium, biggerStep
}

// Habit options on the Done screen
enum HabitPlan: CaseIterable {
	case tomorrow, twice, custom, none
}
