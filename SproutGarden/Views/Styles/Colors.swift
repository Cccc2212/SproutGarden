import SwiftUI

// Sprout colour palette, taken from the prototype.
// Usage: .foregroundStyle(Color.sproutGreen)
extension Color {
    static let sproutCream = Color(sproutHex: 0xF7F2E6)      // app background
    static let sproutCard = Color(sproutHex: 0xFFFCF5)       // cards and round buttons
    static let sproutBorder = Color(sproutHex: 0xE7DFCC)
    static let sproutInk = Color(sproutHex: 0x3A3A2C)        // main text
    static let sproutMuted = Color(sproutHex: 0x55533F)      // secondary text
    static let sproutGreen = Color(sproutHex: 0x5E7E42)      // buttons
    static let sproutGreenDark = Color(sproutHex: 0x2F4523)  // headings, selected text
    static let sproutGreenSoft = Color(sproutHex: 0xDDE8CA)  // selected tab, secondary buttons
    static let sproutChip = Color(sproutHex: 0xEEF3E2)
    static let sproutBarTrack = Color(sproutHex: 0xE6E4D6)
    static let sproutBarFill = Color(sproutHex: 0x7FA45C)

    init(sproutHex hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}
