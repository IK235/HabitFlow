import SwiftUI

struct InsightsView: View {
    var body: some View {
        AdvancedInsightsView()
    }
}

struct OverviewStatsSection: View {
    @ObservedObject private var habitManager = HabitManager.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: LayoutConstants.spacingM) {
            HStack {
                Text("Overview")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.textPrimary)
                
                Spacer()
            }
            .padding(.horizontal, LayoutConstants.horizontalMargin)
            
            VStack(spacing: LayoutConstants.spacingS) {
                HStack(spacing: LayoutConstants.spacingS) {
                    InsightStatCard(
                        title: "Total Habits",
                        value: "\(habitManager.activeHabitsCount)",
                        icon: "list.bullet",
                        color: .primary
                    )
                    
                    InsightStatCard(
                        title: "Longest Streak",
                        value: "\(habitManager.longestCurrentStreak)",
                        icon: "flame.fill",
                        color: .accent
                    )
                }
                
                HStack(spacing: LayoutConstants.spacingS) {
                    InsightStatCard(
                        title: "This Week",
                        value: "\(habitManager.totalCompletionsThisWeek)",
                        icon: "checkmark.circle.fill",
                        color: .secondary
                    )
                    
                    InsightStatCard(
                        title: "All Time",
                        value: "\(habitManager.totalLifetimeCompletions)",
                        icon: "trophy.fill",
                        color: .purple
                    )
                }
            }
            .padding(.horizontal, LayoutConstants.horizontalMargin)
        }
    }
}

struct InsightStatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: LayoutConstants.spacingS) {
            HStack {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(color)
                
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.textPrimary)
                
                Text(title)
                    .font(.caption)
                    .foregroundColor(.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(LayoutConstants.spacingM)
        .background(Color.surfacePrimary)
        .cornerRadius(LayoutConstants.cardCornerRadius)
        .frame(maxWidth: .infinity)
    }
}

struct WeeklyProgressSection: View {
    @StateObject private var habitManager = HabitManager.shared
    
    private var weeklyData: [WeeklyProgressData] {
        let calendar = Calendar.current
        let today = Date()
        var data: [WeeklyProgressData] = []
        
        for weekOffset in (0..<4).reversed() {
            let weekStart = calendar.date(byAdding: .weekOfYear, value: -weekOffset, to: today) ?? today
            let weekEnd = calendar.date(byAdding: .day, value: 6, to: weekStart) ?? weekStart
            
            var totalCompletions = 0
            var totalPossible = 0
            
            for habit in habitManager.habits {
                var currentDate = max(weekStart, habit.createdAt)
                while currentDate <= weekEnd && currentDate <= today {
                    totalPossible += 1
                    let hasCompletion = habit.completions.contains { completion in
                        calendar.isDate(completion.date, inSameDayAs: currentDate)
                    }
                    if hasCompletion {
                        totalCompletions += 1
                    }
                    currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate
                }
            }
            
            let percentage = totalPossible > 0 ? Double(totalCompletions) / Double(totalPossible) * 100 : 0
            data.append(WeeklyProgressData(
                weekStart: weekStart,
                completionPercentage: percentage,
                totalCompletions: totalCompletions
            ))
        }
        
        return data
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: LayoutConstants.spacingM) {
            HStack {
                Text("Weekly Progress")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.textPrimary)
                
                Spacer()
                
                Text("Last 4 Weeks")
                    .font(.caption)
                    .foregroundColor(.textSecondary)
                    .padding(.horizontal, LayoutConstants.spacingS)
                    .padding(.vertical, 2)
                    .background(Color.surfaceSecondary)
                    .cornerRadius(4)
            }
            .padding(.horizontal, LayoutConstants.horizontalMargin)
            
            VStack(spacing: LayoutConstants.spacingM) {
                // Weekly bars
                HStack(alignment: .bottom, spacing: LayoutConstants.spacingM) {
                    ForEach(Array(weeklyData.enumerated()), id: \.offset) { index, data in
                        VStack(spacing: LayoutConstants.spacingXS) {
                            // Progress bar
                            VStack(spacing: 0) {
                                Spacer()
                                Rectangle()
                                    .fill(Color.secondary.gradient)
                                    .frame(height: CGFloat(data.completionPercentage) * 1.2)
                                    .cornerRadius(4)
                            }
                            .frame(height: 120)
                            .background(Color.surfaceSecondary)
                            .cornerRadius(4)
                            
                            // Week label
                            Text(weekLabel(for: data.weekStart))
                                .font(.caption2)
                                .foregroundColor(.textTertiary)
                            
                            // Percentage
                            Text("\(Int(data.completionPercentage))%")
                                .font(.caption2)
                                .fontWeight(.medium)
                                .foregroundColor(.textSecondary)
                        }
                    }
                }
                .padding(.horizontal, LayoutConstants.spacingL)
                
                // Summary stats
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("This Week")
                            .font(.caption)
                            .foregroundColor(.textSecondary)
                        
                        Text("\(weeklyData.last?.totalCompletions ?? 0)")
                            .font(.title3)
                            .fontWeight(.semibold)
                            .foregroundColor(.textPrimary)
                        
                        Text("completions")
                            .font(.caption2)
                            .foregroundColor(.textTertiary)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("Average")
                            .font(.caption)
                            .foregroundColor(.textSecondary)
                        
                        let avgPercentage = weeklyData.map { $0.completionPercentage }.reduce(0, +) / Double(weeklyData.count)
                        Text("\(Int(avgPercentage))%")
                            .font(.title3)
                            .fontWeight(.semibold)
                            .foregroundColor(.textPrimary)
                        
                        Text("completion rate")
                            .font(.caption2)
                            .foregroundColor(.textTertiary)
                    }
                }
                .padding(.horizontal, LayoutConstants.spacingL)
            }
            .padding(.vertical, LayoutConstants.spacingM)
            .background(Color.surfacePrimary)
            .cornerRadius(LayoutConstants.cardCornerRadius)
            .padding(.horizontal, LayoutConstants.horizontalMargin)
        }
    }
    
    private func weekLabel(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "M/d"
        return formatter.string(from: date)
    }
}

struct WeeklyProgressData {
    let weekStart: Date
    let completionPercentage: Double
    let totalCompletions: Int
}

struct CategoryBreakdownSection: View {
    @StateObject private var habitManager = HabitManager.shared
    
    private var categoryBreakdown: [(HabitCategory, Int)] {
        let breakdown = habitManager.getCategoryBreakdown()
        return breakdown
            .filter { $0.value > 0 }
            .sorted { $0.value > $1.value }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: LayoutConstants.spacingM) {
            HStack {
                Text("Categories")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.textPrimary)
                
                Spacer()
            }
            .padding(.horizontal, LayoutConstants.horizontalMargin)
            
            if categoryBreakdown.isEmpty {
                VStack {
                    Text("📱")
                        .font(.system(size: 32))
                    
                    Text("No habits yet")
                        .font(.body)
                        .foregroundColor(.textSecondary)
                }
                .frame(maxWidth: .infinity, minHeight: 100)
                .background(Color.surfacePrimary)
                .cornerRadius(LayoutConstants.cardCornerRadius)
                .padding(.horizontal, LayoutConstants.horizontalMargin)
            } else {
                VStack(spacing: LayoutConstants.spacingS) {
                    ForEach(Array(categoryBreakdown.enumerated()), id: \.offset) { index, categoryData in
                        let (category, count) = categoryData
                        CategoryBreakdownRow(
                            category: category,
                            count: count,
                            percentage: Double(count) / Double(habitManager.habits.count)
                        )
                    }
                }
                .padding(.horizontal, LayoutConstants.horizontalMargin)
            }
        }
    }
}


#Preview {
    InsightsView()
        .preferredColorScheme(.dark)
}