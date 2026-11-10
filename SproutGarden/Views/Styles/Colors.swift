import SwiftUI
import UIKit

// Sprout colour palette, taken from the prototype.
// Each colour has a light and a dark version, so the app follows Dark Mode.
// Usage: .foregroundStyle(Color.sproutGreen)
extension Color {
    static let sproutCream = Color(light: 0xF7F2E6, dark: 0x1B1E17)      // app background
    static let sproutCard = Color(light: 0xFFFCF5, dark: 0x262A21)       // cards and round buttons
    static let sproutBorder = Color(light: 0xE7DFCC, dark: 0x3A3F33)
    static let sproutInk = Color(light: 0x3A3A2C, dark: 0xECEBE1)        // main text
    static let sproutMuted = Color(light: 0x55533F, dark: 0xA9A893)      // secondary text
    static let sproutGreen = Color(light: 0x5E7E42, dark: 0x6F9A4C)      // buttons
    static let sproutGreenDark = Color(light: 0x2F4523, dark: 0xBFDBA2)  // headings, selected text
    static let sproutGreenSoft = Color(light: 0xDDE8CA, dark: 0x33402A)  // selected tab, secondary buttons
    static let sproutChip = Color(light: 0xEEF3E2, dark: 0x2E3527)
    static let sproutBarTrack = Color(light: 0xE6E4D6, dark: 0x3A3E33)
    static let sproutBarFill = Color(light: 0x7FA45C, dark: 0x8DB868)

    /// A fixed colour (same in light and dark).
    init(sproutHex hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }

    /// A colour that switches between a light and a dark version automatically.
    init(light: UInt32, dark: UInt32) {
        self.init(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(
                red: CGFloat((hex >> 16) & 0xFF) / 255,
                green: CGFloat((hex >> 8) & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255,
                alpha: 1
            )
        })
    }
}
