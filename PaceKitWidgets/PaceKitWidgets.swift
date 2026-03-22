import WidgetKit
import SwiftUI
import ActivityKit

@main
struct PaceKitWidgets: WidgetBundle {
    var body: some Widget {
        WorkoutLiveActivity()
    }
}

struct WorkoutLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: WorkoutActivityAttributes.self) { context in
            // Lock screen Live Activity
            HStack(spacing: 16) {
                // Left: workout type
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Image(systemName: context.state.workoutTypeIcon)
                            .font(.caption)
                        Text(context.state.workoutTypeName)
                            .font(.caption.weight(.semibold))
                    }
                    .foregroundStyle(Color(red: 0xE5/255, green: 0x59/255, blue: 0x1C/255))

                    Text(formatTime(context.state.elapsedTime))
                        .font(.title2.weight(.bold).monospacedDigit())
                        .foregroundStyle(.white)
                }

                Spacer()

                // Right: metrics
                HStack(spacing: 20) {
                    VStack(spacing: 2) {
                        Image(systemName: "heart.fill")
                            .font(.caption2)
                            .foregroundStyle(.red)
                        Text(String(format: "%.0f", context.state.heartRate))
                            .font(.subheadline.weight(.bold).monospacedDigit())
                            .foregroundStyle(.white)
                        Text("BPM")
                            .font(.system(size: 8))
                            .foregroundStyle(.gray)
                    }

                    VStack(spacing: 2) {
                        Image(systemName: "flame.fill")
                            .font(.caption2)
                            .foregroundStyle(.orange)
                        Text(String(format: "%.0f", context.state.calories))
                            .font(.subheadline.weight(.bold).monospacedDigit())
                            .foregroundStyle(.white)
                        Text("KCAL")
                            .font(.system(size: 8))
                            .foregroundStyle(.gray)
                    }
                }
            }
            .padding(16)
            .background(Color(red: 0x1A/255, green: 0x0D/255, blue: 0x00/255))

        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    VStack(alignment: .leading, spacing: 2) {
                        Image(systemName: context.state.workoutTypeIcon)
                            .foregroundStyle(Color(red: 0xE5/255, green: 0x59/255, blue: 0x1C/255))
                        Text(context.state.workoutTypeName)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
                DynamicIslandExpandedRegion(.center) {
                    Text(formatTime(context.state.elapsedTime))
                        .font(.title3.weight(.bold).monospacedDigit())
                        .foregroundStyle(.white)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    VStack(alignment: .trailing, spacing: 4) {
                        HStack(spacing: 3) {
                            Image(systemName: "heart.fill")
                                .font(.caption2)
                                .foregroundStyle(.red)
                            Text(String(format: "%.0f", context.state.heartRate))
                                .font(.caption.weight(.bold).monospacedDigit())
                        }
                        HStack(spacing: 3) {
                            Image(systemName: "flame.fill")
                                .font(.caption2)
                                .foregroundStyle(.orange)
                            Text(String(format: "%.0f", context.state.calories))
                                .font(.caption.weight(.bold).monospacedDigit())
                        }
                    }
                }
            } compactLeading: {
                Image(systemName: context.state.workoutTypeIcon)
                    .foregroundStyle(Color(red: 0xE5/255, green: 0x59/255, blue: 0x1C/255))
            } compactTrailing: {
                Text(formatTime(context.state.elapsedTime))
                    .font(.caption.weight(.bold).monospacedDigit())
            } minimal: {
                Image(systemName: "figure.run")
                    .foregroundStyle(Color(red: 0xE5/255, green: 0x59/255, blue: 0x1C/255))
            }
        }
    }

    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = (Int(time) % 3600) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
