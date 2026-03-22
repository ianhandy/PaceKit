import SwiftUI

struct ActiveWorkoutView: View {
    @EnvironmentObject var workoutManager: WorkoutManager
    @EnvironmentObject var healthKitManager: HealthKitManager
    @State private var showStopConfirm = false
    @State private var pulseAnimation = false

    var body: some View {
        ZStack {
            // Animated gradient background
            backgroundGradient

            VStack(spacing: 0) {
                // Workout type header
                workoutHeader
                    .padding(.top, 60)

                Spacer()

                // Main timer display
                timerDisplay

                Spacer()

                // Metrics grid
                metricsGrid
                    .padding(.horizontal, 20)

                // Heart rate chart
                heartRateBar
                    .padding(.horizontal, 20)
                    .padding(.top, 20)

                Spacer()

                // Controls
                controlButtons
                    .padding(.bottom, 50)
            }
        }
        .ignoresSafeArea()
        .confirmationDialog("End Workout?", isPresented: $showStopConfirm) {
            Button("Save Workout", role: .destructive) {
                if let workout = workoutManager.stopWorkout() {
                    Task {
                        await healthKitManager.saveWorkout(workout)
                    }
                }
            }
            Button("Discard", role: .destructive) {
                workoutManager.discardWorkout()
            }
            Button("Continue", role: .cancel) {}
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                pulseAnimation = true
            }
        }
    }

    // MARK: - Background

    private var backgroundGradient: some View {
        LinearGradient(
            colors: [
                Color.paceDarkBg,
                Color.paceDeepBg,
                Color.paceBurntOrange.opacity(0.08),
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }

    // MARK: - Header

    private var workoutHeader: some View {
        HStack(spacing: 10) {
            Image(systemName: workoutManager.activeWorkout?.type.icon ?? "figure.run")
                .font(.title2)
                .foregroundStyle(.paceBurntOrange)

            Text(workoutManager.activeWorkout?.type.rawValue ?? "Workout")
                .font(.title3.weight(.bold))
                .foregroundStyle(.white)

            Spacer()

            // Live indicator
            HStack(spacing: 5) {
                Circle()
                    .fill(.paceBurntOrange)
                    .frame(width: 8, height: 8)
                    .scaleEffect(pulseAnimation ? 1.3 : 0.7)
                Text("LIVE")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(.paceBurntOrange)
            }
        }
        .padding(.horizontal, 24)
    }

    // MARK: - Timer

    private var timerDisplay: some View {
        VStack(spacing: 8) {
            Text(formatTime(workoutManager.elapsedTime))
                .font(.system(size: 72, weight: .thin, design: .monospaced))
                .foregroundStyle(.white)
                .contentTransition(.numericText())
                .animation(.default, value: workoutManager.elapsedTime)

            Text("Duration")
                .font(.caption)
                .foregroundStyle(.paceSubtle)
        }
    }

    // MARK: - Metrics

    private var metricsGrid: some View {
        HStack(spacing: 16) {
            metricCard(
                value: String(format: "%.0f", workoutManager.currentHeartRate),
                unit: "BPM",
                icon: "heart.fill",
                color: heartRateColor
            )

            metricCard(
                value: String(format: "%.0f", workoutManager.currentCalories),
                unit: "KCAL",
                icon: "flame.fill",
                color: .paceBurntOrange
            )

            if let zone = currentZone {
                metricCard(
                    value: zone.name,
                    unit: "ZONE",
                    icon: "waveform.path.ecg",
                    color: zone.color
                )
            }
        }
    }

    private func metricCard(value: String, unit: String, icon: String, color: Color) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(color)

            Text(value)
                .font(.title2.weight(.bold).monospacedDigit())
                .foregroundStyle(.white)
                .contentTransition(.numericText())

            Text(unit)
                .font(.caption2.weight(.medium))
                .foregroundStyle(.paceSubtle)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.paceCardBg.opacity(0.7))
                .strokeBorder(color.opacity(0.2), lineWidth: 1)
        )
    }

    // MARK: - Heart Rate Bar

    private var heartRateBar: some View {
        VStack(alignment: .leading, spacing: 8) {
            let samples = workoutManager.activeWorkout?.heartRateSamples.suffix(30) ?? []
            if !samples.isEmpty {
                HStack(alignment: .bottom, spacing: 2) {
                    ForEach(Array(samples)) { sample in
                        let zone = HeartRateZone.zone(for: sample.bpm)
                        RoundedRectangle(cornerRadius: 2)
                            .fill(zone.color)
                            .frame(height: max(4, CGFloat(sample.bpm - 50) * 0.6))
                    }
                }
                .frame(height: 60)
                .frame(maxWidth: .infinity)
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.paceCardBg.opacity(0.5))
                )
            }
        }
    }

    // MARK: - Controls

    private var controlButtons: some View {
        Button {
            showStopConfirm = true
        } label: {
            Image(systemName: "stop.fill")
                .font(.title)
                .foregroundStyle(.paceDarkBg)
                .frame(width: 72, height: 72)
                .background(
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [.paceBurntOrange, .paceBurntOrange.opacity(0.8)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                )
                .shadow(color: .paceBurntOrange.opacity(0.4), radius: 12, y: 4)
        }
    }

    // MARK: - Helpers

    private var currentZone: HeartRateZone? {
        guard workoutManager.currentHeartRate > 0 else { return nil }
        return HeartRateZone.zone(for: workoutManager.currentHeartRate)
    }

    private var heartRateColor: Color {
        currentZone?.color ?? .paceGold
    }

    private func formatTime(_ time: TimeInterval) -> String {
        let hours = Int(time) / 3600
        let minutes = (Int(time) % 3600) / 60
        let seconds = Int(time) % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        }
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
