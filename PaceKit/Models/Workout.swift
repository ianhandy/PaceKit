import Foundation

struct Workout: Identifiable, Codable {
    let id: UUID
    let type: WorkoutType
    let startDate: Date
    var endDate: Date?
    var duration: TimeInterval
    var calories: Double
    var heartRateSamples: [HeartRateSample]
    var averageHeartRate: Double?
    var maxHeartRate: Double?
    var distance: Double?

    init(
        id: UUID = UUID(),
        type: WorkoutType,
        startDate: Date = Date(),
        endDate: Date? = nil,
        duration: TimeInterval = 0,
        calories: Double = 0,
        heartRateSamples: [HeartRateSample] = [],
        averageHeartRate: Double? = nil,
        maxHeartRate: Double? = nil,
        distance: Double? = nil
    ) {
        self.id = id
        self.type = type
        self.startDate = startDate
        self.endDate = endDate
        self.duration = duration
        self.calories = calories
        self.heartRateSamples = heartRateSamples
        self.averageHeartRate = averageHeartRate
        self.maxHeartRate = maxHeartRate
        self.distance = distance
    }

    var formattedDuration: String {
        let hours = Int(duration) / 3600
        let minutes = (Int(duration) % 3600) / 60
        let seconds = Int(duration) % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        }
        return String(format: "%02d:%02d", minutes, seconds)
    }

    var formattedCalories: String {
        String(format: "%.0f", calories)
    }
}

struct HeartRateSample: Identifiable, Codable {
    let id: UUID
    let timestamp: Date
    let bpm: Double

    init(id: UUID = UUID(), timestamp: Date = Date(), bpm: Double) {
        self.id = id
        self.timestamp = timestamp
        self.bpm = bpm
    }
}
