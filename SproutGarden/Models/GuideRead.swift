import Foundation


struct GuideRead: Identifiable, Codable {
	var id: UUID = UUID()
	var guideId: UUID
	var userId: UUID
	var readAt: Date
}
