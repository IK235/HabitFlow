import SwiftUI

struct OnboardingView: View {
    @State private var currentStep = 0
    @State private var selectedHabits: Set<String> = []
    @Binding var onboardingCompleted: Bool
    
    private var onboardingSteps: [OnboardingStep] {
        [
            OnboardingStep(
                icon: "target",
                title: "Welcome to Vera.",
                subtitle: "Build better habits, one day at a time",
                description: "Track your daily habits and build lasting routines that stick."
            ),
            OnboardingStep(
                icon: "chart.line.uptrend.xyaxis",
                title: "Track Your Progress",
                subtitle: "See your streaks grow",
                description: "Visual progress tracking and detailed analytics help you stay motivated."
            ),
            OnboardingStep(
                icon: "bell.badge.fill",
                title: "Smart Reminders",
                subtitle: "Never miss a habit",
                description: "Gentle notifications at the perfect time to keep you on track."
            ),
            OnboardingStep(
                icon: "heart.fill",
                title: "Choose Your First Habits",
                subtitle: "Start with what matters most",
                description: "Select a few habits to begin your journey. You can add more anytime."
            )
        ]
    }
    
    private let suggestedHabits = [
        SuggestedHabit(name: "Drink 8 glasses of water", category: .health, icon: "drop.fill"),
        SuggestedHabit(name: "Read for 30 minutes", category: .learning, icon: "book.fill"),
        SuggestedHabit(name: "Exercise for 30 minutes", category: .fitness, icon: "dumbbell.fill"),
        SuggestedHabit(name: "Meditate for 10 minutes", category: .mindfulness, icon: "leaf.fill"),
        SuggestedHabit(name: "Write in journal", category: .personal, icon: "square.and.pencil"),
        SuggestedHabit(name: "Practice gratitude", category: .mindfulness, icon: "heart.fill"),
        SuggestedHabit(name: "Take vitamins", category: .health, icon: "pills.fill"),
        SuggestedHabit(name: "Learn new skill", category: .learning, icon: "graduationcap.fill")
    ]
    
    var body: some View {
        ZStack {
            Color.backgroundPrimary.ignoresSafeArea()
            
            if currentStep < 3 {
                // Welcome steps
                OnboardingStepView(
                    step: onboardingSteps[currentStep],
                    currentStep: currentStep,
                    totalSteps: onboardingSteps.count
                )
            } else {
                // Habit selection step
                HabitSelectionView(
                    suggestedHabits: suggestedHabits,
                    selectedHabits: $selectedHabits
                )
            }
            
            VStack {
                Spacer()
                
                // Navigation buttons
                HStack(spacing: LayoutConstants.spacingL) {
                    if currentStep > 0 {
                        Button("Back") {
                            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                                currentStep -= 1
                            }
                        }
                        .foregroundColor(.textSecondary)
                        .frame(maxWidth: .infinity)
                    }
                    
                    Button(currentStep == 3 ? "Get Started" : "Continue") {
                        print("🎯 Button tapped - currentStep: \(currentStep), selectedHabits: \(selectedHabits.count)")
                        if currentStep == 3 {
                            finishOnboarding()
                        } else {
                            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                                currentStep += 1
                            }
                        }
                    }
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(
                        LinearGradient(
                            colors: [Color.accent, Color.primary],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(LayoutConstants.cornerRadiusLarge)
                    .disabled(currentStep == 3 && selectedHabits.isEmpty)
                    .opacity(currentStep == 3 && selectedHabits.isEmpty ? 0.6 : 1.0)
                }
                .padding(.horizontal, LayoutConstants.horizontalMargin)
                .padding(.bottom, LayoutConstants.spacingXL)
            }
        }
    }
    
    private func finishOnboarding() {
        print("🎯 Starting finishOnboarding()")
        print("🎯 Selected habits: \(selectedHabits)")
        
        // Create selected habits for the local user
        let habitManager = HabitManager.shared
        let currentUserId = "local_user" // Use a default local user ID
        
        for habitName in selectedHabits {
            if let suggestedHabit = suggestedHabits.first(where: { $0.name == habitName }) {
                let habit = Habit(
                    name: suggestedHabit.name,
                    category: suggestedHabit.category,
                    scheduledDays: DayOfWeek.allCases,
                    userId: currentUserId
                )
                habit.iconName = suggestedHabit.icon
                habitManager.addHabit(habit)
                print("🎯 Created habit: \(habit.name)")
            }
        }
        
        // Mark onboarding as completed
        UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
        print("🎯 Onboarding marked as completed")
        
        // Trigger immediate UI update
        withAnimation(.easeInOut(duration: 0.5)) {
            onboardingCompleted = true
        }
        
        // Celebration haptic
        HapticManager.shared.celebration()
        
        print("🎯 finishOnboarding() complete")
    }
}

struct OnboardingStep {
    let icon: String
    let title: String
    let subtitle: String
    let description: String
}

struct SuggestedHabit {
    let name: String
    let category: HabitCategory
    let icon: String
}

struct OnboardingStepView: View {
    let step: OnboardingStep
    let currentStep: Int
    let totalSteps: Int
    
    var body: some View {
        VStack(spacing: LayoutConstants.spacingXL) {
            // Progress indicator
            HStack(spacing: 8) {
                ForEach(0..<totalSteps, id: \.self) { index in
                    Circle()
                        .fill(index <= currentStep ? Color.accent : Color.surfaceSecondary)
                        .frame(width: 8, height: 8)
                        .scaleEffect(index == currentStep ? 1.2 : 1.0)
                        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: currentStep)
                }
            }
            .padding(.top, LayoutConstants.spacingXL)
            
            Spacer()
            
            VStack(spacing: LayoutConstants.spacingXL) {
                // Icon or Logo
                Group {
                    if currentStep == 0 {
                        // Show Vera logo for welcome step
                        VeraLogo(size: .large, animated: true)
                    } else {
                        // Show system icon for other steps
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [Color.accent.opacity(0.2), Color.primary.opacity(0.1)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 120, height: 120)
                            
                            Image(systemName: step.icon)
                                .font(.system(size: 50, weight: .medium))
                                .foregroundColor(.accent)
                        }
                    }
                }
                .scaleEffect(1.0)
                .animation(.spring(response: 0.6, dampingFraction: 0.7), value: currentStep)
                
                // Text content
                VStack(spacing: LayoutConstants.spacingL) {
                    Text(step.title)
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.textPrimary)
                        .multilineTextAlignment(.center)
                    
                    Text(step.subtitle)
                        .font(.title2)
                        .fontWeight(.medium)
                        .foregroundColor(.textSecondary)
                        .multilineTextAlignment(.center)
                    
                    Text(step.description)
                        .font(.body)
                        .foregroundColor(.textTertiary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, LayoutConstants.spacingL)
                }
            }
            
            Spacer()
            Spacer()
        }
    }
}

struct HabitSelectionView: View {
    let suggestedHabits: [SuggestedHabit]
    @Binding var selectedHabits: Set<String>
    
    var body: some View {
        VStack(spacing: LayoutConstants.spacingL) {
            // Header
            VStack(spacing: LayoutConstants.spacingM) {
                Text("Choose Your First Habits")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.textPrimary)
                    .multilineTextAlignment(.center)
                
                Text("Select 3-5 habits to start your journey")
                    .font(.body)
                    .foregroundColor(.textSecondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.top, LayoutConstants.spacingXL)
            
            // Habit selection grid
            ScrollView {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: LayoutConstants.spacingM) {
                    ForEach(suggestedHabits, id: \.name) { habit in
                        HabitSelectionCard(
                            habit: habit,
                            isSelected: selectedHabits.contains(habit.name)
                        ) {
                            if selectedHabits.contains(habit.name) {
                                selectedHabits.remove(habit.name)
                            } else {
                                selectedHabits.insert(habit.name)
                            }
                            HapticManager.shared.lightTap()
                        }
                    }
                }
                .padding(.horizontal, LayoutConstants.horizontalMargin)
            }
            
            Spacer(minLength: 100) // Space for buttons
        }
    }
}

struct HabitSelectionCard: View {
    let habit: SuggestedHabit
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: LayoutConstants.spacingM) {
                ZStack {
                    Circle()
                        .fill(isSelected ? habit.category.color : Color.surfacePrimary)
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: habit.icon)
                        .font(.system(size: 24, weight: .medium))
                        .foregroundColor(isSelected ? .black : habit.category.color)
                }
                
                VStack(spacing: LayoutConstants.spacingXS) {
                    Text(habit.name)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.textPrimary)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                    
                    Text(habit.category.rawValue.capitalized)
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                }
            }
            .padding(LayoutConstants.spacingM)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 120)
            .background(isSelected ? habit.category.color.opacity(0.1) : Color.surfaceSecondary)
            .cornerRadius(LayoutConstants.cornerRadiusLarge)
            .overlay(
                RoundedRectangle(cornerRadius: LayoutConstants.cornerRadiusLarge)
                    .stroke(isSelected ? habit.category.color : Color.clear, lineWidth: 2)
            )
        }
        .scaleEffect(isSelected ? 1.02 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: isSelected)
    }
}

#Preview {
    OnboardingView(onboardingCompleted: .constant(false))
        .preferredColorScheme(.dark)
}