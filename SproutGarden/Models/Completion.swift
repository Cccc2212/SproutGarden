import Foundation


struct Completion: Identifiable {
	var id: UUID = UUID()
	var challengeId: UUID
	var userId: UUID
	var date: Date
	var manual: Bool = false
}
