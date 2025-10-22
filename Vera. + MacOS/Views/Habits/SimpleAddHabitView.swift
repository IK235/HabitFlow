import SwiftUI

struct SimpleAddHabitView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var habitManager = HabitManager.shared
    
    @State private var habitName = ""
    @State private var selectedCategory: HabitCategory = .health
    @State private var selectedDays: Set<DayOfWeek> = Set(DayOfWeek.allCases)
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: LayoutConstants.spacingL) {
                    // Habit Name
                    VStack(alignment: .leading, spacing: LayoutConstants.spacingS) {
                        Text("What habit do you want to build?")
                            .font(.headline)
                            .foregroundColor(.textPrimary)
                        
                        TextField("Enter habit name", text: $habitName)
                            .textFieldStyle(SimpleTextFieldStyle())
                            .submitLabel(.done)
                    }
                    
                    // Category (Simple Grid)
                    VStack(alignment: .leading, spacing: LayoutConstants.spacingM) {
                        Text("Choose a category")
                            .font(.headline)
                            .foregroundColor(.textPrimary)
                        
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: LayoutConstants.spacingM) {
                            ForEach(HabitCategory.allCases, id: \.self) { category in
                                SimpleCategoryCard(
                                    category: category,
                                    isSelected: selectedCategory == category
                                ) {
                                    selectedCategory = category
                                    HapticManager.shared.lightTap()
                                }
                            }
                        }
                    }
                    
                    // Days (Simple Toggle)
                    VStack(alignment: .leading, spacing: LayoutConstants.spacingM) {
                        Text("Which days?")
                            .font(.headline)
                            .foregroundColor(.textPrimary)
                        
                        HStack {
                            ForEach(DayOfWeek.allCases, id: \.self) { day in
                                DayToggle(
                                    day: day,
                                    isSelected: selectedDays.contains(day)
                                ) {
                                    if selectedDays.contains(day) {
                                        selectedDays.remove(day)
                                    } else {
                                        selectedDays.insert(day)
                                    }
                                    HapticManager.shared.lightTap()
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, LayoutConstants.horizontalMargin)
                .padding(.vertical, LayoutConstants.spacingL)
            }
            .background(Color.backgroundPrimary)
            .navigationTitle("New Habit")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.textSecondary)
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        createHabit()
                    }
                    .foregroundColor(.primary)
                    .disabled(habitName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || selectedDays.isEmpty)
                }
            }
        }
    }
    
    private func createHabit() {
        let newHabit = Habit(
            name: habitName.trimmingCharacters(in: .whitespacesAndNewlines),
            category: selectedCategory,
            scheduledDays: Array(selectedDays)
        )
        
        habitManager.addHabit(newHabit)
        HapticManager.shared.success()
        dismiss()
    }
}

struct SimpleCategoryCard: View {
    let category: HabitCategory
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: LayoutConstants.spacingXS) {
                Image(systemName: category.defaultIcon)
                    .font(.system(size: 20))
                    .foregroundColor(isSelected ? .black : category.color)
                
                Text(category.rawValue.capitalized)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(isSelected ? .black : .textSecondary)
                    .lineLimit(1)
            }
            .frame(height: 60)
            .frame(maxWidth: .infinity)
            .background(isSelected ? category.color : Color.surfacePrimary)
            .cornerRadius(LayoutConstants.cornerRadiusMedium)
            .overlay(
                RoundedRectangle(cornerRadius: LayoutConstants.cornerRadiusMedium)
                    .stroke(isSelected ? category.color : Color.clear, lineWidth: 2)
            )
        }
        .scaleEffect(isSelected ? 1.05 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: isSelected)
    }
}

struct DayToggle: View {
    let day: DayOfWeek
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(day.shortName)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(isSelected ? .black : .textSecondary)
                .frame(width: 36, height: 36)
                .background(isSelected ? Color.primary : Color.surfacePrimary)
                .cornerRadius(18)
        }
        .scaleEffect(isSelected ? 1.1 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: isSelected)
    }
}

struct SimpleTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding(LayoutConstants.spacingM)
            .background(Color.surfacePrimary)
            .cornerRadius(LayoutConstants.cornerRadiusMedium)
            .overlay(
                RoundedRectangle(cornerRadius: LayoutConstants.cornerRadiusMedium)
                    .stroke(Color.primary.opacity(0.2), lineWidth: 1)
            )
    }
}

#Preview {
    SimpleAddHabitView()
        .preferredColorScheme(.dark)
}