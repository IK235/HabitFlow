import SwiftUI

struct GoalsSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var dailyGoal: Int = 5
    @State private var weeklyGoal: Int = 30
    @State private var streakGoal: Int = 30
    @State private var enableGoalNotifications = true
    @State private var enableStreakMilestones = true
    @State private var showCompletionCelebrations = true
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: LayoutConstants.spacingL) {
                    // Header
                    VStack(spacing: LayoutConstants.spacingM) {
                        HStack {
                            Spacer()
                            VeraLogo(size: .medium)
                            Spacer()
                        }
                        
                        Text("Goals & Streaks")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.textPrimary)
                        
                        Text("Set targets to stay motivated and track your progress")
                            .font(.subheadline)
                            .foregroundColor(.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                    
                    // Daily Goals
                    VStack(spacing: LayoutConstants.spacingM) {
                        NotionSectionHeader("Completion Goals", subtitle: "Set your daily and weekly targets")
                        
                        VStack(spacing: LayoutConstants.spacingS) {
                            GoalSliderCard(
                                icon: "sun.max.fill",
                                title: "Daily Goal",
                                subtitle: "Habits to complete each day",
                                value: $dailyGoal,
                                range: 1...10,
                                color: .accent,
                                unit: "habits"
                            )
                            
                            GoalSliderCard(
                                icon: "calendar.circle.fill",
                                title: "Weekly Goal",
                                subtitle: "Total habits per week",
                                value: $weeklyGoal,
                                range: 7...70,
                                color: .secondary,
                                unit: "habits"
                            )
                        }
                    }
                    
                    // Streak Goals
                    VStack(spacing: LayoutConstants.spacingM) {
                        NotionSectionHeader("Streak Targets", subtitle: "Challenge yourself with consistency")
                        
                        VStack(spacing: LayoutConstants.spacingS) {
                            GoalSliderCard(
                                icon: "flame.fill",
                                title: "Streak Goal",
                                subtitle: "Days in a row for each habit",
                                value: $streakGoal,
                                range: 7...365,
                                color: .accent,
                                unit: "days"
                            )
                        }
                    }
                    
                    // Notifications & Celebrations
                    VStack(spacing: LayoutConstants.spacingM) {
                        NotionSectionHeader("Motivational Features", subtitle: "Stay encouraged")
                        
                        VStack(spacing: LayoutConstants.spacingS) {
                            SettingsToggleRow(
                                icon: "bell.badge.fill",
                                title: "Goal Notifications",
                                subtitle: "Get reminded about your goals",
                                isEnabled: $enableGoalNotifications,
                                color: .blue
                            )
                            
                            SettingsToggleRow(
                                icon: "trophy.fill",
                                title: "Streak Milestones",
                                subtitle: "Celebrate milestone achievements",
                                isEnabled: $enableStreakMilestones,
                                color: .purple
                            )
                            
                            SettingsToggleRow(
                                icon: "party.popper.fill",
                                title: "Completion Celebrations",
                                subtitle: "Visual celebrations for achievements",
                                isEnabled: $showCompletionCelebrations,
                                color: .secondary
                            )
                        }
                    }
                    
                    Spacer()
                }
                .padding(.horizontal, LayoutConstants.horizontalMargin)
                .padding(.vertical, LayoutConstants.spacingL)
            }
            .background(Color.backgroundPrimary)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.textSecondary)
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveGoals()
                        dismiss()
                    }
                    .foregroundColor(.primary)
                    .fontWeight(.semibold)
                }
            }
        }
        .onAppear {
            loadGoals()
        }
    }
    
    private func loadGoals() {
        dailyGoal = UserDefaults.standard.object(forKey: "dailyGoal") as? Int ?? 5
        weeklyGoal = UserDefaults.standard.object(forKey: "weeklyGoal") as? Int ?? 30
        streakGoal = UserDefaults.standard.object(forKey: "streakGoal") as? Int ?? 30
        enableGoalNotifications = UserDefaults.standard.object(forKey: "enableGoalNotifications") as? Bool ?? true
        enableStreakMilestones = UserDefaults.standard.object(forKey: "enableStreakMilestones") as? Bool ?? true
        showCompletionCelebrations = UserDefaults.standard.object(forKey: "showCompletionCelebrations") as? Bool ?? true
    }
    
    private func saveGoals() {
        UserDefaults.standard.set(dailyGoal, forKey: "dailyGoal")
        UserDefaults.standard.set(weeklyGoal, forKey: "weeklyGoal")
        UserDefaults.standard.set(streakGoal, forKey: "streakGoal")
        UserDefaults.standard.set(enableGoalNotifications, forKey: "enableGoalNotifications")
        UserDefaults.standard.set(enableStreakMilestones, forKey: "enableStreakMilestones")
        UserDefaults.standard.set(showCompletionCelebrations, forKey: "showCompletionCelebrations")
    }
}

struct GoalSliderCard: View {
    let icon: String
    let title: String
    let subtitle: String
    @Binding var value: Int
    let range: ClosedRange<Int>
    let color: Color
    let unit: String
    
    var body: some View {
        NotionCard {
            VStack(spacing: LayoutConstants.spacingM) {
                HStack {
                    Image(systemName: icon)
                        .font(.title2)
                        .foregroundColor(color)
                        .frame(width: 28)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(title)
                            .font(.headline)
                            .fontWeight(.medium)
                            .foregroundColor(.textPrimary)
                        
                        Text(subtitle)
                            .font(.caption)
                            .foregroundColor(.textSecondary)
                    }
                    
                    Spacer()
                    
                    Text("\(value) \(unit)")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(color)
                }
                
                Slider(
                    value: Binding(
                        get: { Double(value) },
                        set: { value = Int($0) }
                    ),
                    in: Double(range.lowerBound)...Double(range.upperBound),
                    step: 1
                )
                .tint(color)
            }
        }
    }
}

struct SettingsToggleRow: View {
    let icon: String
    let title: String
    let subtitle: String
    @Binding var isEnabled: Bool
    let color: Color
    
    var body: some View {
        NotionCard {
            HStack {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(color)
                    .frame(width: 24)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.headline)
                        .fontWeight(.medium)
                        .foregroundColor(.textPrimary)
                    
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                }
                
                Spacer()
                
                Toggle("", isOn: $isEnabled)
                    .tint(color)
            }
        }
    }
}

#Preview {
    GoalsSettingsView()
        .preferredColorScheme(.dark)
}