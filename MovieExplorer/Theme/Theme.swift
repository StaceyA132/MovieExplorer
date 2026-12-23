import SwiftUI
import UIKit

/// Old movie palace: velvet red and marquee gold, on cream by day and near-black by night.
enum Theme {
    static let background = adaptive(light: 0xFBF4E6, dark: 0x140C10)
    static let card = adaptive(light: 0xFFFDF7, dark: 0x24171D)
    static let accent = adaptive(light: 0xA3152B, dark: 0xF5C04A)
    static let onAccent = adaptive(light: 0xFFFDF7, dark: 0x24110A)
    static let velvet = Color(uiColor: UIColor(hex: 0x8E1226))
    static let gold = Color(uiColor: UIColor(hex: 0xF5C04A))
    static let ink = adaptive(light: 0x2A1218, dark: 0xFBF1DF)
    static let muted = adaptive(light: 0x75585E, dark: 0xBBA3A6)

    static func title(_ style: Font.TextStyle) -> Font {
        .system(style, design: .serif, weight: .bold)
    }

    private static func adaptive(light: UInt32, dark: UInt32) -> Color {
        Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? UIColor(hex: dark) : UIColor(hex: light) })
    }
}

private extension UIColor {
    convenience init(hex: UInt32) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }
}

/// A cinema ticket: rounded corners with a bite out of each side.
struct TicketShape: Shape {
    var notch: CGFloat = 9

    func path(in rect: CGRect) -> Path {
        let body = Path(roundedRect: rect, cornerRadius: 14)
        var bites = Path()
        for x in [rect.minX, rect.maxX] {
            bites.addEllipse(in: CGRect(x: x - notch, y: rect.midY - notch, width: notch * 2, height: notch * 2))
        }
        return body.subtracting(bites)
    }
}
