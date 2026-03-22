import SwiftUI

struct HomeView: View {
    @EnvironmentObject var workoutManager: WorkoutManager
    @EnvironmentObject var healthKitManager: HealthKitManager
    @State private var showWorkoutPicker = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Header stats
                    headerSection

                    // Quick stats row
                    statsRow

                    // Start workout button
                    startButton

                    // Recent workouts
                    recentSection
                }
                .padding(.horizontal)
                .padding(.top, 8)
            }
            .background(Color.paceDarkBg)
            .navigationTitle("PaceKit")
            .toolbarColorScheme(.dark, for: .navigationBar)
            .sheet(isPresented: $showWorkoutPicker) {
                WorkoutPickerView()
                    .presentationDetents([.medium])
                    .presentationDragIndicator(.visible)
            }
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(spacing: 8) {
            if workoutManager.streak > 0 {
                HStack(spacing: 6) {
                    Image(systemName: "flame.fill")
                        .foregroundStyle(.paceBurntOrange)
                    Text("\(workoutManager.streak)-day streak")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.paceLightGold)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(Color.paceBurntOrange.opacity(0.15))
                        .strokeBorder(Color.paceBurntOrange.opacity(0.3), lineWidth: 1)
                )
            }
        }
    }

    // MARK: - Stats Row

    private var statsRow: some View {
        HStack(spacing: 12) {
            StatCard(
                title: "Calories",
                value: String(format: "%.0f", healthKitManager.todayCalories),
                unit: "kcal",
                icon: "flame.fill",
                color: .paceBurntOrange
            )

            StatCard(
                title: "Steps",
                value: String(format: "%.0f", healthKitManager.todaySteps),
                unit: "steps",
                icon: "figure.walk",
                color: .paceGold
            )

            StatCard(
                title: "This Week",
                value: "\(workoutManager.thisWeekWorkouts.count)",
                unit: "workouts",
                icon: "calendar",
                color: .paceLightGold
            )
        }
    }

    // MARK: - Start Button

    private var startButton: some View {
        Button {
            showWorkoutPicker = true
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "play.fill")
                    .font(.title2)
                Text("Start Workout")
                    .font(.title3.weight(.bold))
            }
            .foregroundStyle(.paceDarkBg)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(
                LinearGradient(
                    colors: [.paceGold, .paceLightGold],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: .paceGold.opacity(0.3), radius: 12, y: 4)
        }
    }

    // MARK: - Recent

    private var recentSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent")
                .font(.headline)
                .foregroundStyle(.paceGold)

            if workoutManager.workoutHistory.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "figure.run")
                        .font(.system(size: 40))
                        .foregroundStyle(.paceSubtle)
                    Text("No workouts yet")
                        .font(.subheadline)
                        .foregroundStyle(.paceSubtle)
                    Text("Start your first workout to see it here")
                        .font(.caption)
                        .foregroundStyle(.paceSubtle.opacity(0.7))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 40)
            } else {
                ForEach(workoutManager.workoutHistory.prefix(5)) { workout in
                    WorkoutRow(workout: workout)
                }
            }
        }
    }
}

// MARK: - Stat Card

struct StatCard: View {
    let title: String
    let value: String
    let unit: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)

            Text(value)
                .font(.title2.weight(.bold).monospacedDigit())
                .foregroundStyle(.white)

            Text(unit)
                .font(.caption2)
                .foregroundStyle(.paceSubtle)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.paceCardBg)
                .strokeBorder(color.opacity(0.15), lineWidth: 1)
        )
    }
}

// MARK: - Workout Row

struct WorkoutRow: View {
    let workout: Workout

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: workout.type.icon)
                .font(.title2)
                .foregroundStyle(.paceBurntOrange)
                .frame(width: 44, height: 44)
                .background(
                    Circle()
                        .fill(Color.paceBurntOrange.opacity(0.12))
                )

            VStack(alignment: .leading, spacing: 3) {
                Text(workout.type.rawValue)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                Text(workout.startDate.timeAgoShort)
                    .font(.caption)
                    .foregroundStyle(.paceSubtle)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 3) {
                Text(workout.formattedDuration)
                    .font(.subheadline.weight(.medium).monospacedDigit())
                    .foregroundStyle(.paceGold)
                Text("\(workout.formattedCalories) kcal")
                    .font(.caption)
                    .foregroundStyle(.paceSubtle)
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.paceCardBg)
        )
    }
}
