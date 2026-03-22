import SwiftUI

@main
struct PaceKitApp: App {
    @StateObject private var workoutManager = WorkoutManager()
    @StateObject private var healthKitManager = HealthKitManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(workoutManager)
                .environmentObject(healthKitManager)
                .preferredColorScheme(.dark)
        }
    }
}
