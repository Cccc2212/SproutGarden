import Foundation


struct Guide: Identifiable {
	var id: UUID = UUID()
	var tree: TreeKind
	var title: String
}
