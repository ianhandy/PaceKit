import Foundation
import HealthKit

enum WorkoutType: String, CaseIterable, Identifiable, Codable {
    case run = "Run"
    case walk = "Walk"
    case cycle = "Cycle"
    case hiit = "HIIT"
    case strength = "Strength"
    case yoga = "Yoga"
    case swim = "Swim"
    case other = "Other"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .run: return "figure.run"
        case .walk: return "figure.walk"
        case .cycle: return "figure.outdoor.cycle"
        case .hiit: return "flame.fill"
        case .strength: return "dumbbell.fill"
        case .yoga: return "figure.mind.and.body"
        case .swim: return "figure.pool.swim"
        case .other: return "figure.mixed.cardio"
        }
    }

    var hkType: HKWorkoutActivityType {
        switch self {
        case .run: return .running
        case .walk: return .walking
        case .cycle: return .cycling
        case .hiit: return .highIntensityIntervalTraining
        case .strength: return .traditionalStrengthTraining
        case .yoga: return .yoga
        case .swim: return .swimming
        case .other: return .mixedCardio
        }
    }

    var caloriesPerMinute: Double {
        switch self {
        case .run: return 11.0
        case .walk: return 5.0
        case .cycle: return 9.0
        case .hiit: return 13.0
        case .strength: return 7.0
        case .yoga: return 4.0
        case .swim: return 10.0
        case .other: return 7.0
        }
    }
}
