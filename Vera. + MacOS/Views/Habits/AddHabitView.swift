import SwiftUI

struct AddHabitView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var habitManager = HabitManager.shared
    
    @State private var habitName = ""
    @State private var selectedCategory: HabitCategory = .health
    @State private var selectedIcon = "heart.fill"
    @State private var selectedDays: Set<DayOfWeek> = Set(DayOfWeek.allCases)
    @State private var reminderTime = Date()
    @State private var hasReminder = false
    @State private var targetCount = 1
    @State private var hasTarget = false
    @State private var notes = ""
    @State private var selectedColor: Color = .health
    @State private var currentStep = 0
    @State private var isProcessingStep = false
    
    private let steps = ["Basic Info", "Schedule", "Customize", "Review"]
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Notion-style progress indicator
                ProgressIndicatorView(currentStep: currentStep, totalSteps: steps.count, steps: steps)
                
                TabView(selection: $currentStep) {
                    // Step 1: Basic Info
                    BasicInfoStep(
                        habitName: $habitName,
                        selectedCategory: $selectedCategory,
                        notes: $notes
                    )
                    .tag(0)

                    // Step 2: Schedule
                    ScheduleStep(
                        selectedDays: $selectedDays,
                        hasReminder: $hasReminder,
                        reminderTime: $reminderTime,
                        hasTarget: $hasTarget,
                        targetCount: $targetCount
                    )
                    .tag(1)

                    // Step 3: Customize
                    CustomizeStep(
                        selectedIcon: $selectedIcon,
                        selectedColor: $selectedColor,
                        selectedCategory: $selectedCategory
                    )
                    .tag(2)

                    // Step 4: Review
                    ReviewStep(
                        habitName: habitName,
                        selectedCategory: selectedCategory,
                        selectedDays: selectedDays,
                        selectedIcon: selectedIcon,
                        selectedColor: selectedColor,
                        hasReminder: hasReminder,
                        reminderTime: reminderTime,
                        hasTarget: hasTarget,
                        targetCount: targetCount,
                        notes: notes
                    )
                    .tag(3)
                }
                .animation(.easeInOut, value: currentStep)
                
                // Navigation buttons
                HStack(spacing: LayoutConstants.spacingM) {
                    if currentStep > 0 {
                        Button("Back") {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                currentStep -= 1
                            }
                        }
                        .foregroundColor(Color.textSecondary)
                        .frame(maxWidth: .infinity)
                    }
                    
                    Button(action: {
                        handleContinueAction()
                    }) {
                        HStack {
                            if isProcessingStep {
                                ProgressView()
                                    .scaleEffect(0.8)
                                    .tint(.black)
                            } else {
                                Text(currentStep == steps.count - 1 ? "Create Habit" : "Continue")
                                    .fontWeight(.semibold)
                            }
                        }
                    }
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background((canContinue && !isProcessingStep) ? selectedColor : Color.textDisabled)
                    .cornerRadius(LayoutConstants.cornerRadiusMedium)
                    .disabled(!canContinue || isProcessingStep)
                    .scaleEffect(isProcessingStep ? 0.98 : 1.0)
                    .animation(.spring(response: 0.3, dampingFraction: 0.8), value: isProcessingStep)
                }
                .padding(.horizontal, LayoutConstants.horizontalMargin)
                .padding(.bottom, LayoutConstants.spacingL)
            }
            .background(Color.backgroundPrimary)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(Color.primary)
                }

                ToolbarItem(placement: .principal) {
                    Text("New Habit")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(Color.textPrimary)
                }
            }
        }
        .onAppear {
            selectedColor = selectedCategory.color
        }
    }
    
    private var canContinue: Bool {
        switch currentStep {
        case 0: return !habitName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        case 1: return !selectedDays.isEmpty
        case 2: return true
        case 3: return true
        default: return false
        }
    }
    
    private func handleContinueAction() {
        // Prevent multiple rapid taps
        guard !isProcessingStep else { return }
        
        isProcessingStep = true
        
        // Add haptic feedback
        HapticManager.shared.lightTap()
        
        if currentStep == steps.count - 1 {
            // Create habit with delay for smooth UX
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                createHabit()
            }
        } else {
            // Move to next step with delay for smooth animation
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                    currentStep += 1
                }
                isProcessingStep = false
            }
        }
    }
    
    private func createHabit() {
        let habit = Habit(name: habitName, category: selectedCategory, scheduledDays: Array(selectedDays))
        habit.iconName = selectedIcon
        habit.color = selectedColor.toHex()
        habit.targetCount = hasTarget ? targetCount : nil
        habit.reminderTime = hasReminder ? reminderTime : nil
        
        habitManager.addHabit(habit)
        
        // Premium haptic feedback for successful habit creation
        HapticManager.shared.success()
        
        dismiss()
    }
}

struct ProgressIndicatorView: View {
    let currentStep: Int
    let totalSteps: Int
    let steps: [String]
    
    var body: some View {
        VStack(spacing: LayoutConstants.spacingM) {
            // Progress bar
            HStack(spacing: 4) {
                ForEach(0..<totalSteps, id: \.self) { index in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(index <= currentStep ? Color.primary : Color.surfaceSecondary)
                        .frame(height: 4)
                        .frame(maxWidth: .infinity)
                        .animation(.easeInOut(duration: 0.3), value: currentStep)
                }
            }
            
            // Step title
            Text(steps[currentStep])
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(Color.textPrimary)
                .animation(.easeInOut, value: currentStep)
        }
        .padding(.horizontal, LayoutConstants.horizontalMargin)
        .padding(.vertical, LayoutConstants.spacingM)
    }
}

struct BasicInfoStep: View {
    @Binding var habitName: String
    @Binding var selectedCategory: HabitCategory
    @Binding var notes: String
    @FocusState private var isTextFieldFocused: Bool
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: LayoutConstants.spacingL) {
                VStack(alignment: .leading, spacing: LayoutConstants.spacingS) {
                    Text("Habit Name")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(Color.textPrimary)
                    
                    TextField("Enter habit name...", text: $habitName)
                        .font(.title2)
                        .fontWeight(.medium)
                        .foregroundColor(Color.textPrimary)
                        .padding(LayoutConstants.spacingM)
                        .background(Color.surfacePrimary)
                        .cornerRadius(LayoutConstants.cornerRadiusMedium)
                        .focused($isTextFieldFocused)
                        .onAppear {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                isTextFieldFocused = true
                            }
                        }
                }
                
                VStack(alignment: .leading, spacing: LayoutConstants.spacingS) {
                    Text("Category")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(Color.textPrimary)
                    
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: LayoutConstants.spacingS) {
                        ForEach(HabitCategory.allCases, id: \.self) { category in
                            CategoryCard(
                                category: category,
                                isSelected: selectedCategory == category
                            ) {
                                selectedCategory = category
                            }
                        }
                    }
                }
                
                VStack(alignment: .leading, spacing: LayoutConstants.spacingS) {
                    Text("Notes (Optional)")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(Color.textPrimary)
                    
                    TextField("Why is this habit important to you?", text: $notes, axis: .vertical)
                        .font(.body)
                        .foregroundColor(Color.textPrimary)
                        .padding(LayoutConstants.spacingM)
                        .background(Color.surfacePrimary)
                        .cornerRadius(LayoutConstants.cornerRadiusMedium)
                        .frame(minHeight: 80)
                }
            }
            .padding(.horizontal, LayoutConstants.horizontalMargin)
            .padding(.top, LayoutConstants.spacingL)
        }
    }
}

struct CategoryCard: View {
    let category: HabitCategory
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: LayoutConstants.spacingS) {
                Image(systemName: category.defaultIcon)
                    .font(.title2)
                    .foregroundColor(isSelected ? .black : category.color)
                
                Text(category.rawValue.capitalized)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(isSelected ? .black : Color.textPrimary)
            }
            .frame(maxWidth: .infinity)
            .padding(LayoutConstants.spacingM)
            .background(isSelected ? category.color : Color.surfacePrimary)
            .cornerRadius(LayoutConstants.cornerRadiusMedium)
            .overlay(
                RoundedRectangle(cornerRadius: LayoutConstants.cornerRadiusMedium)
                    .stroke(isSelected ? category.color : Color.surfaceSecondary, lineWidth: isSelected ? 2 : 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    AddHabitView()
        .preferredColorScheme(.dark)
}