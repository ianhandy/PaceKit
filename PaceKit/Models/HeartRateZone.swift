import SwiftUI

enum HeartRateZone: Int, CaseIterable {
    case rest = 0
    case warmUp = 1
    case fatBurn = 2
    case cardio = 3
    case peak = 4
    case max = 5

    var name: String {
        switch self {
        case .rest: return "Rest"
        case .warmUp: return "Warm Up"
        case .fatBurn: return "Fat Burn"
        case .cardio: return "Cardio"
        case .peak: return "Peak"
        case .max: return "Max"
        }
    }

    var color: Color {
        switch self {
        case .rest: return Color.paceGold.opacity(0.4)
        case .warmUp: return Color.paceGold
        case .fatBurn: return Color.paceAmber
        case .cardio: return Color.paceBurntOrange
        case .peak: return Color.red
        case .max: return Color.red.opacity(0.8)
        }
    }

    static func zone(for bpm: Double, maxHR: Double = 190) -> HeartRateZone {
        let percentage = bpm / maxHR
        switch percentage {
        case ..<0.5: return .rest
        case 0.5..<0.6: return .warmUp
        case 0.6..<0.7: return .fatBurn
        case 0.7..<0.8: return .cardio
        case 0.8..<0.9: return .peak
        default: return .max
        }
    }
}
