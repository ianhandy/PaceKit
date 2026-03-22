import SwiftUI

struct WorkoutPickerView: View {
    @EnvironmentObject var workoutManager: WorkoutManager
    @EnvironmentObject var healthKitManager: HealthKitManager
    @Environment(\.dismiss) private var dismiss

    let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14),
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                Color.paceDeepBg.ignoresSafeArea()

                ScrollView {
                    LazyVGrid(columns: columns, spacing: 14) {
                        ForEach(WorkoutType.allCases) { type in
                            Button {
                                Task {
                                    await healthKitManager.requestAuthorization()
                                }
                                workoutManager.startWorkout(type: type)
                                dismiss()
                            } label: {
                                VStack(spacing: 12) {
                                    Image(systemName: type.icon)
                                        .font(.system(size: 32))
                                        .foregroundStyle(.paceBurntOrange)

                                    Text(type.rawValue)
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(.white)

                                    Text("\(Int(type.caloriesPerMinute)) cal/min")
                                        .font(.caption2)
                                        .foregroundStyle(.paceSubtle)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 24)
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(Color.paceCardBg)
                                        .strokeBorder(Color.paceBurntOrange.opacity(0.15), lineWidth: 1)
                                )
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Choose Workout")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(.paceGold)
                }
            }
        }
    }
}
