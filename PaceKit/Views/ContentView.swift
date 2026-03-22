import SwiftUI

struct ContentView: View {
    @EnvironmentObject var workoutManager: WorkoutManager
    @EnvironmentObject var healthKitManager: HealthKitManager
    @State private var selectedTab = 0

    var body: some View {
        ZStack {
            Color.paceDarkBg.ignoresSafeArea()

            if workoutManager.isWorkoutActive {
                ActiveWorkoutView()
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            } else {
                TabView(selection: $selectedTab) {
                    HomeView()
                        .tag(0)
                        .tabItem {
                            Label("Home", systemImage: "flame.fill")
                        }

                    HistoryView()
                        .tag(1)
                        .tabItem {
                            Label("History", systemImage: "clock.fill")
                        }
                }
                .tint(.paceGold)
            }
        }
        .animation(.easeInOut(duration: 0.4), value: workoutManager.isWorkoutActive)
        .task {
            if healthKitManager.isHealthDataAvailable && !healthKitManager.isAuthorized {
                // Defer auth to avoid blocking the home screen on first launch
                // Auth will be triggered when user starts their first workout
            }
        }
    }
}
