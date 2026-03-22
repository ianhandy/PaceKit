import SwiftUI

struct WorkoutDetailView: View {
    let workout: Workout

    var body: some View {
        ZStack {
            Color.paceDarkBg.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    headerSection

                    // Stats grid
                    statsGrid

                    // Heart rate chart
                    if !workout.heartRateSamples.isEmpty {
                        heartRateSection
                    }

                    // Zone distribution
                    if !workout.heartRateSamples.isEmpty {
                        zoneDistribution
                    }
                }
                .padding()
            }
        }
        .navigationTitle(workout.type.rawValue)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(spacing: 12) {
            Image(systemName: workout.type.icon)
                .font(.system(size: 48))
                .foregroundStyle(.paceBurntOrange)
                .padding(20)
                .background(
                    Circle()
                        .fill(Color.paceBurntOrange.opacity(0.12))
                )

            Text(workout.formattedDuration)
                .font(.system(size: 44, weight: .thin, design: .monospaced))
                .foregroundStyle(.white)

            Text(formatDate(workout.startDate))
                .font(.subheadline)
                .foregroundStyle(.paceSubtle)
        }
        .padding(.vertical, 8)
    }

    // MARK: - Stats Grid

    private var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            detailStat(title: "Calories", value: workout.formattedCalories, unit: "kcal", icon: "flame.fill")

            if let avgHR = workout.averageHeartRate {
                detailStat(title: "Avg HR", value: String(format: "%.0f", avgHR), unit: "bpm", icon: "heart.fill")
            }

            if let maxHR = workout.maxHeartRate {
                detailStat(title: "Max HR", value: String(format: "%.0f", maxHR), unit: "bpm", icon: "heart.fill")
            }

            detailStat(title: "Duration", value: workout.formattedDuration, unit: "", icon: "clock.fill")
        }
    }

    private func detailStat(title: String, value: String, unit: String, icon: String) -> some View {
        VStack(spacing: 8) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption2)
                    .foregroundStyle(.paceGold)
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.paceSubtle)
            }

            HStack(alignment: .lastTextBaseline, spacing: 2) {
                Text(value)
                    .font(.title2.weight(.bold).monospacedDigit())
                    .foregroundStyle(.white)
                if !unit.isEmpty {
                    Text(unit)
                        .font(.caption2)
                        .foregroundStyle(.paceSubtle)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.paceCardBg)
        )
    }

    // MARK: - Heart Rate Chart

    private var heartRateSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Heart Rate")
                .font(.headline)
                .foregroundStyle(.paceGold)

            HStack(alignment: .bottom, spacing: 1) {
                ForEach(workout.heartRateSamples) { sample in
                    let zone = HeartRateZone.zone(for: sample.bpm)
                    RoundedRectangle(cornerRadius: 1.5)
                        .fill(zone.color)
                        .frame(height: max(4, CGFloat(sample.bpm - 50) * 0.8))
                }
            }
            .frame(height: 80)
            .frame(maxWidth: .infinity)
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.paceCardBg)
            )
        }
    }

    // MARK: - Zone Distribution

    private var zoneDistribution: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("HR Zones")
                .font(.headline)
                .foregroundStyle(.paceGold)

            let zoneCounts = Dictionary(grouping: workout.heartRateSamples) {
                HeartRateZone.zone(for: $0.bpm)
            }
            let total = Double(workout.heartRateSamples.count)

            VStack(spacing: 8) {
                ForEach(HeartRateZone.allCases, id: \.rawValue) { zone in
                    let count = Double(zoneCounts[zone]?.count ?? 0)
                    let pct = total > 0 ? count / total : 0

                    HStack(spacing: 10) {
                        Text(zone.name)
                            .font(.caption)
                            .foregroundStyle(.white)
                            .frame(width: 60, alignment: .leading)

                        GeometryReader { geo in
                            RoundedRectangle(cornerRadius: 4)
                                .fill(zone.color)
                                .frame(width: geo.size.width * pct)
                        }
                        .frame(height: 12)

                        Text(String(format: "%.0f%%", pct * 100))
                            .font(.caption2.monospacedDigit())
                            .foregroundStyle(.paceSubtle)
                            .frame(width: 36, alignment: .trailing)
                    }
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.paceCardBg)
            )
        }
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMM d 'at' h:mm a"
        return formatter.string(from: date)
    }
}
