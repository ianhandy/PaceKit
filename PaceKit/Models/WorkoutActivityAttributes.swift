import ActivityKit
import Foundation

struct WorkoutActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var elapsedTime: TimeInterval
        var calories: Double
        var heartRate: Double
        var workoutTypeName: String
        var workoutTypeIcon: String
    }

    var workoutType: String
    var startDate: Date
}
