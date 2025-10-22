import SwiftUI

struct GamificationView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var habitManager = HabitManager.shared
    @State private var userLevel: Int = UserDefaults.standard.integer(forKey: "userLevel")
    @State private var userPoints: Int = UserDefaults.standard.integer(forKey: "userPoints")
    
    private var experienceToNextLevel: Int {
        (userLevel + 1) * 100 // 100 points per level
    }
    
    private var levelProgress: Double {
        Double(userPoints % 100) / 100.0
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: LayoutConstants.spacingL) {
                    // Header with logo
                    VStack(spacing: LayoutConstants.spacingM) {
                        HStack {
                            Spacer()
                            VeraLogo(size: .medium)
                            Spacer()
                        }
                        
                        Text("Gamification")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.textPrimary)
                    }
                    
                    // User Level & Points
                    levelCard
                    
                    // Achievements
                    achievementsSection
                    
                    // Point System
                    pointSystemSection
                    
                    // Recent Activity
                    recentActivitySection
                }
                .padding(.horizontal, LayoutConstants.horizontalMargin)
                .padding(.vertical, LayoutConstants.spacingL)
            }
            .background(Color.backgroundPrimary)
            
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(Color.primary)
                }
            }
        }
        .onAppear {
            updateUserStats()
        }
    }
    
    private var levelCard: some View {
        VStack(spacing: LayoutConstants.spacingM) {
            NotionSectionHeader("Your Progress", subtitle: "Level up by completing habits")
            
            VStack(spacing: LayoutConstants.spacingL) {
                // Level Badge
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.accent, Color.primary],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 80, height: 80)
                    
                    VStack(spacing: 2) {
                        Text("LEVEL")
                            .font(.caption2)
                            .fontWeight(.bold)
                            .foregroundColor(.black)
                        
                        Text("\(userLevel)")
                            .font(.title)
                            .fontWeight(.black)
                            .foregroundColor(.black)
                    }
                }
                
                // Points & Progress
                VStack(spacing: LayoutConstants.spacingS) {
                    HStack {
                        Text("\(userPoints) XP")
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(.textPrimary)
                        
                        Spacer()
                        
                        Text("\(experienceToNextLevel - (userPoints % 100)) XP to level \(userLevel + 1)")
                            .font(.caption)
                            .foregroundColor(.textSecondary)
                    }
                    
                    ProgressView(value: levelProgress)
                        .tint(.accent)
                        .background(Color.surfaceSecondary)
                }
            }
            .padding(LayoutConstants.spacingL)
            .background(Color.surfacePrimary)
            .cornerRadius(LayoutConstants.cornerRadiusLarge)
        }
    }
    
    private var achievementsSection: some View {
        VStack(spacing: LayoutConstants.spacingM) {
            NotionSectionHeader("Achievements", subtitle: "Unlock badges by reaching milestones")
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: LayoutConstants.spacingS) {
                ForEach(achievements, id: \.title) { achievement in
                    AchievementBadge(achievement: achievement)
                }
            }
        }
    }
    
    private var pointSystemSection: some View {
        VStack(spacing: LayoutConstants.spacingM) {
            NotionSectionHeader("Point System", subtitle: "How you earn experience")
            
            VStack(spacing: LayoutConstants.spacingS) {
                PointSystemRow(icon: "checkmark.circle.fill", action: "Complete a habit", points: 10, color: .secondary)
                PointSystemRow(icon: "flame.fill", action: "7-day streak", points: 50, color: .accent)
                PointSystemRow(icon: "star.fill", action: "Perfect day (all habits)", points: 25, color: .warning)
                PointSystemRow(icon: "target", action: "Create new habit", points: 5, color: .primary)
            }
        }
    }
    
    private var recentActivitySection: some View {
        VStack(spacing: LayoutConstants.spacingM) {
            NotionSectionHeader("Recent Activity", subtitle: "Your latest achievements")
            
            VStack(spacing: LayoutConstants.spacingS) {
                if recentActivities.isEmpty {
                    Text("Complete some habits to see your achievements here!")
                        .font(.body)
                        .foregroundColor(.textSecondary)
                        .padding(LayoutConstants.spacingL)
                        .background(Color.surfacePrimary)
                        .cornerRadius(LayoutConstants.cornerRadiusMedium)
                } else {
                    ForEach(recentActivities, id: \.title) { activity in
                        ActivityRow(activity: activity)
                    }
                }
            }
        }
    }
    
    private var achievements: [Achievement] {
        [
            Achievement(
                title: "First Steps", 
                description: "Complete your first habit", 
                icon: "figure.walk", 
                isUnlocked: userPoints >= 10
            ),
            Achievement(
                title: "Streak Master", 
                description: "Reach a 7-day streak", 
                icon: "flame.fill", 
                isUnlocked: habitManager.longestCurrentStreak >= 7
            ),
            Achievement(
                title: "Habit Creator", 
                description: "Create 5 habits", 
                icon: "plus.circle.fill", 
                isUnlocked: habitManager.habits.count >= 5
            ),
            Achievement(
                title: "Perfect Week", 
                description: "Complete all habits for 7 days", 
                icon: "star.circle.fill", 
                isUnlocked: false // Would need to track this
            ),
            Achievement(
                title: "Level 5", 
                description: "Reach level 5", 
                icon: "crown.fill", 
                isUnlocked: userLevel >= 5
            ),
            Achievement(
                title: "Century Club", 
                description: "Complete 100 habits", 
                icon: "100.circle.fill", 
                isUnlocked: habitManager.totalLifetimeCompletions >= 100
            )
        ]
    }
    
    private var recentActivities: [RecentActivity] {
        var activities: [RecentActivity] = []
        
        // Add some sample recent activities based on current stats
        if habitManager.todayCompletionPercentage >= 1.0 {
            activities.append(RecentActivity(
                title: "Perfect Day!",
                description: "Completed all habits today",
                points: 25,
                time: Date()
            ))
        }
        
        if habitManager.longestCurrentStreak >= 3 {
            activities.append(RecentActivity(
                title: "Streak Building",
                description: "\(habitManager.longestCurrentStreak) day streak",
                points: 10,
                time: Date().addingTimeInterval(-3600)
            ))
        }
        
        return activities
    }
    
    private func updateUserStats() {
        // Simple point calculation based on completions
        let totalCompletions = habitManager.totalLifetimeCompletions
        let newPoints = totalCompletions * 10 // 10 points per completion
        let newLevel = newPoints / 100
        
        if newPoints != userPoints {
            userPoints = newPoints
            UserDefaults.standard.set(userPoints, forKey: "userPoints")
        }
        
        if newLevel != userLevel {
            userLevel = newLevel
            UserDefaults.standard.set(userLevel, forKey: "userLevel")
            // Could show level up animation here
        }
    }
}

struct Achievement {
    let title: String
    let description: String
    let icon: String
    let isUnlocked: Bool
}

struct RecentActivity {
    let title: String
    let description: String
    let points: Int
    let time: Date
}

struct AchievementBadge: View {
    let achievement: Achievement
    
    var body: some View {
        VStack(spacing: LayoutConstants.spacingS) {
            ZStack {
                Circle()
                    .fill(achievement.isUnlocked ? Color.accent : Color.surfaceSecondary)
                    .frame(width: 50, height: 50)
                
                Image(systemName: achievement.icon)
                    .font(.title3)
                    .foregroundColor(achievement.isUnlocked ? .black : .textTertiary)
            }
            
            Text(achievement.title)
                .font(.caption2)
                .fontWeight(.medium)
                .foregroundColor(achievement.isUnlocked ? .textPrimary : .textTertiary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .padding(LayoutConstants.spacingS)
        .background(Color.surfacePrimary)
        .cornerRadius(LayoutConstants.cornerRadiusMedium)
    }
}

struct PointSystemRow: View {
    let icon: String
    let action: String
    let points: Int
    let color: Color
    
    var body: some View {
        HStack(spacing: LayoutConstants.spacingM) {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(color.opacity(0.15))
                    .frame(width: 32, height: 32)
                
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(color)
            }
            
            Text(action)
                .font(.body)
                .foregroundColor(.textPrimary)
            
            Spacer()
            
            Text("+\(points) XP")
                .font(.caption)
                .fontWeight(.bold)
                .foregroundColor(.accent)
        }
        .padding(LayoutConstants.spacingM)
        .background(Color.surfacePrimary)
        .cornerRadius(LayoutConstants.cornerRadiusMedium)
    }
}

struct ActivityRow: View {
    let activity: RecentActivity
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(activity.title)
                    .font(.body)
                    .fontWeight(.medium)
                    .foregroundColor(.textPrimary)
                
                Text(activity.description)
                    .font(.caption)
                    .foregroundColor(.textSecondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text("+\(activity.points) XP")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.accent)
                
                Text(activity.time, style: .relative)
                    .font(.caption2)
                    .foregroundColor(.textTertiary)
            }
        }
        .padding(LayoutConstants.spacingM)
        .background(Color.surfacePrimary)
        .cornerRadius(LayoutConstants.cornerRadiusMedium)
    }
}

#Preview {
    GamificationView()
        .preferredColorScheme(.dark)
}