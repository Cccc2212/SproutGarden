import Foundation


struct CheckIn: Identifiable, Codable {
	var id: UUID = UUID()
	var userId: UUID
	var date: Date
	var mood: Mood
	var factors: [Factor]
}
