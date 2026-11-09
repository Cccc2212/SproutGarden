import Foundation


struct User: Identifiable, Codable {
	var id: UUID = UUID()
	var name: String
	var buddyKind: BuddyKind
	var colour: String
}
