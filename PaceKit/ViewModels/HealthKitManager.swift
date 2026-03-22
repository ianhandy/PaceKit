import Foundation
import HealthKit
import Combine

@MainActor
class HealthKitManager: ObservableObject {
    private let healthStore = HKHealthStore()

    @Published var isAuthorized = false
    @Published var todayCalories: Double = 0
    @Published var todaySteps: Double = 0
    @Published var weeklyWorkouts: [HKWorkout] = []

    var isHealthDataAvailable: Bool {
        HKHealthStore.isHealthDataAvailable()
    }

    func requestAuthorization() async {
        guard isHealthDataAvailable else { return }

        let readTypes: Set<HKObjectType> = [
            HKObjectType.workoutType(),
            HKQuantityType(.heartRate),
            HKQuantityType(.activeEnergyBurned),
            HKQuantityType(.stepCount),
            HKQuantityType(.distanceWalkingRunning),
            HKQuantityType(.distanceCycling),
        ]

        let writeTypes: Set<HKSampleType> = [
            HKObjectType.workoutType(),
            HKQuantityType(.heartRate),
            HKQuantityType(.activeEnergyBurned),
        ]

        do {
            try await healthStore.requestAuthorization(toShare: writeTypes, read: readTypes)
            isAuthorized = true
            await fetchTodayStats()
        } catch {
            print("HealthKit authorization failed: \(error)")
        }
    }

    func fetchTodayStats() async {
        await fetchTodayCalories()
        await fetchTodaySteps()
        await fetchWeeklyWorkouts()
    }

    private func fetchTodayCalories() async {
        let calorieType = HKQuantityType(.activeEnergyBurned)
        let startOfDay = Calendar.current.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: Date(), options: .strictStartDate)

        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            let query = HKStatisticsQuery(quantityType: calorieType, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, result, _ in
                Task { @MainActor in
                    self.todayCalories = result?.sumQuantity()?.doubleValue(for: HKUnit.kilocalorie()) ?? 0
                    continuation.resume()
                }
            }
            healthStore.execute(query)
        }
    }

    private func fetchTodaySteps() async {
        let stepType = HKQuantityType(.stepCount)
        let startOfDay = Calendar.current.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: Date(), options: .strictStartDate)

        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            let query = HKStatisticsQuery(quantityType: stepType, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, result, _ in
                Task { @MainActor in
                    self.todaySteps = result?.sumQuantity()?.doubleValue(for: HKUnit.count()) ?? 0
                    continuation.resume()
                }
            }
            healthStore.execute(query)
        }
    }

    private func fetchWeeklyWorkouts() async {
        let calendar = Calendar.current
        let startOfWeek = calendar.date(byAdding: .day, value: -7, to: Date())!
        let predicate = HKQuery.predicateForSamples(withStart: startOfWeek, end: Date(), options: .strictStartDate)
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)

        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            let query = HKSampleQuery(sampleType: HKObjectType.workoutType(), predicate: predicate, limit: 50, sortDescriptors: [sortDescriptor]) { _, samples, _ in
                Task { @MainActor in
                    self.weeklyWorkouts = (samples as? [HKWorkout]) ?? []
                    continuation.resume()
                }
            }
            healthStore.execute(query)
        }
    }

    func saveWorkout(_ workout: Workout) async {
        guard isAuthorized, let endDate = workout.endDate else { return }

        let hkWorkout = HKWorkout(
            activityType: workout.type.hkType,
            start: workout.startDate,
            end: endDate,
            duration: workout.duration,
            totalEnergyBurned: HKQuantity(unit: .kilocalorie(), doubleValue: workout.calories),
            totalDistance: workout.distance.map { HKQuantity(unit: .meter(), doubleValue: $0) },
            metadata: nil
        )

        do {
            try await healthStore.save(hkWorkout)
            await fetchTodayStats()
        } catch {
            print("Failed to save workout: \(error)")
        }
    }
}
