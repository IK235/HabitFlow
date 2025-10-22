import SwiftUI
import Charts

@MainActor
struct AdvancedInsightsView: View {
    @StateObject private var habitManager = HabitManager.shared
    @State private var selectedTimeRange: TimeRange = .week
    @State private var selectedMetric: MetricType = .completions
    @State private var showingDetailSheet = false
    @State private var selectedHabit: Habit?
    @State private var isMetricLocked = false // Prevents accidental metric changes
    
    enum TimeRange: String, CaseIterable {
        case week = "7D"
        case month = "1M"
        case quarter = "3M"
        case year = "1Y"
        
        var displayName: String {
            switch self {
            case .week: return "This Week"
            case .month: return "This Month"
            case .quarter: return "Last 3 Months"
            case .year: return "This Year"
            }
        }
        
        var days: Int {
            switch self {
            case .week: return 7
            case .month: return 30
            case .quarter: return 90
            case .year: return 365
            }
        }
    }
    
    enum MetricType: String, CaseIterable {
        case completions = "Completions"
        case streaks = "Streaks"
        case consistency = "Consistency"
        
        var icon: String {
            switch self {
            case .completions: return "checkmark.circle.fill"
            case .streaks: return "flame.fill"
            case .consistency: return "chart.line.uptrend.xyaxis"
            }
        }
        
        var color: Color {
            switch self {
            case .completions: return .secondary
            case .streaks: return .accent
            case .consistency: return .primary
            }
        }
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: LayoutConstants.spacingL) {
                    // Header
                    headerSection
                    
                    // Key Metrics Overview
                    keyMetricsSection
                    
                    // Main Chart
                    mainChartSection
                    
                    // Habit Performance
                    habitPerformanceSection
                    
                    // Insights & Recommendations
                    insightsSection
                    
                    // Habit Breakdown
                    habitBreakdownSection
                }
                .padding(.horizontal, LayoutConstants.horizontalMargin)
            }
            .background(Color.backgroundPrimary)
            
        }
        .sheet(item: $selectedHabit) { habit in
            HabitDetailInsightsView(habit: habit)
        }
    }
    
    private var headerSection: some View {
        VStack(spacing: LayoutConstants.spacingM) {
            // Logo at top center
            HStack {
                Spacer()
                VeraLogo(size: .medium)
                Spacer()
            }
            
            NotionSectionHeader("Insights", subtitle: "Your habit journey visualized")
            
            // Time Range Selector
            HStack(spacing: LayoutConstants.spacingXS) {
                ForEach(TimeRange.allCases, id: \.self) { range in
                    Button(range.rawValue) {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            selectedTimeRange = range
                        }
                    }
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(selectedTimeRange == range ? .black : Color.textSecondary)
                    .padding(.horizontal, LayoutConstants.spacingS)
                    .padding(.vertical, LayoutConstants.spacingXS)
                    .background(selectedTimeRange == range ? Color.primary : Color.surfaceSecondary)
                    .cornerRadius(LayoutConstants.cornerRadiusSmall)
                }
                
                Spacer()
                
                // Metric Selector - Fixed to prevent accidental switching
                Menu {
                    ForEach(MetricType.allCases, id: \.self) { metric in
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                selectedMetric = metric
                            }
                        }) {
                            HStack {
                                Image(systemName: metric.icon)
                                Text(metric.rawValue)
                                Spacer()
                                if selectedMetric == metric {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(.primary)
                                }
                            }
                        }
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: selectedMetric.icon)
                        Text(selectedMetric.rawValue)
                        Image(systemName: "chevron.down")
                    }
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(Color.textPrimary)
                    .padding(.horizontal, LayoutConstants.spacingS)
                    .padding(.vertical, LayoutConstants.spacingXS)
                    .background(Color.surfaceSecondary)
                    .cornerRadius(LayoutConstants.cornerRadiusSmall)
                }
                .menuStyle(BorderlessButtonMenuStyle())
                .allowsHitTesting(true)
            }
        }
        .slideIn()
    }
    
    private var keyMetricsSection: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: LayoutConstants.spacingS) {
            NotionMetricCard(
                title: "Total Habits",
                value: "\(habitManager.activeHabitsCount)",
                subtitle: "Active habits",
                icon: "list.bullet.circle.fill",
                color: .primary,
                trend: .stable,
                trendValue: nil
            )
            
            NotionMetricCard(
                title: "Completion Rate",
                value: "\(Int(habitManager.todayCompletionPercentage * 100))%",
                subtitle: "Today",
                icon: "chart.pie.fill",
                color: .secondary,
                trend: habitManager.todayCompletionPercentage > 0.8 ? .up : .stable,
                trendValue: habitManager.todayCompletionPercentage > 0.8 ? "+5%" : nil
            )
            
            NotionMetricCard(
                title: "Best Streak",
                value: "\(habitManager.longestCurrentStreak)",
                subtitle: "Days",
                icon: "flame.fill",
                color: .accent,
                trend: .up,
                trendValue: "+2"
            )
            
            NotionMetricCard(
                title: "This Week",
                value: "\(habitManager.totalCompletionsThisWeek)",
                subtitle: "Completions",
                icon: "checkmark.circle.fill",
                color: .purple,
                trend: .up,
                trendValue: "+12%"
            )
        }
        .slideIn(delay: 0.1)
    }
    
    private var mainChartSection: some View {
        NotionCard {
            VStack(alignment: .leading, spacing: LayoutConstants.spacingM) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(selectedMetric.rawValue)
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(Color.textPrimary)
                        
                        Text(selectedTimeRange.displayName)
                            .font(.caption)
                            .foregroundColor(Color.textSecondary)
                    }
                    
                    Spacer()
                    
                    Image(systemName: selectedMetric.icon)
                        .foregroundColor(selectedMetric.color)
                }
                
                // Chart placeholder - would use Swift Charts here
                chartPlaceholder
            }
        }
        .slideIn(delay: 0.2)
    }
    
    private var chartPlaceholder: some View {
        VStack(spacing: LayoutConstants.spacingM) {
            // Simplified chart visualization without Swift Charts
            HStack(alignment: .bottom, spacing: 4) {
                ForEach(Array(chartData.enumerated()), id: \.offset) { index, dataPoint in
                    let value = getValueForMetric(dataPoint)
                    let maxValue = chartData.map { getValueForMetric($0) }.max() ?? 1
                    let height = maxValue > 0 ? CGFloat(value) / CGFloat(maxValue) * 120 : 20
                    
                    VStack(spacing: 2) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(selectedMetric.color.gradient)
                            .frame(height: max(height, 4))
                            .animation(.spring(response: 0.6, dampingFraction: 0.8), value: selectedMetric)
                        
                        Text("\(Int(value))")
                            .font(.caption2)
                            .foregroundColor(Color.textTertiary)
                    }
                }
            }
            .frame(height: 140)
            
            Text("📊 Showing your \(selectedMetric.rawValue.lowercased()) over the last \(selectedTimeRange.displayName.lowercased())")
                .font(.caption)
                .foregroundColor(Color.textTertiary)
                .multilineTextAlignment(.center)
        }
    }
    
    private func getValueForMetric(_ dataPoint: ChartDataPoint) -> Double {
        switch selectedMetric {
        case .completions: return Double(dataPoint.completions)
        case .streaks: return Double(dataPoint.bestStreak)
        case .consistency: return dataPoint.consistency
        }
    }
    
    private var chartData: [ChartDataPoint] {
        let calendar = Calendar.current
        let endDate = Date()
        let startDate = calendar.date(byAdding: .day, value: -selectedTimeRange.days, to: endDate) ?? endDate
        
        var dataPoints: [ChartDataPoint] = []
        
        // Limit data points to prevent performance issues
        let maxDataPoints = selectedTimeRange == .week ? 7 : (selectedTimeRange == .month ? 30 : 20)
        let stepSize = max(1, selectedTimeRange.days / maxDataPoints)
        
        var currentDate = startDate
        var dayCount = 0
        
        while currentDate <= endDate && dataPoints.count < maxDataPoints {
            if dayCount % stepSize == 0 {
                let dayCompletions = habitManager.getCompletionsForDate(currentDate)
                let dayStreaks = habitManager.getBestStreakForDate(currentDate)
                let dayConsistency = habitManager.getConsistencyForDate(currentDate)
                
                dataPoints.append(ChartDataPoint(
                    date: currentDate,
                    completions: dayCompletions,
                    bestStreak: dayStreaks,
                    consistency: dayConsistency
                ))
            }
            
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate
            dayCount += 1
        }
        
        return dataPoints
    }
    
    private var habitPerformanceSection: some View {
        NotionCard {
            VStack(alignment: .leading, spacing: LayoutConstants.spacingM) {
                Text("Habit Performance")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(Color.textPrimary)
                
                VStack(spacing: LayoutConstants.spacingS) {
                    ForEach(habitManager.habits.prefix(5), id: \.id) { habit in
                        HabitPerformanceRow(habit: habit) {
                            selectedHabit = habit
                        }
                    }
                }
            }
        }
        .slideIn(delay: 0.3)
    }
    
    private var insightsSection: some View {
        VStack(alignment: .leading, spacing: LayoutConstants.spacingM) {
            NotionSectionHeader("Smart Insights", subtitle: "AI-powered recommendations")
            
            VStack(spacing: LayoutConstants.spacingS) {
                ForEach(generatePersonalInsights(), id: \.title) { insight in
                    InsightCard(
                        type: insight.type,
                        title: insight.title,
                        description: insight.description
                    )
                }
            }
        }
        .slideIn(delay: 0.4)
    }
    
    private func generatePersonalInsights() -> [PersonalInsight] {
        var insights: [PersonalInsight] = []
        
        // Simplified insights for now - the ultra-smart system will be added back
        let weeklyRate = habitManager.weeklyCompletionRate
        if weeklyRate > 0.8 {
            insights.append(PersonalInsight(
                type: .positive,
                title: "Outstanding consistency! 🔥",
                description: "You've completed \(Int(weeklyRate * 100))% of your habits this week. You're building incredible momentum!"
            ))
        } else if weeklyRate > 0.6 {
            insights.append(PersonalInsight(
                type: .suggestion,
                title: "Good progress, room to grow 📈",
                description: "At \(Int(weeklyRate * 100))% completion rate, you're doing well. Try focusing on your most important habit first."
            ))
        } else if weeklyRate > 0 {
            insights.append(PersonalInsight(
                type: .warning,
                title: "Let's rebuild momentum 💪",
                description: "This week was tough at \(Int(weeklyRate * 100))%. Start with just one habit tomorrow and build from there."
            ))
        }
        
        if insights.isEmpty {
            insights.append(PersonalInsight(
                type: .positive,
                title: "Every journey starts with one step 🌱",
                description: "You're building healthy habits! Consistency matters more than perfection. Keep going!"
            ))
        }
        
        return insights.prefix(3).map { $0 }
    }
    
    private var habitBreakdownSection: some View {
        NotionCard {
            VStack(alignment: .leading, spacing: LayoutConstants.spacingM) {
                Text("Category Breakdown")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(Color.textPrimary)
                
                VStack(spacing: LayoutConstants.spacingS) {
                    ForEach(HabitCategory.allCases, id: \.self) { category in
                        let count = habitManager.habits.filter { $0.category == category }.count
                        if count > 0 {
                            CategoryBreakdownRow(
                                category: category,
                                count: count,
                                percentage: Double(count) / Double(habitManager.habits.count)
                            )
                        }
                    }
                }
            }
        }
        .slideIn(delay: 0.5)
    }
}

struct PersonalInsight {
    let type: InsightCard.InsightType
    let title: String
    let description: String
}

struct HabitPerformanceRow: View {
    let habit: Habit
    let action: () -> Void
    
    private var completionRate: Double {
        guard habit.totalCompletions > 0 else { return 0 }
        let daysActive = max(1, Calendar.current.numberOfDaysBetween(habit.createdAt, and: Date()))
        return min(1.0, Double(habit.totalCompletions) / Double(daysActive))
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: LayoutConstants.spacingM) {
                // Habit icon
                ZStack {
                    Circle()
                        .fill(habit.category.color.opacity(0.2))
                        .frame(width: 32, height: 32)
                    
                    Image(systemName: habit.iconName)
                        .font(.caption)
                        .foregroundColor(habit.category.color)
                }
                
                // Habit info
                VStack(alignment: .leading, spacing: 2) {
                    Text(habit.name)
                        .font(.body)
                        .fontWeight(.medium)
                        .foregroundColor(Color.textPrimary)
                        .lineLimit(1)
                    
                    Text("\(habit.currentStreak) day streak")
                        .font(.caption)
                        .foregroundColor(Color.textSecondary)
                }
                
                Spacer()
                
                // Performance indicator
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(Int(completionRate * 100))%")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(Color.textPrimary)
                    
                    NotionProgressBar(
                        progress: completionRate,
                        color: habit.category.color,
                        height: 4
                    )
                    .frame(width: 40)
                }
            }
            .padding(.vertical, LayoutConstants.spacingXS)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct InsightCard: View {
    enum InsightType {
        case positive, suggestion, warning
        
        var color: Color {
            switch self {
            case .positive: return .secondary
            case .suggestion: return .primary
            case .warning: return .accent
            }
        }
        
        var icon: String {
            switch self {
            case .positive: return "checkmark.circle.fill"
            case .suggestion: return "lightbulb.fill"
            case .warning: return "exclamationmark.triangle.fill"
            }
        }
    }
    
    let type: InsightType
    let title: String
    let description: String
    
    var body: some View {
        HStack(alignment: .top, spacing: LayoutConstants.spacingM) {
            Image(systemName: type.icon)
                .font(.title3)
                .foregroundColor(type.color)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(Color.textPrimary)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(Color.textSecondary)
                    .lineLimit(2)
            }
            
            Spacer()
        }
        .padding(LayoutConstants.spacingM)
        .background(type.color.opacity(0.05))
        .cornerRadius(LayoutConstants.cornerRadiusMedium)
        .overlay(
            RoundedRectangle(cornerRadius: LayoutConstants.cornerRadiusMedium)
                .stroke(type.color.opacity(0.2), lineWidth: 1)
        )
    }
}

struct CategoryBreakdownRow: View {
    let category: HabitCategory
    let count: Int
    let percentage: Double
    
    var body: some View {
        VStack(spacing: LayoutConstants.spacingXS) {
            HStack {
                HStack(spacing: LayoutConstants.spacingS) {
                    Image(systemName: category.defaultIcon)
                        .font(.caption)
                        .foregroundColor(category.color)
                        .frame(width: 16)
                    
                    Text(category.rawValue.capitalized)
                        .font(.body)
                        .foregroundColor(Color.textPrimary)
                }
                
                Spacer()
                
                HStack(spacing: LayoutConstants.spacingXS) {
                    Text("\(count)")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(Color.textPrimary)
                    
                    Text("(\(Int(percentage * 100))%)")
                        .font(.caption)
                        .foregroundColor(Color.textSecondary)
                }
            }
            
            NotionProgressBar(
                progress: percentage,
                color: category.color,
                height: 6
            )
        }
    }
}

struct HabitDetailInsightsView: View {
    let habit: Habit
    @Environment(\.dismiss) private var dismiss
    @State private var selectedTimeframe: DetailTimeframe = .month
    
    enum DetailTimeframe: String, CaseIterable {
        case week = "Week"
        case month = "Month"
        case quarter = "Quarter"
        case year = "Year"
        
        var days: Int {
            switch self {
            case .week: return 7
            case .month: return 30
            case .quarter: return 90
            case .year: return 365
            }
        }
    }
    
    private var completionRate: Double {
        let calendar = Calendar.current
        let endDate = Date()
        let startDate = calendar.date(byAdding: .day, value: -selectedTimeframe.days, to: endDate) ?? endDate
        
        var totalDays = 0
        var completedDays = 0
        var currentDate = max(startDate, habit.createdAt)
        
        while currentDate <= endDate {
            totalDays += 1
            let hasCompletion = habit.completions.contains { completion in
                calendar.isDate(completion.date, inSameDayAs: currentDate)
            }
            if hasCompletion {
                completedDays += 1
            }
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate
        }
        
        return totalDays > 0 ? Double(completedDays) / Double(totalDays) : 0
    }
    
    private var bestStreak: Int {
        let completions = habit.completions.sorted { $0.date < $1.date }
        guard !completions.isEmpty else { return 0 }
        
        let calendar = Calendar.current
        var maxStreak = 1
        var currentStreak = 1
        
        for i in 1..<completions.count {
            let previousDate = completions[i-1].date
            let currentDate = completions[i].date
            
            let daysBetween = calendar.dateComponents([.day], from: previousDate, to: currentDate).day ?? 0
            
            if daysBetween == 1 {
                currentStreak += 1
                maxStreak = max(maxStreak, currentStreak)
            } else {
                currentStreak = 1
            }
        }
        
        return maxStreak
    }
    
    private var avgCompletionsPerWeek: Double {
        let now = Date()
        let timeInterval = now.timeIntervalSince(habit.createdAt)
        let weeksActive = max(1, timeInterval / (7 * 24 * 60 * 60))
        return Double(habit.totalCompletions) / weeksActive
    }
    
    private var insights: [String] {
        var insights: [String] = []
        
        if completionRate > 0.8 {
            insights.append("🔥 Excellent consistency! You're completing this habit \(Int(completionRate * 100))% of the time.")
        } else if completionRate > 0.5 {
            insights.append("📈 Good progress! Consider what's helping you succeed on your best days.")
        } else {
            insights.append("💪 There's room for improvement. Try breaking this habit into smaller steps.")
        }
        
        if bestStreak > 7 {
            insights.append("🏆 Amazing! Your best streak was \(bestStreak) days. You've proven you can do this consistently.")
        }
        
        if habit.totalCompletions > 50 {
            insights.append("⭐ Milestone reached! You've completed this habit \(habit.totalCompletions) times. That's real progress.")
        }
        
        let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        let recentCompletions = habit.completions.filter { completion in
            completion.date >= weekAgo
        }.count
        
        if recentCompletions >= 5 {
            insights.append("🚀 You're on fire! \(recentCompletions) completions this week shows great momentum.")
        }
        
        return insights
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: LayoutConstants.spacingL) {
                    // Header with habit info
                    VStack(spacing: LayoutConstants.spacingM) {
                        ZStack {
                            Circle()
                                .fill(habit.category.color.opacity(0.2))
                                .frame(width: 80, height: 80)
                            
                            Image(systemName: habit.iconName)
                                .font(.largeTitle)
                                .foregroundColor(habit.category.color)
                        }
                        
                        VStack(spacing: 4) {
                            Text(habit.name)
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(Color.textPrimary)
                            
                            Text(habit.category.rawValue.capitalized)
                                .font(.subheadline)
                                .foregroundColor(Color.textSecondary)
                        }
                    }
                    
                    // Timeframe selector
                    Picker("Timeframe", selection: $selectedTimeframe) {
                        ForEach(DetailTimeframe.allCases, id: \.self) { timeframe in
                            Text(timeframe.rawValue).tag(timeframe)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    .padding(.horizontal, LayoutConstants.horizontalMargin)
                    
                    // Key metrics
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: LayoutConstants.spacingS) {
                        NotionMetricCard(
                            title: "Completion Rate",
                            value: "\(Int(completionRate * 100))%",
                            subtitle: selectedTimeframe.rawValue,
                            icon: "chart.pie.fill",
                            color: habit.category.color,
                            trend: completionRate > 0.7 ? .up : .stable,
                            trendValue: completionRate > 0.7 ? "Great!" : nil
                        )
                        
                        NotionMetricCard(
                            title: "Current Streak",
                            value: "\(habit.currentStreak)",
                            subtitle: "Days",
                            icon: "flame.fill",
                            color: .accent,
                            trend: habit.currentStreak > 3 ? .up : .stable,
                            trendValue: habit.currentStreak > 3 ? "Hot!" : nil
                        )
                        
                        NotionMetricCard(
                            title: "Best Streak",
                            value: "\(bestStreak)",
                            subtitle: "Days",
                            icon: "trophy.fill",
                            color: .secondary,
                            trend: .stable,
                            trendValue: nil
                        )
                        
                        NotionMetricCard(
                            title: "Total",
                            value: "\(habit.totalCompletions)",
                            subtitle: "Completions",
                            icon: "checkmark.circle.fill",
                            color: .purple,
                            trend: .up,
                            trendValue: "+\(habit.totalCompletions)"
                        )
                    }
                    .padding(.horizontal, LayoutConstants.horizontalMargin)
                    
                    // Insights section
                    NotionCard {
                        VStack(alignment: .leading, spacing: LayoutConstants.spacingM) {
                            Text("Personal Insights")
                                .font(.headline)
                                .fontWeight(.semibold)
                                .foregroundColor(Color.textPrimary)
                            
                            VStack(spacing: LayoutConstants.spacingS) {
                                ForEach(Array(insights.enumerated()), id: \.offset) { _, insight in
                                    HStack(alignment: .top, spacing: LayoutConstants.spacingM) {
                                        Text("•")
                                            .font(.body)
                                            .foregroundColor(habit.category.color)
                                        
                                        Text(insight)
                                            .font(.body)
                                            .foregroundColor(Color.textPrimary)
                                        
                                        Spacer()
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, LayoutConstants.horizontalMargin)
                    
                    // Recent activity
                    NotionCard {
                        VStack(alignment: .leading, spacing: LayoutConstants.spacingM) {
                            Text("Recent Activity")
                                .font(.headline)
                                .fontWeight(.semibold)
                                .foregroundColor(Color.textPrimary)
                            
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 7), spacing: 4) {
                                ForEach(0..<21, id: \.self) { dayOffset in
                                    let date = Calendar.current.date(byAdding: .day, value: -dayOffset, to: Date()) ?? Date()
                                    let hasCompletion = habit.completions.contains { completion in
                                        Calendar.current.isDate(completion.date, inSameDayAs: date)
                                    }
                                    
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(hasCompletion ? habit.category.color : Color.surfaceSecondary)
                                        .frame(height: 24)
                                        .overlay(
                                            Text("\(Calendar.current.component(.day, from: date))")
                                                .font(.caption2)
                                                .foregroundColor(hasCompletion ? .black : Color.textTertiary)
                                        )
                                }
                            }
                        }
                    }
                    .padding(.horizontal, LayoutConstants.horizontalMargin)
                }
                .padding(.top, LayoutConstants.spacingL)
            }
            .background(Color.backgroundPrimary)
            .navigationTitle(habit.name)
            
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(Color.primary)
                }
            }
        }
    }
}

struct ChartDataPoint: Identifiable {
    let id = UUID()
    let date: Date
    let completions: Int
    let bestStreak: Int
    let consistency: Double
}

// MARK: - Ultra-Smart Behavioral Analysis System

class UltraSmartBehavioralAnalyzer {
    private let habitManager: HabitManager
    private let calendar = Calendar.current
    
    init(habitManager: HabitManager) {
        self.habitManager = habitManager
    }
    
    @MainActor
    func generateAdvancedInsights() -> [PersonalInsight] {
        var insights: [PersonalInsight] = []
        
        // Advanced Pattern Recognition
        insights.append(contentsOf: analyzeTemporalPatterns())
        insights.append(contentsOf: analyzeBehavioralClusters())
        insights.append(contentsOf: generatePredictiveInsights())
        insights.append(contentsOf: analyzeHabitCorrelations())
        insights.append(contentsOf: generatePersonalizedStrategies())
        insights.append(contentsOf: analyzeMotivationalFactors())
        
        // Add intelligent habit recommendations
        insights.append(contentsOf: generateIntelligentHabitRecommendations())
        
        // Advanced filtering based on insight quality scores
        let qualityRanked = insights
            .map { (insight: $0, score: calculateInsightQualityScore($0)) }
            .sorted { $0.score > $1.score }
            .map { $0.insight }
        
        return Array(qualityRanked.prefix(4))
    }
    
    // MARK: - Temporal Pattern Recognition
    
    @MainActor
    private func analyzeTemporalPatterns() -> [PersonalInsight] {
        var insights: [PersonalInsight] = []
        
        // Analyze day-of-week patterns with ML-style clustering
        let dayPatterns = self.analyzeDayOfWeekPatterns()
        if let strongPattern = findStrongestDayPattern(dayPatterns) {
            insights.append(PersonalInsight(
                type: strongPattern.isPositive ? .positive : .suggestion,
                title: "\(strongPattern.emoji) \(strongPattern.title)",
                description: strongPattern.insight
            ))
        }
        
        // Time-based performance analysis
        if let timeInsight = analyzeTimeBasedPerformance() {
            insights.append(timeInsight)
        }
        
        // Streak vulnerability analysis
        if let vulnerabilityInsight = analyzeStreakVulnerability() {
            insights.append(vulnerabilityInsight)
        }
        
        return insights
    }
    
    @MainActor
    private func analyzeDayOfWeekPatterns() -> [Int: Double] {
        var dayPerformance: [Int: (completed: Int, total: Int)] = [:]
        
        let past30Days = (0..<30).compactMap { 
            calendar.date(byAdding: .day, value: -$0, to: Date()) 
        }
        
        for date in past30Days {
            let dayOfWeek = calendar.component(.weekday, from: date)
            let dayCompletions = habitManager.getCompletionsForDate(date)
            let totalPossible = habitManager.habits.filter { $0.createdAt <= date }.count
            
            if totalPossible > 0 {
                let current = dayPerformance[dayOfWeek] ?? (completed: 0, total: 0)
                dayPerformance[dayOfWeek] = (completed: current.completed + dayCompletions, 
                                           total: current.total + totalPossible)
            }
        }
        
        return dayPerformance.mapValues { data in
            data.total > 0 ? Double(data.completed) / Double(data.total) : 0.0
        }
    }
    
    private func findStrongestDayPattern(_ patterns: [Int: Double]) -> (title: String, insight: String, emoji: String, isPositive: Bool)? {
        guard patterns.count >= 5 else { return nil }
        
        let sortedDays = patterns.sorted { $0.value > $1.value }
        let bestDay = sortedDays.first
        let worstDay = sortedDays.last
        
        guard let best = bestDay, let worst = worstDay, 
              best.value - worst.value > 0.15 else { return nil }
        
        let dayNames = ["", "Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
        let bestDayName = dayNames[best.key]
        let worstDayName = dayNames[worst.key]
        
        if best.value > 0.8 {
            return (
                title: "\(bestDayName) Excellence Detected",
                insight: "Your \(bestDayName) performance (\(Int(best.value * 100))%) is exceptional. This suggests you've found your optimal rhythm on this day. Consider scheduling your most challenging habits on \(bestDayName)s.",
                emoji: "⚡",
                isPositive: true
            )
        } else if worst.value < 0.4 {
            return (
                title: "\(worstDayName) Challenge Pattern",
                insight: "\(worstDayName)s show \(Int(worst.value * 100))% completion rate. Try 'micro-habits' on this day - just 30% of your normal routine to maintain momentum without pressure.",
                emoji: "🎯",
                isPositive: false
            )
        }
        
        return nil
    }
    
    @MainActor
    private func analyzeTimeBasedPerformance() -> PersonalInsight? {
        // Analyze if user has consistent patterns in daily completion timing
        let recentCompletions = habitManager.habits.flatMap { habit in
            habit.completions.suffix(21) // Last 3 weeks
        }
        
        guard recentCompletions.count >= 10 else { return nil }
        
        // Analyze morning vs evening patterns (simplified for now)
        let morningCompletions = recentCompletions.filter { 
            calendar.component(.hour, from: $0.date) < 12
        }.count
        
        let eveningCompletions = recentCompletions.filter {
            calendar.component(.hour, from: $0.date) >= 18
        }.count
        
        if morningCompletions > eveningCompletions * 2 {
            return PersonalInsight(
                type: .positive,
                title: "🌅 Morning Momentum Master",
                description: {
                    let percentage = Int(Double(morningCompletions) / Double(recentCompletions.count) * 100)
                    return "\(percentage)% of your completions happen in the morning. Your brain is primed for habit success early - leverage this power window!"
                }()
            )
        } else if eveningCompletions > morningCompletions * 2 {
            return PersonalInsight(
                type: .suggestion,
                title: "🌙 Evening Habit Optimizer",
                description: {
                    let percentage = Int(Double(eveningCompletions) / Double(recentCompletions.count) * 100)
                    return "You complete \(percentage)% of habits in the evening. Consider habit stacking with your evening routine for maximum success."
                }()
            )
        }
        
        return nil
    }
    
    @MainActor
    private func analyzeStreakVulnerability() -> PersonalInsight? {
        // Advanced streak risk analysis
        let habitsWithStreaks = habitManager.habits.filter { $0.currentStreak > 0 }
        guard !habitsWithStreaks.isEmpty else { return nil }
        
        // Calculate streak coefficient of variation (CV) to detect instability
        let streaks = habitsWithStreaks.map { Double($0.currentStreak) }
        let mean = streaks.reduce(0, +) / Double(streaks.count)
        let squaredDifferences = streaks.map { pow($0 - mean, 2) }
        let variance = squaredDifferences.reduce(0, +) / Double(streaks.count)
        let standardDeviation = sqrt(variance)
        let cv = standardDeviation / mean
        
        if cv > 0.7 { // High variability indicates instability
            let riskHabit = habitsWithStreaks.max { $0.currentStreak < $1.currentStreak }
            if let habit = riskHabit, habit.currentStreak >= 7 {
                return PersonalInsight(
                    type: .warning,
                    title: "⚠️ Streak Vulnerability Alert",
                    description: "Your streak consistency varies significantly. '\(habit.name)' at \(habit.currentStreak) days is at risk. Focus on this habit tomorrow to maintain momentum."
                )
            }
        }
        
        return nil
    }
    
    // MARK: - Behavioral Clustering Analysis
    
    @MainActor
    private func analyzeBehavioralClusters() -> [PersonalInsight] {
        var insights: [PersonalInsight] = []
        
        // Analyze habit success clusters
        if let clusterInsight = identifySuccessfulHabitClusters() {
            insights.append(clusterInsight)
        }
        
        // Analyze behavioral consistency patterns
        if let consistencyInsight = analyzeConsistencyPatterns() {
            insights.append(consistencyInsight)
        }
        
        return insights
    }
    
    @MainActor
    private func identifySuccessfulHabitClusters() -> PersonalInsight? {
        let categoryPerformance = self.calculateCategoryPerformanceMetrics()
        
        guard let bestCategory = categoryPerformance.max(by: { $0.value.score < $1.value.score }),
              bestCategory.value.score > 0.75 else { return nil }
        
        let categoryHabits = habitManager.habits.filter { $0.category == bestCategory.key }
        let avgStreak = categoryHabits.map { $0.currentStreak }.reduce(0, +) / categoryHabits.count
        
        return PersonalInsight(
            type: .positive,
            title: "🔗 \(bestCategory.key.rawValue.capitalized) Synergy Detected",
            description: "Your \(bestCategory.key.rawValue) habits show exceptional synergy (\(Int(bestCategory.value.score * 100))% success rate, \(avgStreak) avg streak). These habits reinforce each other - use this cluster as your foundation."
        )
    }
    
    @MainActor
    private func calculateCategoryPerformanceMetrics() -> [HabitCategory: (score: Double, stability: Double)] {
        var metrics: [HabitCategory: (score: Double, stability: Double)] = [:]
        
        for category in HabitCategory.allCases {
            let categoryHabits = habitManager.habits.filter { $0.category == category }
            guard !categoryHabits.isEmpty else { continue }
            
            let completionRates = categoryHabits.map { habit in
                calculateHabitCompletionRate(habit, days: 14)
            }
            
            let avgScore = completionRates.reduce(0, +) / Double(completionRates.count)
            let squaredDifferences = completionRates.map { pow($0 - avgScore, 2) }
            let variance = squaredDifferences.reduce(0, +) / Double(completionRates.count)
            let stability = 1.0 - sqrt(variance) // Higher stability = less variance
            
            metrics[category] = (score: avgScore, stability: stability)
        }
        
        return metrics
    }
    
    private func calculateHabitCompletionRate(_ habit: Habit, days: Int) -> Double {
        let endDate = Date()
        let startDate = calendar.date(byAdding: .day, value: -days, to: endDate) ?? endDate
        
        var completedDays = 0
        var totalDays = 0
        var currentDate = max(startDate, habit.createdAt)
        
        while currentDate <= endDate {
            totalDays += 1
            let hasCompletion = habit.completions.contains { completion in
                calendar.isDate(completion.date, inSameDayAs: currentDate)
            }
            if hasCompletion {
                completedDays += 1
            }
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate
        }
        
        return totalDays > 0 ? Double(completedDays) / Double(totalDays) : 0
    }
    
    @MainActor
    private func analyzeConsistencyPatterns() -> PersonalInsight? {
        guard habitManager.habits.count >= 3 else { return nil }
        
        // Analyze consistency coefficient across all habits
        let consistencyScores = habitManager.habits.map { habit in
            calculateConsistencyCoefficient(habit)
        }
        
        let avgConsistency = consistencyScores.reduce(0, +) / Double(consistencyScores.count)
        let highConsistencyHabits = consistencyScores.filter { $0 > 0.8 }.count
        
        if Double(highConsistencyHabits) / Double(habitManager.habits.count) > 0.6 {
            return PersonalInsight(
                type: .positive,
                title: "🎯 Consistency Champion",
                description: "\(highConsistencyHabits)/\(habitManager.habits.count) habits show high consistency patterns. Your behavioral reliability is \(Int(avgConsistency * 100))% - this indicates strong self-regulation skills."
            )
        }
        
        return nil
    }
    
    private func calculateConsistencyCoefficient(_ habit: Habit) -> Double {
        let recent21Days = (0..<21).compactMap { 
            calendar.date(byAdding: .day, value: -$0, to: Date()) 
        }.filter { $0 >= habit.createdAt }
        
        guard recent21Days.count >= 7 else { return 0 }
        
        let completionPattern = recent21Days.map { date in
            habit.completions.contains { calendar.isDate($0.date, inSameDayAs: date) } ? 1.0 : 0.0
        }
        
        // Calculate consistency using coefficient of variation (inverse)
        let mean = completionPattern.reduce(0, +) / Double(completionPattern.count)
        let variance = completionPattern.map { pow($0 - mean, 2) }.reduce(0, +) / Double(completionPattern.count)
        
        return mean > 0 ? 1.0 - (sqrt(variance) / mean) : 0
    }
    
    // MARK: - Advanced Predictive Streak Analysis
    
    @MainActor
    private func generatePredictiveInsights() -> [PersonalInsight] {
        var insights: [PersonalInsight] = []
        
        // Advanced streak risk prediction
        if let riskPrediction = predictStreakFailureRisk() {
            insights.append(riskPrediction)
        }
        
        // Predict streak opportunities with probability
        if let streakOpportunity = predictStreakOpportunities() {
            insights.append(streakOpportunity)
        }
        
        // Predict optimal growth windows
        if let growthWindow = predictOptimalGrowthWindow() {
            insights.append(growthWindow)
        }
        
        // Predict recovery strategies for broken streaks
        if let recoveryStrategy = predictRecoveryStrategy() {
            insights.append(recoveryStrategy)
        }
        
        // Predict seasonal patterns
        if let seasonalInsight = predictSeasonalPatterns() {
            insights.append(seasonalInsight)
        }
        
        return insights
    }
    
    @MainActor
    private func predictStreakFailureRisk() -> PersonalInsight? {
        let habitsWithStreaks = habitManager.habits.filter { $0.currentStreak > 0 }
        guard !habitsWithStreaks.isEmpty else { return nil }
        
        // Calculate sophisticated risk factors for each habit
        var riskAnalysis: [(habit: Habit, riskScore: Double, factors: [String])] = []
        
        for habit in habitsWithStreaks {
            let (riskScore, riskFactors) = calculateStreakRisk(for: habit)
            if riskScore > 0.6 { // High risk threshold
                riskAnalysis.append((habit: habit, riskScore: riskScore, factors: riskFactors))
            }
        }
        
        guard let highestRisk = riskAnalysis.max(by: { $0.riskScore < $1.riskScore }) else { return nil }
        
        let riskPercentage = Int(highestRisk.riskScore * 100)
        let topFactors = Array(highestRisk.factors.prefix(2)).joined(separator: " and ")
        
        return PersonalInsight(
            type: .warning,
            title: "⚠️ High Streak Risk Alert",
            description: "'\(highestRisk.habit.name)' has \(riskPercentage)% failure risk in next 3 days due to \(topFactors). Prepare: set lowest viable dose (just 30% effort) to maintain momentum."
        )
    }
    
    @MainActor
    private func calculateStreakRisk(for habit: Habit) -> (riskScore: Double, factors: [String]) {
        var riskScore = 0.0
        var factors: [String] = []
        
        // Factor 1: Recent performance volatility
        let recentPerformance = getRecentPerformancePattern(for: habit, days: 7)
        let volatility = calculateVolatility(recentPerformance)
        if volatility > 0.4 {
            riskScore += 0.3
            factors.append("recent inconsistency")
        }
        
        // Factor 2: Streak length risk (longer streaks = higher pressure)
        if habit.currentStreak > 21 {
            riskScore += 0.2
            factors.append("streak pressure (\(habit.currentStreak) days)")
        }
        
        // Factor 3: Day of week pattern
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: Date()) ?? Date()
        let tomorrowWeekday = calendar.component(.weekday, from: tomorrow)
        let weekdayPerformance = getHabitPerformanceForWeekday(habit, weekday: tomorrowWeekday)
        if weekdayPerformance < 0.5 {
            riskScore += 0.25
            let dayNames = ["", "Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
            factors.append("\(dayNames[tomorrowWeekday]) challenge pattern")
        }
        
        // Factor 4: Category fatigue (too many habits in same category)
        let sameCategoryHabits = habitManager.habits.filter { $0.category == habit.category }.count
        if sameCategoryHabits > 3 {
            riskScore += 0.15
            factors.append("category overload (\(sameCategoryHabits) \(habit.category.rawValue) habits)")
        }
        
        // Factor 5: Recent missed days pattern
        let missedInLast7 = getMissedDaysInPeriod(for: habit, days: 7)
        if missedInLast7 > 2 {
            riskScore += 0.2
            factors.append("\(missedInLast7) missed days recently")
        }
        
        return (min(1.0, riskScore), factors)
    }
    
    private func getRecentPerformancePattern(for habit: Habit, days: Int) -> [Double] {
        let endDate = Date()
        var pattern: [Double] = []
        
        for dayOffset in 0..<days {
            let date = calendar.date(byAdding: .day, value: -dayOffset, to: endDate) ?? endDate
            let completed = habit.completions.contains { calendar.isDate($0.date, inSameDayAs: date) }
            pattern.append(completed ? 1.0 : 0.0)
        }
        
        return pattern.reversed()
    }
    
    private func calculateVolatility(_ performance: [Double]) -> Double {
        guard performance.count > 1 else { return 0 }
        
        let mean = performance.reduce(0, +) / Double(performance.count)
        let variance = performance.map { pow($0 - mean, 2) }.reduce(0, +) / Double(performance.count)
        return sqrt(variance)
    }
    
    private func getHabitPerformanceForWeekday(_ habit: Habit, weekday: Int) -> Double {
        let past4Weeks = (0..<28).compactMap { 
            calendar.date(byAdding: .day, value: -$0, to: Date())
        }.filter { 
            calendar.component(.weekday, from: $0) == weekday && $0 >= habit.createdAt
        }
        
        guard !past4Weeks.isEmpty else { return 0.5 }
        
        let completedDays = past4Weeks.filter { date in
            habit.completions.contains { calendar.isDate($0.date, inSameDayAs: date) }
        }.count
        
        return Double(completedDays) / Double(past4Weeks.count)
    }
    
    private func getMissedDaysInPeriod(for habit: Habit, days: Int) -> Int {
        let endDate = Date()
        let startDate = calendar.date(byAdding: .day, value: -days, to: endDate) ?? endDate
        
        var missedDays = 0
        var currentDate = max(startDate, habit.createdAt)
        
        while currentDate < endDate {
            let hasCompletion = habit.completions.contains { calendar.isDate($0.date, inSameDayAs: currentDate) }
            if !hasCompletion {
                missedDays += 1
            }
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate
        }
        
        return missedDays
    }
    
    @MainActor
    private func predictOptimalGrowthWindow() -> PersonalInsight? {
        // Analyze overall system capacity for growth
        let currentLoad = calculateCognitiveLoad()
        let recentSuccessRate = habitManager.weeklyCompletionRate
        let stabilityScore = calculateSystemStability()
        
        if recentSuccessRate > 0.8 && stabilityScore > 0.7 && currentLoad < 0.6 {
            return PersonalInsight(
                type: .positive,
                title: "📈 Growth Window Detected",
                description: "Optimal conditions for expansion: \(Int(recentSuccessRate * 100))% success rate, high stability. This is your window to add a new habit or increase difficulty. Strike while momentum is strong!"
            )
        } else if recentSuccessRate < 0.6 || stabilityScore < 0.5 {
            return PersonalInsight(
                type: .suggestion,
                title: "🛡️ Consolidation Mode",
                description: "System analysis suggests consolidation over growth. Focus on strengthening existing habits before adding new ones. Stability builds lasting change."
            )
        }
        
        return nil
    }
    
    @MainActor
    private func calculateCognitiveLoad() -> Double {
        let totalHabits = Double(habitManager.habits.count)
        let avgStreak = habitManager.habits.map { Double($0.currentStreak) }.reduce(0, +) / max(1, totalHabits)
        
        // Newer habits require more cognitive load
        let newHabits = habitManager.habits.filter { 
            Date().timeIntervalSince($0.createdAt) < 30 * 24 * 60 * 60 // 30 days
        }.count
        
        let baseLoad = totalHabits / 10.0 // Each habit adds 10% load
        let newHabitPenalty = Double(newHabits) * 0.15 // New habits are more taxing
        let streakBonus = min(0.2, avgStreak / 100.0) // Longer streaks reduce cognitive load
        
        return max(0, min(1, baseLoad + newHabitPenalty - streakBonus))
    }
    
    @MainActor
    private func calculateSystemStability() -> Double {
        let habits = habitManager.habits
        guard !habits.isEmpty else { return 0 }
        
        let stabilityScores = habits.map { habit in
            calculateConsistencyCoefficient(habit)
        }
        
        return stabilityScores.reduce(0, +) / Double(stabilityScores.count)
    }
    
    @MainActor
    private func predictRecoveryStrategy() -> PersonalInsight? {
        // Find recently broken streaks
        let brokenStreakHabits = habitManager.habits.filter { habit in
            habit.currentStreak == 0 && 
            habit.completions.last?.date ?? Date.distantPast > calendar.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        }
        
        guard !brokenStreakHabits.isEmpty else { return nil }
        
        let recentlyBroken = brokenStreakHabits.first!
        let recoveryStrategy = generateRecoveryStrategy(for: recentlyBroken)
        
        return PersonalInsight(
            type: .suggestion,
            title: "🔄 Smart Recovery Protocol",
            description: "'\(recentlyBroken.name)' streak reset detected. Recovery strategy: \(recoveryStrategy). Broken streaks are data, not defeat - bounce back stronger!"
        )
    }
    
    private func generateRecoveryStrategy(for habit: Habit) -> String {
        // Analyze what broke the streak to suggest targeted recovery
        let lastWeekPerformance = getRecentPerformancePattern(for: habit, days: 7)
        let volatility = calculateVolatility(lastWeekPerformance)
        
        if volatility > 0.5 {
            return "Reduce to micro-habit (2-minute version) for 5 days to rebuild confidence"
        } else {
            return "Resume at 50% intensity tomorrow, full intensity in 3 days - you've got this"
        }
    }
    
    @MainActor
    private func predictSeasonalPatterns() -> PersonalInsight? {
        // Simple seasonal analysis (could be more sophisticated with more data)
        let currentMonth = calendar.component(.month, from: Date())
        let monthlyCompletions = getMonthlyCompletionData()
        
        guard monthlyCompletions.count >= 2 else { return nil }
        
        // Find best and worst performing months
        if let bestMonth = monthlyCompletions.max(by: { $0.value < $1.value }),
           let worstMonth = monthlyCompletions.min(by: { $0.value < $1.value }),
           bestMonth.value - worstMonth.value > 0.2 {
            
            let monthNames = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
            let bestMonthName = monthNames[bestMonth.key - 1]
            let worstMonthName = monthNames[worstMonth.key - 1]
            
            if currentMonth == worstMonth.key {
                return PersonalInsight(
                    type: .warning,
                    title: "🍂 Seasonal Challenge Period",
                    description: "Historical data shows \(worstMonthName) is challenging (\(Int(worstMonth.value * 100))% completion vs \(Int(bestMonth.value * 100))% in \(bestMonthName)). Prepare: lower expectations, focus on maintenance."
                )
            }
        }
        
        return nil
    }
    
    @MainActor
    private func getMonthlyCompletionData() -> [Int: Double] {
        var monthlyData: [Int: (completed: Int, total: Int)] = [:]
        
        let past6Months = (0..<180).compactMap { 
            calendar.date(byAdding: .day, value: -$0, to: Date())
        }
        
        for date in past6Months {
            let month = calendar.component(.month, from: date)
            let dayCompletions = habitManager.getCompletionsForDate(date)
            let totalPossible = habitManager.habits.filter { $0.createdAt <= date }.count
            
            if totalPossible > 0 {
                let current = monthlyData[month] ?? (completed: 0, total: 0)
                monthlyData[month] = (completed: current.completed + dayCompletions,
                                    total: current.total + totalPossible)
            }
        }
        
        return monthlyData.mapValues { data in
            data.total > 0 ? Double(data.completed) / Double(data.total) : 0.0
        }
    }
    
    @MainActor
    private func predictStreakOpportunities() -> PersonalInsight? {
        // Find habits close to milestone streaks
        let nearMilestones = habitManager.habits.compactMap { habit -> (habit: Habit, daysToMilestone: Int, milestone: Int)? in
            let milestones = [7, 14, 21, 30, 50, 100]
            for milestone in milestones {
                if habit.currentStreak < milestone && habit.currentStreak >= milestone - 3 {
                    return (habit: habit, daysToMilestone: milestone - habit.currentStreak, milestone: milestone)
                }
            }
            return nil
        }.sorted { $0.daysToMilestone < $1.daysToMilestone }
        
        if let opportunity = nearMilestones.first, opportunity.daysToMilestone <= 2 {
            return PersonalInsight(
                type: .suggestion,
                title: "🚀 Milestone Alert: \(opportunity.milestone)-Day Streak",
                description: "'\(opportunity.habit.name)' is just \(opportunity.daysToMilestone) day\(opportunity.daysToMilestone == 1 ? "" : "s") away from a \(opportunity.milestone)-day milestone! This is a powerful achievement moment - don't let it slip."
            )
        }
        
        return nil
    }
    
    
    // MARK: - Habit Correlation Analysis
    
    @MainActor
    private func analyzeHabitCorrelations() -> [PersonalInsight] {
        var insights: [PersonalInsight] = []
        
        if let correlationInsight = findStrongestHabitCorrelations() {
            insights.append(correlationInsight)
        }
        
        return insights
    }
    
    @MainActor
    private func findStrongestHabitCorrelations() -> PersonalInsight? {
        guard habitManager.habits.count >= 2 else { return nil }
        
        var strongestCorrelation: (habit1: Habit, habit2: Habit, correlation: Double)? = nil
        
        for i in 0..<habitManager.habits.count {
            for j in (i+1)..<habitManager.habits.count {
                let habit1 = habitManager.habits[i]
                let habit2 = habitManager.habits[j]
                
                let correlation = calculateHabitCorrelation(habit1, habit2)
                
                if abs(correlation) > 0.6 && (strongestCorrelation?.correlation ?? 0) < abs(correlation) {
                    strongestCorrelation = (habit1: habit1, habit2: habit2, correlation: correlation)
                }
            }
        }
        
        if let correlation = strongestCorrelation {
            if correlation.correlation > 0.6 {
                return PersonalInsight(
                    type: .positive,
                    title: "🔗 Powerful Habit Synergy",
                    description: "'\(correlation.habit1.name)' and '\(correlation.habit2.name)' show strong positive correlation (\(Int(correlation.correlation * 100))%). When you do one, you're \(Int(correlation.correlation * 100))% more likely to do the other. Use this connection!"
                )
            } else if correlation.correlation < -0.6 {
                return PersonalInsight(
                    type: .warning,
                    title: "⚖️ Habit Conflict Detected",
                    description: "'\(correlation.habit1.name)' and '\(correlation.habit2.name)' show negative correlation. Completing one makes you less likely to complete the other. Consider spacing them apart or examining why they compete."
                )
            }
        }
        
        return nil
    }
    
    private func calculateHabitCorrelation(_ habit1: Habit, _ habit2: Habit) -> Double {
        let past30Days = (0..<30).compactMap { 
            calendar.date(byAdding: .day, value: -$0, to: Date()) 
        }.filter { $0 >= max(habit1.createdAt, habit2.createdAt) }
        
        guard past30Days.count >= 10 else { return 0 }
        
        let pairs = past30Days.map { date in
            (
                habit1.completions.contains { calendar.isDate($0.date, inSameDayAs: date) } ? 1.0 : 0.0,
                habit2.completions.contains { calendar.isDate($0.date, inSameDayAs: date) } ? 1.0 : 0.0
            )
        }
        
        let mean1 = pairs.map { $0.0 }.reduce(0, +) / Double(pairs.count)
        let mean2 = pairs.map { $0.1 }.reduce(0, +) / Double(pairs.count)
        
        let numerator = pairs.map { ($0.0 - mean1) * ($0.1 - mean2) }.reduce(0, +)
        let denominator1 = sqrt(pairs.map { pow($0.0 - mean1, 2) }.reduce(0, +))
        let denominator2 = sqrt(pairs.map { pow($0.1 - mean2, 2) }.reduce(0, +))
        
        guard denominator1 > 0 && denominator2 > 0 else { return 0 }
        
        return numerator / (denominator1 * denominator2)
    }
    
    // MARK: - Personalized Strategies
    
    @MainActor
    private func generatePersonalizedStrategies() -> [PersonalInsight] {
        var insights: [PersonalInsight] = []
        
        if let strategyInsight = generateAdaptiveStrategy() {
            insights.append(strategyInsight)
        }
        
        return insights
    }
    
    @MainActor
    private func generateAdaptiveStrategy() -> PersonalInsight? {
        let totalHabits = habitManager.habits.count
        let completionRate = habitManager.weeklyCompletionRate
        let avgStreak = habitManager.habits.map { $0.currentStreak }.reduce(0, +) / max(1, totalHabits)
        
        // Generate strategy based on user's behavioral profile
        if completionRate > 0.8 && avgStreak > 10 {
            return PersonalInsight(
                type: .positive,
                title: "🏆 Elite Performance: Expansion Mode",
                description: "You're in the top tier (\(Int(completionRate * 100))% completion, \(avgStreak) avg streak). Consider adding a challenging habit or helping others with their journeys. Your consistency is inspiring!"
            )
        } else if completionRate < 0.4 && avgStreak < 3 {
            return PersonalInsight(
                type: .suggestion,
                title: "🎯 Reset Strategy: Foundation Mode",
                description: "Focus mode activated: Choose your #1 habit and commit to just that for 7 days. Master one behavior completely before adding complexity. Simplicity is strength."
            )
        } else if totalHabits > 5 && completionRate < 0.6 {
            return PersonalInsight(
                type: .warning,
                title: "⚡ Optimization Alert: Quality Over Quantity",
                description: "\(totalHabits) habits with \(Int(completionRate * 100))% completion suggests cognitive overload. Consider focusing on your top 3 most impactful habits for better results."
            )
        }
        
        return nil
    }
    
    // MARK: - Advanced Contextual Motivational Analysis
    
    @MainActor
    private func analyzeMotivationalFactors() -> [PersonalInsight] {
        var insights: [PersonalInsight] = []
        
        // Core motivational profile
        if let motivationInsight = identifyMotivationalProfile() {
            insights.append(motivationInsight)
        }
        
        // Contextual motivational messaging
        if let contextualMessage = generateContextualMotivation() {
            insights.append(contextualMessage)
        }
        
        // Psychological state analysis
        if let psychStateInsight = analyzePsychologicalState() {
            insights.append(psychStateInsight)
        }
        
        // Dynamic encouragement based on current challenges
        if let dynamicEncouragement = generateDynamicEncouragement() {
            insights.append(dynamicEncouragement)
        }
        
        return insights
    }
    
    @MainActor
    private func identifyMotivationalProfile() -> PersonalInsight? {
        let profile = calculateDetailedMotivationalProfile()
        
        switch profile.dominantType {
        case .achiever:
            return PersonalInsight(
                type: .positive,
                title: "🏆 Goal-Crushing Achiever (\(Int(profile.confidence * 100))% match)",
                description: "You're driven by accomplishment and milestones. Your \(profile.keyStrength) shows classic achiever patterns. Leverage: set micro-milestones, track metrics, celebrate wins publicly."
            )
        case .competitor:
            return PersonalInsight(
                type: .positive,
                title: "⚔️ Competitive Spirit (\(Int(profile.confidence * 100))% match)",
                description: "You excel with challenge and comparison. Your \(profile.keyStrength) reveals competitive drive. Strategy: habit challenges, leaderboards, or 'beat yesterday' mindset."
            )
        case .connector:
            return PersonalInsight(
                type: .positive,
                title: "🤝 Social Connector (\(Int(profile.confidence * 100))% match)",
                description: "You thrive on social bonds and shared experiences. Your \(profile.keyStrength) shows relationship focus. Power move: find habit buddies or share progress with others."
            )
        case .explorer:
            return PersonalInsight(
                type: .positive,
                title: "🌍 Curious Explorer (\(Int(profile.confidence * 100))% match)",
                description: "You're motivated by novelty and learning. Your \(profile.keyStrength) shows explorer traits. Try: habit variations, new categories, or learning-based habits."
            )
        case .stabilizer:
            return PersonalInsight(
                type: .positive,
                title: "🏠 Steady Stabilizer (\(Int(profile.confidence * 100))% match)",
                description: "You find strength in routine and security. Your \(profile.keyStrength) shows stabilizer patterns. Excellence strategy: consistent timing, predictable patterns, gradual changes."
            )
        }
    }
    
    @MainActor
    private func calculateDetailedMotivationalProfile() -> MotivationalProfile {
        // Analyze multiple behavioral indicators
        let streakConsistency = calculateStreakConsistency()
        let categoryDiversity = calculateCategoryDiversity()
        let completionTiming = analyzeCompletionTimingPatterns()
        let persistenceUnderPressure = calculatePersistenceScore()
        let socialIndicators = analyzeSocialBehaviorPatterns()
        
        // Score each motivational type
        let scores: [MotivationalType: Double] = [
            .achiever: calculateAchieverScore(streakConsistency, persistenceUnderPressure),
            .competitor: calculateCompetitorScore(streakConsistency, persistenceUnderPressure),
            .connector: calculateConnectorScore(socialIndicators, categoryDiversity),
            .explorer: calculateExplorerScore(categoryDiversity, completionTiming),
            .stabilizer: calculateStabilizerScore(completionTiming, streakConsistency)
        ]
        
        let dominantType = scores.max(by: { $0.value < $1.value })?.key ?? .stabilizer
        let confidence = scores[dominantType] ?? 0.5
        let keyStrength = identifyKeyStrength(for: dominantType)
        
        return MotivationalProfile(
            dominantType: dominantType,
            confidence: confidence,
            keyStrength: keyStrength,
            scores: scores
        )
    }
    
    @MainActor
    private func calculateAchieverScore(_ consistency: Double, _ persistence: Double) -> Double {
        let longestStreak = Double(habitManager.longestCurrentStreak)
        let milestoneProximity = habitManager.habits.filter { 
            [7, 14, 21, 30, 50, 100].contains($0.currentStreak) 
        }.count
        
        let streakScore = min(1.0, longestStreak / 30.0) * 0.4
        let milestoneScore = Double(milestoneProximity) / Double(max(1, habitManager.habits.count)) * 0.2
        return (consistency * 0.3 + persistence * 0.3 + streakScore + milestoneScore) / 1.2
    }
    
    @MainActor
    private func calculateCompetitorScore(_ consistency: Double, _ persistence: Double) -> Double {
        let improvementTrend = calculateWeekOverWeekImprovement()
        let highIntensityHabits = habitManager.habits.filter { habit in
            [.fitness, .productivity].contains(habit.category)
        }.count
        
        return (persistence * 0.4 + improvementTrend * 0.3 + consistency * 0.2 + 
               Double(highIntensityHabits) / Double(max(1, habitManager.habits.count)) * 0.3) / 1.2
    }
    
    @MainActor
    private func calculateConnectorScore(_ social: Double, _ diversity: Double) -> Double {
        let relationshipHabits = habitManager.habits.filter {
            [.social].contains($0.category)
        }.count
        
        return (social * 0.5 + diversity * 0.3 + 
               Double(relationshipHabits) / Double(max(1, habitManager.habits.count)) * 0.4) / 1.2
    }
    
    @MainActor
    private func calculateExplorerScore(_ diversity: Double, _ timing: Double) -> Double {
        let recentNewHabits = habitManager.habits.filter {
            Date().timeIntervalSince($0.createdAt) < 30 * 24 * 60 * 60
        }.count
        let learningHabits = habitManager.habits.filter {
            [.learning, .creative].contains($0.category)
        }.count
        
        let newHabitsScore = Double(recentNewHabits) / Double(max(1, habitManager.habits.count)) * 0.4
        let learningScore = Double(learningHabits) / Double(max(1, habitManager.habits.count)) * 0.3
        return (diversity * 0.4 + newHabitsScore + learningScore + timing * 0.1) / 1.2
    }
    
    @MainActor
    private func calculateStabilizerScore(_ timing: Double, _ consistency: Double) -> Double {
        let routineHabits = habitManager.habits.filter {
            [.health, .mindfulness, .personal].contains($0.category)
        }.count
        
        return (timing * 0.4 + consistency * 0.4 + 
               Double(routineHabits) / Double(max(1, habitManager.habits.count)) * 0.3) / 1.1
    }
    
    @MainActor
    private func generateContextualMotivation() -> PersonalInsight? {
        let currentContext = analyzeCurrentContext()
        let motivationalMessage = generateAdaptiveMessage(for: currentContext)
        
        guard let message = motivationalMessage else { return nil }
        
        return PersonalInsight(
            type: message.type,
            title: "🎨 Contextual Motivation: \(message.title)",
            description: message.description
        )
    }
    
    @MainActor
    private func analyzeCurrentContext() -> MotivationalContext {
        let weeklyRate = habitManager.weeklyCompletionRate
        let recentTrend = calculateRecentTrend()
        let systemStress = calculateSystemStress()
        let timeOfWeek = getTimeOfWeekContext()
        
        return MotivationalContext(
            performanceLevel: weeklyRate,
            trendDirection: recentTrend,
            stressLevel: systemStress,
            timeContext: timeOfWeek,
            dominantChallenge: identifyDominantChallenge()
        )
    }
    
    private func generateAdaptiveMessage(for context: MotivationalContext) -> AdaptiveMessage? {
        // Generate contextually appropriate motivational messages
        switch (context.performanceLevel, context.trendDirection, context.stressLevel) {
        case (let perf, .improving, _) where perf > 0.8:
            return AdaptiveMessage(
                type: .positive,
                title: "Peak Performance Momentum",
                description: "You're in the zone with \(Int(perf * 100))% completion and improving trends. This is your sweet spot - trust the process and ride this wave of excellence."
            )
            
        case (let perf, .declining, let stress) where perf < 0.5 && stress > 0.6:
            return AdaptiveMessage(
                type: .warning,
                title: "Compassionate Reset Needed",
                description: "High stress (\(Int(stress * 100))%) is impacting performance. This isn't failure, it's data. Practice self-compassion: choose just ONE habit for the next 3 days."
            )
            
        case (let perf, .stable, let stress) where perf > 0.6 && stress < 0.4:
            return AdaptiveMessage(
                type: .suggestion,
                title: "Expansion Opportunity Zone",
                description: "Stable \(Int(perf * 100))% performance with low stress signals readiness for growth. Consider adding a meaningful challenge or deepening existing habits."
            )
            
        case (let perf, .improving, let stress) where perf < 0.7 && stress < 0.5:
            return AdaptiveMessage(
                type: .positive,
                title: "Recovery Momentum Building",
                description: "Beautiful comeback story emerging: \(Int(perf * 100))% and climbing with manageable stress. You're proving your resilience - stay the course!"
            )
            
        default:
            return generateDefaultContextualMessage(context)
        }
    }
    
    private func generateDefaultContextualMessage(_ context: MotivationalContext) -> AdaptiveMessage {
        if context.timeContext.isWeekend {
            return AdaptiveMessage(
                type: .suggestion,
                title: "Weekend Rhythm Optimization",
                description: "Weekend patterns differ from weekdays. Embrace flexibility while maintaining core habits. Progress isn't perfectionism."
            )
        } else {
            return AdaptiveMessage(
                type: .positive,
                title: "Steady Progress Recognition",
                description: "Every day you show up matters. Your consistency is building compound improvements that will surprise you."
            )
        }
    }
    
    @MainActor
    private func analyzePsychologicalState() -> PersonalInsight? {
        let state = calculatePsychologicalState()
        let intervention = generatePsychologicalIntervention(for: state)
        
        guard let intervention = intervention else { return nil }
        
        return PersonalInsight(
            type: intervention.type,
            title: "🧠 Mindset Insight: \(intervention.title)",
            description: intervention.description
        )
    }
    
    @MainActor
    private func calculatePsychologicalState() -> PsychologicalState {
        let volatility = calculateEmotionalVolatility()
        let perfectionism = calculatePerfectionismScore()
        let resilience = calculateResilienceScore()
        let confidence = calculateConfidenceScore()
        
        return PsychologicalState(
            volatility: volatility,
            perfectionism: perfectionism,
            resilience: resilience,
            confidence: confidence
        )
    }
    
    private func generatePsychologicalIntervention(for state: PsychologicalState) -> AdaptiveMessage? {
        if state.perfectionism > 0.7 {
            return AdaptiveMessage(
                type: .warning,
                title: "Perfectionism Pattern Alert",
                description: "Your all-or-nothing thinking may be sabotaging progress. Try the '2-minute rule': any effort counts as success. Progress beats perfection every time."
            )
        } else if state.resilience < 0.4 {
            return AdaptiveMessage(
                type: .suggestion,
                title: "Resilience Building Mode",
                description: "Focus on bounce-back capacity: when you miss a day, the next day matters most. One miss is data, two is a pattern, three needs intervention."
            )
        } else if state.confidence > 0.8 {
            return AdaptiveMessage(
                type: .positive,
                title: "High Confidence Detected",
                description: "Your self-efficacy is strong (\(Int(state.confidence * 100))%). This is prime time for challenging yourself or helping others on their journey."
            )
        }
        
        return nil
    }
    
    @MainActor
    private func generateDynamicEncouragement() -> PersonalInsight? {
        let challenge = identifyCurrentMajorChallenge()
        let encouragement = generateTargetedEncouragement(for: challenge)
        
        guard let encouragement = encouragement else { return nil }
        
        return PersonalInsight(
            type: encouragement.type,
            title: "🔆 Dynamic Support: \(encouragement.title)",
            description: encouragement.description
        )
    }
    
    @MainActor
    private func identifyCurrentMajorChallenge() -> MajorChallenge {
        let streakRisks = habitManager.habits.filter { $0.currentStreak > 0 }.count
        let recentMisses = habitManager.habits.filter { habit in
            let yesterday = calendar.date(byAdding: .day, value: -1, to: Date()) ?? Date()
            return !habit.completions.contains { calendar.isDate($0.date, inSameDayAs: yesterday) }
        }.count
        
        if Double(recentMisses) / Double(max(1, habitManager.habits.count)) > 0.5 {
            return .multipleHabitFailure
        } else if streakRisks > 2 {
            return .streakMaintenance
        } else if habitManager.habits.count > 6 {
            return .cognitiveOverload
        } else {
            return .motivation
        }
    }
    
    @MainActor
    private func generateTargetedEncouragement(for challenge: MajorChallenge) -> AdaptiveMessage? {
        switch challenge {
        case .multipleHabitFailure:
            return AdaptiveMessage(
                type: .warning,
                title: "System Reset Compassion",
                description: "Multiple habits struggling? This happens to everyone. Choose your #1 habit and nail it for 3 days. Systems thinking: fix the foundation, not everything at once."
            )
        case .streakMaintenance:
            return AdaptiveMessage(
                type: .suggestion,
                title: "Streak Pressure Management",
                description: "Managing multiple streaks is advanced work. Remember: the streak serves you, not vice versa. Focus on the identity you're building, not the number."
            )
        case .cognitiveOverload:
            return AdaptiveMessage(
                type: .warning,
                title: "Simplification Strategy",
                description: "\(habitManager.habits.count) habits may be taxing your mental bandwidth. Elite performers focus ruthlessly. What are your top 3 non-negotiables?"
            )
        case .motivation:
            return AdaptiveMessage(
                type: .positive,
                title: "Motivation Wave Riding",
                description: "Motivation comes in waves - that's normal. Build systems for low-motivation days. You don't need to feel it to do it. Action creates motivation."
            )
        }
    }
    
    // MARK: - Helper Functions for Psychological Analysis
    
    @MainActor
    private func calculateStreakConsistency() -> Double {
        let streaks = habitManager.habits.map { $0.currentStreak }
        guard !streaks.isEmpty else { return 0 }
        
        let mean = Double(streaks.reduce(0, +)) / Double(streaks.count)
        let squaredDifferences = streaks.map { pow(Double($0) - mean, 2) }
        let variance = squaredDifferences.reduce(0, +) / Double(streaks.count)
        
        return max(0, 1 - sqrt(variance) / max(1, mean))
    }
    
    @MainActor
    private func calculateCategoryDiversity() -> Double {
        let categories = Set(habitManager.habits.map { $0.category })
        return Double(categories.count) / Double(HabitCategory.allCases.count)
    }
    
    @MainActor
    private func analyzeCompletionTimingPatterns() -> Double {
        // Simplified timing consistency analysis
        let recentCompletions = habitManager.habits.flatMap { $0.completions.suffix(14) }
        guard recentCompletions.count >= 7 else { return 0.5 }
        
        let hours = recentCompletions.map { calendar.component(.hour, from: $0.date) }
        let hourCounts = Dictionary(grouping: hours, by: { $0 }).mapValues { $0.count }
        let maxCount = hourCounts.values.max() ?? 0
        
        return Double(maxCount) / Double(recentCompletions.count) // Higher = more consistent timing
    }
    
    @MainActor
    private func calculatePersistenceScore() -> Double {
        // Measure ability to maintain habits under pressure
        let weekendRate = habitManager.weekendCompletionRate
        let weekdayRate = habitManager.weekdayCompletionRate
        
        return min(weekendRate / max(0.1, weekdayRate), 1.0) // Weekend persistence relative to weekday
    }
    
    @MainActor
    private func analyzeSocialBehaviorPatterns() -> Double {
        let socialHabits = habitManager.habits.filter { 
            [.social].contains($0.category)
        }.count
        return Double(socialHabits) / Double(max(1, habitManager.habits.count))
    }
    
    @MainActor
    private func calculateWeekOverWeekImprovement() -> Double {
        let thisWeek = habitManager.completionsThisWeek
        let lastWeek = habitManager.completionsPreviousWeek
        
        guard lastWeek > 0 else { return 0.5 }
        return max(0, min(1, Double(thisWeek) / Double(lastWeek) - 1))
    }
    
    private func identifyKeyStrength(for type: MotivationalType) -> String {
        switch type {
        case .achiever: return "milestone completion patterns"
        case .competitor: return "improvement trajectory"
        case .connector: return "relationship-focused habits"
        case .explorer: return "category exploration"
        case .stabilizer: return "timing consistency"
        }
    }
    
    @MainActor
    private func calculateRecentTrend() -> TrendDirection {
        let thisWeek = habitManager.completionsThisWeek
        let lastWeek = habitManager.completionsPreviousWeek
        
        if thisWeek > Int(Double(lastWeek) * 1.1) { return .improving }
        if thisWeek < Int(Double(lastWeek) * 0.9) { return .declining }
        return .stable
    }
    
    @MainActor
    private func calculateSystemStress() -> Double {
        let cognitiveLoad = calculateCognitiveLoad()
        let recentFailures = habitManager.habits.filter { habit in
            let yesterday = calendar.date(byAdding: .day, value: -1, to: Date()) ?? Date()
            return !habit.completions.contains { calendar.isDate($0.date, inSameDayAs: yesterday) }
        }.count
        
        let failureStress = Double(recentFailures) / Double(max(1, habitManager.habits.count))
        return min(1.0, (cognitiveLoad + failureStress) / 2.0)
    }
    
    private func getTimeOfWeekContext() -> TimeContext {
        let weekday = calendar.component(.weekday, from: Date())
        return TimeContext(isWeekend: weekday == 1 || weekday == 7, dayOfWeek: weekday)
    }
    
    @MainActor
    private func identifyDominantChallenge() -> String {
        if habitManager.weeklyCompletionRate < 0.4 { return "low performance" }
        if habitManager.habits.count > 7 { return "too many habits" }
        if habitManager.longestCurrentStreak > 30 { return "streak pressure" }
        return "general maintenance"
    }
    
    @MainActor
    private func calculateEmotionalVolatility() -> Double {
        let last7Days = (0..<7).map { dayOffset in
            let date = calendar.date(byAdding: .day, value: -dayOffset, to: Date()) ?? Date()
            return habitManager.getCompletionsForDate(date)
        }
        
        guard !last7Days.isEmpty else { return 0.5 }
        
        let mean = Double(last7Days.reduce(0, +)) / Double(last7Days.count)
        let variance = last7Days.map { pow(Double($0) - mean, 2) }.reduce(0, +) / Double(last7Days.count)
        
        return min(1.0, sqrt(variance) / max(1.0, mean))
    }
    
    @MainActor
    private func calculatePerfectionismScore() -> Double {
        // Measure all-or-nothing thinking patterns
        let streakBreaks = habitManager.habits.filter { $0.currentStreak == 0 }.count
        let totalHabits = habitManager.habits.count
        
        guard totalHabits > 0 else { return 0.5 }
        
        // High perfectionism = either very high streaks or complete breaks
        let hasLongStreaks = habitManager.habits.filter { $0.currentStreak > 14 }.count
        let extremePattern = Double(streakBreaks + hasLongStreaks) / Double(totalHabits)
        
        return min(1.0, extremePattern)
    }
    
    @MainActor
    private func calculateResilienceScore() -> Double {
        // Measure bounce-back ability after failures
        let habitsWithRecovery = habitManager.habits.filter { habit in
            // Look for patterns of missing -> completing -> maintaining
            let recent = habit.completions.suffix(14)
            return recent.count >= 7 // Has recent activity to analyze
        }.count
        
        return Double(habitsWithRecovery) / Double(max(1, habitManager.habits.count))
    }
    
    @MainActor
    private func calculateConfidenceScore() -> Double {
        let completionRate = habitManager.weeklyCompletionRate
        let streakStability = calculateSystemStability()
        
        return (completionRate + streakStability) / 2.0
    }

// MARK: - Supporting Data Structures for Advanced Motivation

enum MotivationalType {
    case achiever, competitor, connector, explorer, stabilizer
}

struct MotivationalProfile {
    let dominantType: MotivationalType
    let confidence: Double
    let keyStrength: String
    let scores: [MotivationalType: Double]
}

struct MotivationalContext {
    let performanceLevel: Double
    let trendDirection: TrendDirection
    let stressLevel: Double
    let timeContext: TimeContext
    let dominantChallenge: String
}

enum TrendDirection {
    case improving, declining, stable
}

struct TimeContext {
    let isWeekend: Bool
    let dayOfWeek: Int
}

struct AdaptiveMessage {
    let type: InsightCard.InsightType
    let title: String
    let description: String
}

struct PsychologicalState {
    let volatility: Double
    let perfectionism: Double
    let resilience: Double
    let confidence: Double
}

enum MajorChallenge {
    case multipleHabitFailure, streakMaintenance, cognitiveOverload, motivation
}
    
    // MARK: - Intelligent Habit Recommendations
    
    @MainActor
    private func generateIntelligentHabitRecommendations() -> [PersonalInsight] {
        var recommendations: [PersonalInsight] = []
        
        // Only show recommendations if user has established some habits
        guard habitManager.habits.count >= 2 else { return recommendations }
        
        // Analyze current habit portfolio
        let portfolioAnalysis = analyzeHabitPortfolio()
        
        // Generate recommendations based on gaps and strengths
        if let categoryGapRecommendation = recommendBasedOnCategoryGaps(portfolioAnalysis) {
            recommendations.append(categoryGapRecommendation)
        }
        
        if let strengthBasedRecommendation = recommendBasedOnStrengths(portfolioAnalysis) {
            recommendations.append(strengthBasedRecommendation)
        }
        
        if let timingBasedRecommendation = recommendBasedOnTiming() {
            recommendations.append(timingBasedRecommendation)
        }
        
        return recommendations
    }
    
    @MainActor
    private func analyzeHabitPortfolio() -> HabitPortfolioAnalysis {
        let categoryBreakdown = habitManager.getCategoryBreakdown()
        let categoryPerformance = self.calculateCategoryPerformanceMetrics()
        let avgCompletionRate = habitManager.weeklyCompletionRate
        let totalHabits = habitManager.habits.count
        
        return HabitPortfolioAnalysis(
            categoryBreakdown: categoryBreakdown,
            categoryPerformance: categoryPerformance,
            avgCompletionRate: avgCompletionRate,
            totalHabits: totalHabits,
            strongestCategory: categoryPerformance.max(by: { $0.value.score < $1.value.score })?.key,
            weakestCategory: categoryPerformance.min(by: { $0.value.score < $1.value.score })?.key
        )
    }
    
    private func recommendBasedOnCategoryGaps(_ analysis: HabitPortfolioAnalysis) -> PersonalInsight? {
        // Identify missing or underrepresented categories
        let missingCategories = HabitCategory.allCases.filter { category in
            !(analysis.categoryBreakdown.keys.contains(category))
        }
        
        // Recommend based on user's successful patterns
        if let strongCategory = analysis.strongestCategory,
           analysis.categoryPerformance[strongCategory]?.score ?? 0 > 0.7 {
            
            // Find complementary categories
            let recommendations = getComplementaryCategories(for: strongCategory)
                .filter { missingCategories.contains($0) || (analysis.categoryBreakdown[$0] ?? 0) == 0 }
            
            if let recommendedCategory = recommendations.first {
                let habitSuggestion = getSmartHabitSuggestion(for: recommendedCategory, strength: strongCategory)
                
                return PersonalInsight(
                    type: .suggestion,
                    title: "🌱 Smart Growth Opportunity",
                    description: "Your success with \(strongCategory.rawValue) habits (\(Int((analysis.categoryPerformance[strongCategory]?.score ?? 0) * 100))%) suggests you'd excel at \(recommendedCategory.rawValue). Try: '\(habitSuggestion)' - it complements your existing strengths."
                )
            }
        }
        
        return nil
    }
    
    private func recommendBasedOnStrengths(_ analysis: HabitPortfolioAnalysis) -> PersonalInsight? {
        guard let strongCategory = analysis.strongestCategory,
              let performance = analysis.categoryPerformance[strongCategory],
              performance.score > 0.8,
              analysis.totalHabits < 8 else { return nil }
        
        // Suggest advanced habits in their strong category
        let advancedHabit = getAdvancedHabitInCategory(strongCategory)
        
        return PersonalInsight(
            type: .positive,
            title: "🚀 Level Up Your Strengths",
            description: "You've mastered \(strongCategory.rawValue) habits (\(Int(performance.score * 100))% success). Ready for the next level? Try: '\(advancedHabit)' - building on your proven foundation."
        )
    }
    
    @MainActor
    private func recommendBasedOnTiming() -> PersonalInsight? {
        // Analyze when user is most successful and suggest optimal timing for new habits
        let dayPatterns = self.analyzeDayOfWeekPatterns()
        guard let bestDay = dayPatterns.max(by: { $0.value < $1.value }),
              bestDay.value > 0.7 else { return nil }
        
        let dayNames = ["", "Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
        let dayName = dayNames[bestDay.key]
        
        // Suggest a keystone habit for their best day
        let keystoneHabit = getKeystoneHabitRecommendation()
        
        return PersonalInsight(
            type: .suggestion,
            title: "⏰ Perfect Timing Strategy",
            description: "\(dayName)s are your peak performance day (\(Int(bestDay.value * 100))%). Consider adding '\(keystoneHabit)' on \(dayName)s - this keystone habit could trigger positive cascades throughout your week."
        )
    }
    
    private func getComplementaryCategories(for category: HabitCategory) -> [HabitCategory] {
        // Define complementary category relationships
        switch category {
        case .health:
            return [.fitness, .mindfulness, .productivity]
        case .fitness:
            return [.health, .mindfulness]
        case .productivity:
            return [.learning, .mindfulness, .creative]
        case .learning:
            return [.productivity, .creative, .mindfulness]
        case .mindfulness:
            return [.health, .fitness, .social]
        case .social:
            return [.mindfulness, .creative]
        case .creative:
            return [.learning, .social, .productivity]
        case .personal:
            return [.mindfulness, .creative, .social]
        }
    }
    
    private func getSmartHabitSuggestion(for category: HabitCategory, strength: HabitCategory) -> String {
        // Generate contextual habit suggestions based on user's strengths
        switch (category, strength) {
        case (.health, .fitness):
            return "Track daily water intake (8 glasses)"
        case (.mindfulness, .health):
            return "5-minute morning breathing exercise"
        case (.productivity, .learning):
            return "Time-block your top 3 priorities each morning"
        case (.learning, .productivity):
            return "Read 10 pages of a skill-building book daily"
        case (.creative, .learning):
            return "Sketch or write for 15 minutes after learning"
        case (.social, .mindfulness):
            return "Send one thoughtful message to a friend daily"
        default:
            return getDefaultHabitSuggestion(for: category)
        }
    }
    
    private func getAdvancedHabitInCategory(_ category: HabitCategory) -> String {
        switch category {
        case .health:
            return "Track and optimize sleep quality score"
        case .fitness:
            return "Progressive strength training with form focus"
        case .productivity:
            return "Weekly goal review and next week planning"
        case .learning:
            return "Teach someone something you learned this week"
        case .mindfulness:
            return "Loving-kindness meditation for difficult people"
        case .social:
            return "Weekly deep conversation with family member"
        case .creative:
            return "Create something and share it publicly"
        case .personal:
            return "Weekly reflection and identity journaling"
        }
    }
    
    private func getKeystoneHabitRecommendation() -> String {
        // Keystone habits that tend to trigger other positive behaviors
        let keystoneHabits = [
            "20-minute morning walk",
            "Make your bed mindfully",
            "Plan tomorrow tonight before bed",
            "Eat a healthy breakfast without distractions",
            "Write 3 things you're grateful for",
            "Do 5 minutes of deep breathing"
        ]
        
        return keystoneHabits.randomElement() ?? keystoneHabits[0]
    }
    
    private func getDefaultHabitSuggestion(for category: HabitCategory) -> String {
        switch category {
        case .health:
            return "Take 10,000 steps daily"
        case .fitness:
            return "15-minute bodyweight workout"
        case .productivity:
            return "Use Pomodoro technique for focused work"
        case .learning:
            return "Read for 20 minutes before bed"
        case .mindfulness:
            return "10-minute daily meditation"
        case .social:
            return "Call one friend or family member"
        case .creative:
            return "Write in a journal for 10 minutes"
        case .personal:
            return "Reflect on personal values for 5 minutes"
        }
    }
    
    // MARK: - Quality Scoring
    
    private func calculateInsightQualityScore(_ insight: PersonalInsight) -> Double {
        var score = 0.0
        
        // Base score by type
        switch insight.type {
        case .positive: score += 0.8
        case .suggestion: score += 0.9
        case .warning: score += 0.7
        }
        
        // Boost for specific patterns
        if insight.title.contains("Synergy") || insight.title.contains("Correlation") { score += 0.3 }
        if insight.title.contains("Predict") || insight.title.contains("Forecast") { score += 0.4 }
        if insight.title.contains("Elite") || insight.title.contains("Champion") { score += 0.2 }
        if insight.title.contains("Smart Growth") || insight.title.contains("Level Up") { score += 0.35 }
        if insight.title.contains("Perfect Timing") { score += 0.25 }
        if insight.description.count > 100 { score += 0.1 } // More detailed insights
        
        return min(1.0, score)
    }

// MARK: - Supporting Data Structures

struct HabitPortfolioAnalysis {
    let categoryBreakdown: [HabitCategory: Int]
    let categoryPerformance: [HabitCategory: (score: Double, stability: Double)]
    let avgCompletionRate: Double
    let totalHabits: Int
    let strongestCategory: HabitCategory?
    let weakestCategory: HabitCategory?
}
}

extension Habit: Identifiable {}

#Preview {
    AdvancedInsightsView()
        .preferredColorScheme(.dark)
}
