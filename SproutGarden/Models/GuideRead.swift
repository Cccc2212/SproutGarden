import Foundation


struct GuideRead: Identifiable {
	var id: UUID = UUID()
	var guideId: UUID
	var userId: UUID
	var readAt: Date
}
