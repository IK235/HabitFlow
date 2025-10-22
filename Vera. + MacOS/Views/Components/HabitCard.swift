import SwiftUI

struct HabitCard: View {
    let habit: Habit
    let onToggle: () -> Void

    var body: some View {
        NotionCard {
            HStack(spacing: LayoutConstants.spacingM) {
                // Icon
                ZStack {
                    Circle()
                        .fill(Color(hex: habit.color).opacity(0.2))
                        .frame(width: 44, height: 44)

                    Image(systemName: habit.iconName)
                        .font(.title3)
                        .foregroundColor(Color(hex: habit.color))
                }

                // Habit info
                VStack(alignment: .leading, spacing: 4) {
                    Text(habit.name)
                        .font(.body)
                        .fontWeight(.semibold)
                        .foregroundColor(.textPrimary)

                    Text(habit.category.rawValue)
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                }

                Spacer()

                // Complete button
                Button(action: {
                    HapticManager.shared.habitCompleted()
                    onToggle()
                }) {
                    Image(systemName: habit.isCompletedToday ? "checkmark.circle.fill" : "circle")
                        .font(.title2)
                        .foregroundColor(habit.isCompletedToday ? .secondary : .textTertiary)
                }
                .buttonStyle(PlainButtonStyle())
            }
            .padding(LayoutConstants.spacingS)
        }
    }
}
