import SwiftUI

extension Color {
    // FunForrest palette
    static let paceDarkBg = Color(red: 0x24/255, green: 0x12/255, blue: 0x00/255)
    static let paceDeepBg = Color(red: 0x1A/255, green: 0x0D/255, blue: 0x00/255)
    static let paceGold = Color(red: 0xDD/255, green: 0xC1/255, blue: 0x65/255)
    static let paceLightGold = Color(red: 0xFF/255, green: 0xE9/255, blue: 0xA3/255)
    static let paceBurntOrange = Color(red: 0xE5/255, green: 0x59/255, blue: 0x1C/255)
    static let paceAmber = Color(red: 0xD4/255, green: 0x8B/255, blue: 0x3E/255)
    static let paceCardBg = Color(red: 0x2E/255, green: 0x1A/255, blue: 0x08/255)
    static let paceSubtle = Color(red: 0x8A/255, green: 0x72/255, blue: 0x55/255)
}

extension ShapeStyle where Self == Color {
    static var paceDarkBg: Color { Color.paceDarkBg }
    static var paceDeepBg: Color { Color.paceDeepBg }
    static var paceGold: Color { Color.paceGold }
    static var paceLightGold: Color { Color.paceLightGold }
    static var paceBurntOrange: Color { Color.paceBurntOrange }
    static var paceAmber: Color { Color.paceAmber }
    static var paceCardBg: Color { Color.paceCardBg }
    static var paceSubtle: Color { Color.paceSubtle }
}
