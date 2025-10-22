import Foundation
import SwiftData
import SwiftUI
import WidgetKit

@MainActor
class HabitManager: ObservableObject {
    static let shared = HabitManager()
    
    @Published var habits: [Habit] = []
    @Published var isLoading = false
    @Published var hasCreatedSampleHabits = false
    
    private let modelContainer: ModelContainer
    private let modelContext: ModelContext
    
    init() {
        do {
            modelContainer = try ModelContainer(for: Habit.self, HabitCompletion.self)
            modelContext = ModelContext(modelContainer)
            hasCreatedSampleHabits = UserDefaults.standard.bool(forKey: "hasCreatedSampleHabits")
            loadHabits()
        } catch {
            fatalError("Failed to initialize model container: \(error)")
        }
    }
    
    // MARK: - Public Methods
    
    func addHabit(_ habit: Habit) {
        // Link habit to local user
        let currentUserId = "local_user"
        print("➕ Adding habit '\(habit.name)' for user: '\(currentUserId)'")
        
        habit.userId = currentUserId
        
        modelContext.insert(habit)
        saveContext()
        
        // Force reload to ensure consistency
        loadHabits()
        objectWillChange.send()
        
        print("✅ Habit added successfully. Total habits: \(habits.count)")
    }
    
    func deleteHabit(_ habit: Habit) {
        modelContext.delete(habit)
        saveContext()
        habits.removeAll { $0.id == habit.id }
        objectWillChange.send()
    }
    
    func deleteAllData() {
        for habit in habits {
            modelContext.delete(habit)
        }
        habits.removeAll()
        saveContext()
        
        // Reset the sample habits flag
        hasCreatedSampleHabits = false
        UserDefaults.standard.set(false, forKey: "hasCreatedSampleHabits")
        
        objectWillChange.send()
    }
    
    
    func toggleHabit(_ habit: Habit, for date: Date = Date()) {
        print("📝 Toggling habit '\(habit.name)' for date: \(date)")
        
        let wasCompleted = habit.isCompletedToday
        habit.toggle(for: date)
        
        // Insert the new completion if it was added
        if !wasCompleted && habit.isCompletedToday {
            if let newCompletion = habit.completions.last {
                modelContext.insert(newCompletion)
            }
        }
        
        saveContext()
        
        // Force UI update by refreshing the habits array
        loadHabits()
        objectWillChange.send()
        
        // Update widgets
        WidgetCenter.shared.reloadAllTimelines()
        
        print("✅ Habit '\(habit.name)' toggled. Total completions: \(habit.totalCompletions), Current streak: \(habit.currentStreak)")
    }
    
    func toggleHabitFromWidget(habitId: String) async {
        guard let uuid = UUID(uuidString: habitId),
              let habit = habits.first(where: { $0.id == uuid }) else { return }
        
        habit.toggle()
        saveContext()
        
        // Reload widgets
        WidgetCenter.shared.reloadAllTimelines()
    }
    
    func refreshData() async {
        isLoading = true
        loadHabits()
        objectWillChange.send()
        isLoading = false
    }
    
    func reloadForUser() {
        // Called when user logs in/out to reload their specific habits
        loadHabits()
        objectWillChange.send()
    }
    
    func createSampleHabits() {
        guard !hasCreatedSampleHabits else { return }
        
        let sampleHabits = [
            Habit(name: "Drink 8 glasses of water", category: .health, scheduledDays: DayOfWeek.allCases),
            Habit(name: "Read for 30 minutes", category: .learning, scheduledDays: DayOfWeek.allCases),
            Habit(name: "Exercise for 30 minutes", category: .fitness, scheduledDays: [.monday, .wednesday, .friday]),
            Habit(name: "Meditate for 10 minutes", category: .mindfulness, scheduledDays: DayOfWeek.allCases),
            Habit(name: "Write in journal", category: .personal, scheduledDays: DayOfWeek.allCases)
        ]
        
        for habit in sampleHabits {
            addHabit(habit)
        }
        
        hasCreatedSampleHabits = true
        UserDefaults.standard.set(true, forKey: "hasCreatedSampleHabits")
    }
    
    // MARK: - Computed Properties
    
    var todaysHabits: [Habit] {
        habits.filter { $0.isScheduledToday && $0.isActive }
    }
    
    var completedTodayHabits: [Habit] {
        todaysHabits.filter(\.isCompletedToday)
    }
    
    var todayCompletionPercentage: Double {
        guard !todaysHabits.isEmpty else { return 0.0 }
        return Double(completedTodayHabits.count) / Double(todaysHabits.count)
    }
    
    var longestCurrentStreak: Int {
        habits.map(\.currentStreak).max() ?? 0
    }
    
    var totalCompletionsThisWeek: Int {
        let weekStart = Calendar.current.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
        return habits.flatMap(\.completions)
            .filter { $0.date >= weekStart }
            .count
    }
    
    var averageDailyCompletions: Double {
        let last7Days = Calendar.current.date(byAdding: .day, value: -7, to: Date())!
        let completions = habits.flatMap(\.completions)
            .filter { $0.date >= last7Days }
        return Double(completions.count) / 7.0
    }
    
    var activeHabitsCount: Int {
        habits.filter(\.isActive).count
    }
    
    var totalLifetimeCompletions: Int {
        habits.reduce(0) { $0 + $1.totalCompletions }
    }
    
    // MARK: - Analytics Methods
    
    func getCompletionData(for days: Int = 7) -> [(Date, Int)] {
        let startDate = Calendar.current.date(byAdding: .day, value: -days, to: Date())!
        var data: [(Date, Int)] = []
        
        for i in 0..<days {
            let date = Calendar.current.date(byAdding: .day, value: i, to: startDate)!
            let completions = habits.flatMap(\.completions)
                .filter { Calendar.current.isDate($0.date, inSameDayAs: date) }
                .count
            data.append((date, completions))
        }
        
        return data
    }
    
    func getCategoryBreakdown() -> [HabitCategory: Int] {
        var breakdown: [HabitCategory: Int] = [:]
        
        for category in HabitCategory.allCases {
            breakdown[category] = habits.filter { $0.category == category && $0.isActive }.count
        }
        
        return breakdown
    }
    
    func getStreakHistory(for habit: Habit) -> [Int] {
        // Return last 30 days of streak data for charting
        var streaks: [Int] = []
        let calendar = Calendar.current
        
        for i in 0..<30 {
            let date = calendar.date(byAdding: .day, value: -i, to: Date())!
            let wasCompleted = habit.completions.contains { calendar.isDate($0.date, inSameDayAs: date) }
            streaks.append(wasCompleted ? 1 : 0)
        }
        
        return streaks.reversed()
    }
    
    // MARK: - Private Methods
    
    private func loadHabits() {
        do {
            let currentUserId = "local_user"
            print("🔄 Loading habits for user: '\(currentUserId)'")
            
            // Load habits for the local user OR habits without user ID (legacy/onboarding habits)
            let descriptor = FetchDescriptor<Habit>(
                predicate: #Predicate { habit in
                    habit.userId == currentUserId || habit.userId.isEmpty
                },
                sortBy: [SortDescriptor(\.createdAt)]
            )
            
            let loadedHabits = try modelContext.fetch(descriptor)
            habits = loadedHabits
            print("📊 Loaded \(habits.count) habits")
            
            // Update user ID for habits that don't have one
            for habit in habits where habit.userId.isEmpty {
                habit.userId = currentUserId
                print("🔗 Linked habit '\(habit.name)' to user")
            }
            saveContext()
            
        } catch {
            print("❌ Failed to load habits: \(error)")
            habits = []
        }
    }
    
    private func saveContext() {
        do {
            try modelContext.save()
        } catch {
            print("Failed to save context: \(error)")
        }
    }
    
    // MARK: - Chart Data Methods
    
    func getCompletionsForDate(_ date: Date) -> Int {
        let calendar = Calendar.current
        var totalCompletions = 0
        
        for habit in habits {
            let completionsOnDate = habit.completions.filter { completion in
                calendar.isDate(completion.date, inSameDayAs: date)
            }.count
            totalCompletions += completionsOnDate
        }
        
        return totalCompletions
    }
    
    func getBestStreakForDate(_ date: Date) -> Int {
        let calendar = Calendar.current
        var bestStreak = 0
        
        for habit in habits {
            var currentStreak = 0
            var checkDate = date
            
            while checkDate >= habit.createdAt {
                let hasCompletion = habit.completions.contains { completion in
                    calendar.isDate(completion.date, inSameDayAs: checkDate)
                }
                
                if hasCompletion {
                    currentStreak += 1
                    checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate) ?? checkDate
                } else {
                    break
                }
            }
            
            bestStreak = max(bestStreak, currentStreak)
        }
        
        return bestStreak
    }
    
    func getConsistencyForDate(_ date: Date) -> Double {
        let calendar = Calendar.current
        guard !habits.isEmpty else { return 0 }
        
        let completedHabits = habits.filter { habit in
            habit.completions.contains { completion in
                calendar.isDate(completion.date, inSameDayAs: date)
            }
        }.count
        
        return Double(completedHabits) / Double(habits.count) * 100
    }
    
    // MARK: - Advanced Analytics
    
    var weeklyCompletionRate: Double {
        let calendar = Calendar.current
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        
        var totalPossible = 0
        var totalCompleted = 0
        
        for habit in habits {
            var currentDate = max(weekAgo, habit.createdAt)
            while currentDate <= Date() {
                totalPossible += 1
                let hasCompletion = habit.completions.contains { completion in
                    calendar.isDate(completion.date, inSameDayAs: currentDate)
                }
                if hasCompletion {
                    totalCompleted += 1
                }
                currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate
            }
        }
        
        return totalPossible > 0 ? Double(totalCompleted) / Double(totalPossible) : 0
    }
    
    var weekendCompletionRate: Double {
        let calendar = Calendar.current
        let thirtyDaysAgo = calendar.date(byAdding: .day, value: -30, to: Date()) ?? Date()
        
        var weekendPossible = 0
        var weekendCompleted = 0
        
        for habit in habits {
            var currentDate = max(thirtyDaysAgo, habit.createdAt)
            while currentDate <= Date() {
                let weekday = calendar.component(.weekday, from: currentDate)
                if weekday == 1 || weekday == 7 { // Sunday or Saturday
                    weekendPossible += 1
                    let hasCompletion = habit.completions.contains { completion in
                        calendar.isDate(completion.date, inSameDayAs: currentDate)
                    }
                    if hasCompletion {
                        weekendCompleted += 1
                    }
                }
                currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate
            }
        }
        
        return weekendPossible > 0 ? Double(weekendCompleted) / Double(weekendPossible) : 0
    }
    
    var weekdayCompletionRate: Double {
        let calendar = Calendar.current
        let thirtyDaysAgo = calendar.date(byAdding: .day, value: -30, to: Date()) ?? Date()
        
        var weekdayPossible = 0
        var weekdayCompleted = 0
        
        for habit in habits {
            var currentDate = max(thirtyDaysAgo, habit.createdAt)
            while currentDate <= Date() {
                let weekday = calendar.component(.weekday, from: currentDate)
                if weekday >= 2 && weekday <= 6 { // Monday to Friday
                    weekdayPossible += 1
                    let hasCompletion = habit.completions.contains { completion in
                        calendar.isDate(completion.date, inSameDayAs: currentDate)
                    }
                    if hasCompletion {
                        weekdayCompleted += 1
                    }
                }
                currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate
            }
        }
        
        return weekdayPossible > 0 ? Double(weekdayCompleted) / Double(weekdayPossible) : 0
    }
    
    var completionsThisWeek: Int {
        let calendar = Calendar.current
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        
        var totalCompletions = 0
        for habit in habits {
            let weekCompletions = habit.completions.filter { completion in
                completion.date >= weekAgo && completion.date <= Date()
            }.count
            totalCompletions += weekCompletions
        }
        
        return totalCompletions
    }
    
    var completionsPreviousWeek: Int {
        let calendar = Calendar.current
        let twoWeeksAgo = calendar.date(byAdding: .day, value: -14, to: Date()) ?? Date()
        let oneWeekAgo = calendar.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        
        var totalCompletions = 0
        for habit in habits {
            let weekCompletions = habit.completions.filter { completion in
                completion.date >= twoWeeksAgo && completion.date < oneWeekAgo
            }.count
            totalCompletions += weekCompletions
        }
        
        return totalCompletions
    }
}