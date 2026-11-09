import Foundation


struct Completion: Identifiable, Codable {
	var id: UUID = UUID()
	var challengeId: UUID
	var userId: UUID
	var date: Date
	var manual: Bool = false
}
