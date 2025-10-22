import SwiftUI

struct TodaysHabitsSection: View {
    let habits: [Habit]
    let onHabitToggle: (Habit) -> Void
    let onHabitDelete: ((Habit) -> Void)?
    @Binding var showingAddHabit: Bool
    
    init(habits: [Habit], onHabitToggle: @escaping (Habit) -> Void, onHabitDelete: ((Habit) -> Void)? = nil, showingAddHabit: Binding<Bool>) {
        self.habits = habits
        self.onHabitToggle = onHabitToggle
        self.onHabitDelete = onHabitDelete
        self._showingAddHabit = showingAddHabit
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: LayoutConstants.spacingM) {
            HStack {
                Text("Today's Habits")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.textPrimary)
                
                Spacer()
                
                if !habits.isEmpty {
                    Text("\(habits.filter(\.isCompletedToday).count)/\(habits.count)")
                        .font(.subheadline)
                        .foregroundColor(.textSecondary)
                }
                
                Button(action: {
                    HapticManager.shared.lightTap()
                    showingAddHabit = true
                }) {
                    Image(systemName: "plus")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                        .frame(width: 28, height: 28)
                        .background(Color.surfaceSecondary)
                        .cornerRadius(8)
                }
            }
            
            if habits.isEmpty {
                EmptyHabitsView(showingAddHabit: $showingAddHabit)
            } else {
                LazyVStack(spacing: LayoutConstants.spacingS) {
                    ForEach(habits, id: \.id) { habit in
                        HabitCard(
                            habit: habit,
                            onToggle: { onHabitToggle(habit) }
                        )
                    }
                }
            }
        }
    }
}

struct HabitRowView: View {
    let habit: Habit
    let onToggle: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        HStack(spacing: LayoutConstants.spacingM) {
            // Completion Button
            Button(action: {
                HapticManager.shared.lightTap()
                onToggle()
            }) {
                ZStack {
                    Circle()
                        .fill(habit.isCompletedToday ? habit.category.color : Color.surfaceSecondary)
                        .frame(width: 32, height: 32)
                    
                    if habit.isCompletedToday {
                        Image(systemName: "checkmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.black)
                    }
                }
            }
            .scaleEffect(isPressed ? 0.9 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.8), value: isPressed)
            .simultaneousGesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in isPressed = true }
                    .onEnded { _ in isPressed = false }
            )
            
            // Habit Info
            VStack(alignment: .leading, spacing: 4) {
                Text(habit.name)
                    .font(.body)
                    .fontWeight(.medium)
                    .foregroundColor(.textPrimary)
                    .strikethrough(habit.isCompletedToday)
                
                HStack(spacing: LayoutConstants.spacingS) {
                    Text(habit.category.rawValue.capitalized)
                        .font(.caption)
                        .foregroundColor(habit.category.color)
                    
                    if habit.currentStreak > 0 {
                        Text("🔥 \(habit.currentStreak)")
                            .font(.caption)
                            .foregroundColor(.accent)
                    }
                    
                    if let bestTime = habit.bestTimeToComplete {
                        Text(bestTime)
                            .font(.caption)
                            .foregroundColor(.textTertiary)
                    }
                }
            }
            
            Spacer()
            
            // Time or frequency indicator
            if let target = habit.targetCount, target > 1 {
                VStack {
                    Text("\(habit.todayCompletionCount)/\(target)")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.textSecondary)
                    
                    ProgressView(value: Double(habit.todayCompletionCount) / Double(target))
                        .progressViewStyle(LinearProgressViewStyle(tint: habit.category.color))
                        .frame(width: 40)
                        .scaleEffect(x: 1, y: 0.5)
                }
            }
        }
        .padding(LayoutConstants.cardPadding)
        .background(Color.surfacePrimary)
        .cornerRadius(LayoutConstants.cardCornerRadius)
        .opacity(habit.isCompletedToday ? 0.7 : 1.0)
        .scaleEffect(habit.isCompletedToday ? 0.98 : 1.0)
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: habit.isCompletedToday)
    }
}

struct EmptyHabitsView: View {
    @Binding var showingAddHabit: Bool
    
    var body: some View {
        VStack(spacing: LayoutConstants.spacingM) {
            Image(systemName: "plus.circle")
                .font(.system(size: 48))
                .foregroundColor(.textTertiary)
            
            VStack(spacing: LayoutConstants.spacingS) {
                Text("No habits for today")
                    .font(.headline)
                    .foregroundColor(.textPrimary)
                
                Text("Add your first habit to get started")
                    .font(.body)
                    .foregroundColor(.textSecondary)
                    .multilineTextAlignment(.center)
            }
            
            Button(action: {
                HapticManager.shared.lightTap()
                showingAddHabit = true
            }) {
                Text("Add Habit")
                    .font(.headline)
                    .foregroundColor(.black)
                    .padding(.horizontal, LayoutConstants.spacingL)
                    .padding(.vertical, LayoutConstants.spacingS)
                    .background(.primary)
                    .cornerRadius(LayoutConstants.cornerRadiusMedium)
            }
        }
        .padding(LayoutConstants.spacingXL)
        .background(Color.surfacePrimary)
        .cornerRadius(LayoutConstants.cardCornerRadius)
    }
}