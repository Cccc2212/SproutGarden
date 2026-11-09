import Foundation


struct Guide: Identifiable, Codable {
	var id: UUID = UUID()
	var tree: TreeKind
	var title: String
}
