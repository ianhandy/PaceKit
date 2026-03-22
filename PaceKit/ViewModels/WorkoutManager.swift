import Foundation
import Combine
import SwiftUI

@MainActor
class WorkoutManager: ObservableObject {
    @Published var activeWorkout: Workout?
    @Published var isWorkoutActive = false
    @Published var elapsedTime: TimeInterval = 0
    @Published var currentHeartRate: Double = 0
    @Published var currentCalories: Double = 0
    @Published var workoutHistory: [Workout] = []

    private var timer: Timer?
    private var startTime: Date?

    private let storageKey = "pacekit_workout_history"

    init() {
        loadHistory()
    }

    func startWorkout(type: WorkoutType) {
        let workout = Workout(type: type)
        activeWorkout = workout
        isWorkoutActive = true
        elapsedTime = 0
        currentCalories = 0
        currentHeartRate = 0
        startTime = Date()

        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self = self, let start = self.startTime else { return }
                self.elapsedTime = Date().timeIntervalSince(start)
                self.currentCalories = (self.elapsedTime / 60.0) * (self.activeWorkout?.type.caloriesPerMinute ?? 7.0)
                self.activeWorkout?.duration = self.elapsedTime
                self.activeWorkout?.calories = self.currentCalories

                // Simulate HR for demo (replaced by real BT/HealthKit in production)
                if self.currentHeartRate == 0 {
                    self.currentHeartRate = Double.random(in: 85...100)
                } else {
                    let delta = Double.random(in: -3...3)
                    let target = self.targetHR(for: self.activeWorkout?.type ?? .other, elapsed: self.elapsedTime)
                    self.currentHeartRate += (target - self.currentHeartRate) * 0.05 + delta
                    self.currentHeartRate = max(60, min(200, self.currentHeartRate))
                }

                if Int(self.elapsedTime) % 5 == 0 {
                    let sample = HeartRateSample(bpm: self.currentHeartRate)
                    self.activeWorkout?.heartRateSamples.append(sample)
                }
            }
        }
    }

    func stopWorkout() -> Workout? {
        timer?.invalidate()
        timer = nil
        isWorkoutActive = false

        guard var workout = activeWorkout else { return nil }
        workout.endDate = Date()
        workout.duration = elapsedTime
        workout.calories = currentCalories

        if !workout.heartRateSamples.isEmpty {
            let bpms = workout.heartRateSamples.map(\.bpm)
            workout.averageHeartRate = bpms.reduce(0, +) / Double(bpms.count)
            workout.maxHeartRate = bpms.max()
        }

        workoutHistory.insert(workout, at: 0)
        saveHistory()
        activeWorkout = nil
        return workout
    }

    func discardWorkout() {
        timer?.invalidate()
        timer = nil
        isWorkoutActive = false
        activeWorkout = nil
        elapsedTime = 0
        currentCalories = 0
        currentHeartRate = 0
    }

    private func targetHR(for type: WorkoutType, elapsed: TimeInterval) -> Double {
        let warmupFactor = min(elapsed / 300.0, 1.0) // 5 min warmup
        switch type {
        case .run: return 140 + warmupFactor * 25
        case .walk: return 100 + warmupFactor * 15
        case .cycle: return 130 + warmupFactor * 25
        case .hiit: return 150 + warmupFactor * 30
        case .strength: return 120 + warmupFactor * 20
        case .yoga: return 85 + warmupFactor * 10
        case .swim: return 135 + warmupFactor * 25
        case .other: return 120 + warmupFactor * 20
        }
    }

    // MARK: - Persistence

    private func saveHistory() {
        if let data = try? JSONEncoder().encode(workoutHistory) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private func loadHistory() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let history = try? JSONDecoder().decode([Workout].self, from: data) else { return }
        workoutHistory = history
    }

    // MARK: - Stats

    var thisWeekWorkouts: [Workout] {
        let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date())!
        return workoutHistory.filter { $0.startDate >= weekAgo }
    }

    var thisWeekCalories: Double {
        thisWeekWorkouts.reduce(0) { $0 + $1.calories }
    }

    var thisWeekDuration: TimeInterval {
        thisWeekWorkouts.reduce(0) { $0 + $1.duration }
    }

    var streak: Int {
        let calendar = Calendar.current
        var currentDate = calendar.startOfDay(for: Date())
        var streakCount = 0

        while true {
            let hasWorkout = workoutHistory.contains { calendar.isDate($0.startDate, inSameDayAs: currentDate) }
            if hasWorkout {
                streakCount += 1
                currentDate = calendar.date(byAdding: .day, value: -1, to: currentDate)!
            } else {
                break
            }
        }
        return streakCount
    }
}
