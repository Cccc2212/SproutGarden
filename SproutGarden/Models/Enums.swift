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

enum Feel: CaseIterable {
	case calm, happy, energised, okay, tired, notSure
}

enum Helped: CaseIterable {
	case yes, aLittle, notReally, notSure
}

enum Again: CaseIterable {
	case yes, maybe, no
}
