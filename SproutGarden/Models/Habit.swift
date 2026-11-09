import Foundation


struct Habit: Identifiable, Codable {
	var id: UUID = UUID()
	var challengeId: UUID
	var userId: UUID
	var plan: HabitPlan
	var days: [String]
}
