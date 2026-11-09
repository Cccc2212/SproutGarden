import Foundation


struct Challenge: Identifiable {
	var id: UUID = UUID()
	var userId: UUID?   // nil = built-in
	var tree: TreeKind
	var level: Level
	var title: String
	var minutes: Int
	var why: String
	var steps: [String]
	var isCustom: Bool = false
	var isRemoved: Bool = false
}
