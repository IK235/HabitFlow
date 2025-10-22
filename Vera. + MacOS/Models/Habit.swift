import Foundation
import SwiftData

@Model
class Habit {
    var id: UUID = UUID()
    var userId: String = "" // Link habits to user accounts
    var name: String
    var category: HabitCategory
    var targetCount: Int? // For countable habits (e.g., 8 glasses of water)
    var scheduledDays: [DayOfWeek] = []
    var reminderTime: Date?
    var isActive: Bool = true
    
    // Progress tracking
    var currentStreak: Int = 0
    var longestStreak: Int = 0
    var totalCompletions: Int = 0
    var lastCompletedDate: Date?
    
    // Analytics
    var averageCompletionTime: TimeInterval?
    var bestTimeToComplete: String? // "Morning", "Afternoon", "Evening"
    var weeklyCompletionRate: Double = 0.0
    
    // Metadata
    var createdAt: Date = Date()
    var color: String
    var iconName: String
    
    // Relationships
    var completions: [HabitCompletion] = []
    
    init(name: String, category: HabitCategory, scheduledDays: [DayOfWeek] = DayOfWeek.allCases, userId: String = "") {
        self.name = name
        self.category = category
        self.scheduledDays = scheduledDays
        self.userId = userId
        self.color = category.color.toHex()
        self.iconName = category.defaultIcon
    }
    
    // Computed properties
    var isCompletedToday: Bool {
        completions.contains { completion in
            Calendar.current.isDate(completion.date, inSameDayAs: Date())
        }
    }
    
    var todayCompletionCount: Int {
        completions.filter { completion in
            Calendar.current.isDate(completion.date, inSameDayAs: Date())
        }.count
    }
    
    var isScheduledToday: Bool {
        scheduledDays.contains(Date().dayOfWeek)
    }
    
    func toggle(for date: Date = Date()) {
        if let existingCompletion = completions.first(where: { 
            Calendar.current.isDate($0.date, inSameDayAs: date) 
        }) {
            // Remove completion
            completions.removeAll { $0.id == existingCompletion.id }
            updateStreak()
        } else {
            // Add completion
            let completion = HabitCompletion(habitId: id, date: date)
            completions.append(completion)
            lastCompletedDate = date
            updateStreak()
        }
        
        // This will sync totalCompletions with completions.count
        updateAnalytics()
    }
    
    private func updateStreak() {
        let sortedCompletions = completions
            .sorted { $0.date > $1.date }
            .map { $0.date }
        
        currentStreak = calculateCurrentStreak(from: sortedCompletions)
        // Only update longestStreak if current is actually longer
        if currentStreak > longestStreak {
            longestStreak = currentStreak
        }
        // If we removed today's completion and currentStreak is 0, don't update longestStreak
    }
    
    private func calculateCurrentStreak(from dates: [Date]) -> Int {
        guard !dates.isEmpty else { return 0 }
        
        let calendar = Calendar.current
        var streak = 0
        var checkDate = Date()
        
        // Start from today and work backwards
        while true {
            let hasCompletionOnDate = dates.contains { calendar.isDate($0, inSameDayAs: checkDate) }
            
            if hasCompletionOnDate {
                streak += 1
                // Move to previous day
                guard let previousDay = calendar.date(byAdding: .day, value: -1, to: checkDate) else { break }
                checkDate = previousDay
            } else {
                // If today has no completion, streak is 0
                // If we're checking yesterday onwards and find a gap, streak ends
                if calendar.isDate(checkDate, inSameDayAs: Date()) {
                    return 0
                } else {
                    break
                }
            }
        }
        
        return streak
    }
    
    private func updateAnalytics() {
        // Sync totalCompletions with actual completions array
        totalCompletions = completions.count
        
        // Calculate average completion time
        let completionTimes = completions.compactMap { completion in
            Calendar.current.component(.hour, from: completion.date)
        }
        
        if !completionTimes.isEmpty {
            let averageHour = completionTimes.reduce(0, +) / completionTimes.count
            bestTimeToComplete = timeOfDayString(for: averageHour)
        }
        
        // Calculate weekly completion rate
        let lastWeek = Calendar.current.date(byAdding: .day, value: -7, to: Date())!
        let recentCompletions = completions.filter { $0.date >= lastWeek }
        let scheduledDaysCount = scheduledDays.count
        weeklyCompletionRate = Double(recentCompletions.count) / Double(scheduledDaysCount)
    }
    
    private func timeOfDayString(for hour: Int) -> String {
        switch hour {
        case 6..<12: return "Morning"
        case 12..<17: return "Afternoon"
        case 17..<22: return "Evening"
        default: return "Night"
        }
    }
}