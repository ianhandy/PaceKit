import SwiftUI

struct HistoryView: View {
    @EnvironmentObject var workoutManager: WorkoutManager

    var body: some View {
        NavigationStack {
            ZStack {
                Color.paceDarkBg.ignoresSafeArea()

                if workoutManager.workoutHistory.isEmpty {
                    emptyState
                } else {
                    ScrollView {
                        VStack(spacing: 16) {
                            // Weekly summary
                            weeklySummary
                                .padding(.horizontal)

                            // Workout list grouped by date
                            workoutList
                                .padding(.horizontal)
                        }
                        .padding(.top, 8)
                    }
                }
            }
            .navigationTitle("History")
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "clock.badge.questionmark")
                .font(.system(size: 50))
                .foregroundStyle(.paceSubtle)
            Text("No workout history")
                .font(.headline)
                .foregroundStyle(.paceSubtle)
            Text("Complete a workout to see it here")
                .font(.subheadline)
                .foregroundStyle(.paceSubtle.opacity(0.6))
        }
    }

    // MARK: - Weekly Summary

    private var weeklySummary: some View {
        VStack(spacing: 16) {
            HStack {
                Text("This Week")
                    .font(.headline)
                    .foregroundStyle(.paceGold)
                Spacer()
            }

            HStack(spacing: 16) {
                summaryItem(
                    value: "\(workoutManager.thisWeekWorkouts.count)",
                    label: "Workouts",
                    icon: "figure.run"
                )
                summaryItem(
                    value: String(format: "%.0f", workoutManager.thisWeekCalories),
                    label: "Calories",
                    icon: "flame.fill"
                )
                summaryItem(
                    value: formatDuration(workoutManager.thisWeekDuration),
                    label: "Time",
                    icon: "clock.fill"
                )
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.paceCardBg)
                .strokeBorder(Color.paceGold.opacity(0.15), lineWidth: 1)
        )
    }

    private func summaryItem(value: String, label: String, icon: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(.paceGold)
            Text(value)
                .font(.title3.weight(.bold).monospacedDigit())
                .foregroundStyle(.white)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.paceSubtle)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Workout List

    private var workoutList: some View {
        let grouped = Dictionary(grouping: workoutManager.workoutHistory) { workout in
            Calendar.current.startOfDay(for: workout.startDate)
        }
        let sortedDates = grouped.keys.sorted(by: >)

        return ForEach(sortedDates, id: \.self) { date in
            VStack(alignment: .leading, spacing: 8) {
                Text(formatDateHeader(date))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.paceSubtle)
                    .padding(.top, 8)

                ForEach(grouped[date] ?? []) { workout in
                    NavigationLink {
                        WorkoutDetailView(workout: workout)
                    } label: {
                        WorkoutRow(workout: workout)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - Helpers

    private func formatDuration(_ duration: TimeInterval) -> String {
        let hours = Int(duration) / 3600
        let minutes = (Int(duration) % 3600) / 60
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        }
        return "\(minutes)m"
    }

    private func formatDateHeader(_ date: Date) -> String {
        if Calendar.current.isDateInToday(date) { return "Today" }
        if Calendar.current.isDateInYesterday(date) { return "Yesterday" }
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMM d"
        return formatter.string(from: date)
    }
}
