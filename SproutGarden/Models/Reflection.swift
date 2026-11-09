import Foundation

struct Reflection: Identifiable, Codable {
	var id: UUID = UUID()
	var challengeId: UUID?
	var userId: UUID
	var date: Date
	var feel: Feel
	var helped: Helped
	var again: Again
	var note: String = ""
}
