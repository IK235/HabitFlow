import SwiftUI
import SwiftData

struct HomeView: View {
    @ObservedObject private var habitManager = HabitManager.shared
    @State private var showingAddHabit = false
    @State private var showingCelebration = false
    @State private var currentDate = Date()
    @State private var lastCompletionCheck = Date()
    
    private var todaysHabits: [Habit] {
        habitManager.todaysHabits
    }
    
    private var completedHabits: [Habit] {
        habitManager.completedTodayHabits
    }
    
    private var completionPercentage: Double {
        habitManager.todayCompletionPercentage
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: LayoutConstants.spacingL) {
                    // Header with date and greeting
                    HeaderView(
                        currentDate: currentDate,
                        completionPercentage: completionPercentage
                    )
                    
                    // Daily Progress Ring
                    DailyProgressRing(
                        completed: completedHabits.count,
                        total: todaysHabits.count,
                        percentage: completionPercentage
                    )
                    
                    // Today's Habits List
                    TodaysHabitsSection(
                        habits: todaysHabits,
                        onHabitToggle: { habit in
                            toggleHabit(habit)
                        },
                        onHabitDelete: { habit in
                            deleteHabit(habit)
                        },
                        showingAddHabit: $showingAddHabit
                    )
                    
                    // Quick Stats
                    QuickStatsSection(
                        currentStreak: habitManager.longestCurrentStreak,
                        totalCompleted: habitManager.totalCompletionsThisWeek,
                        averageDaily: habitManager.averageDailyCompletions
                    )
                    
                    // Motivational Message
                    if completionPercentage >= 1.0 {
                        CelebrationMessage()
                    } else if completionPercentage >= 0.5 {
                        EncouragementMessage()
                    }
                }
                .padding(.horizontal, LayoutConstants.horizontalMargin)
            }
            .background(Color.backgroundPrimary)
            .refreshable {
                await refreshData()
            }
        }
        .sheet(isPresented: $showingAddHabit) {
            SimpleAddHabitView()
        }
        .overlay {
            if showingCelebration {
                CompletionCelebrationView(isPresented: $showingCelebration)
            }
        }
        .onAppear {
            // Create sample habits if none exist
            if habitManager.habits.isEmpty {
                habitManager.createSampleHabits()
            }
        }
    }
    
    private func toggleHabit(_ habit: Habit) {
        let wasCompleted = habit.isCompletedToday
        
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            habitManager.toggleHabit(habit, for: currentDate)
        }
        
        // Premium haptic feedback based on action
        if !wasCompleted {
            // Just completed the habit
            HapticManager.shared.habitCompleted()
            
            // Check if all habits are now completed
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                checkForCompletionCelebration()
            }
            
            // Special celebration for streak milestones
            let newStreak = habit.currentStreak + 1
            if newStreak > 0 && newStreak % 7 == 0 {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    HapticManager.shared.celebration()
                }
            } else if newStreak > 0 && newStreak % 3 == 0 {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                    HapticManager.shared.achievement()
                }
            }
        } else {
            // Uncompleted the habit
            HapticManager.shared.softSelection()
        }
    }
    
    private func checkForCompletionCelebration() {
        let allCompleted = completionPercentage >= 1.0 && !todaysHabits.isEmpty
        let hasntCelebratedToday = !Calendar.current.isDate(lastCompletionCheck, inSameDayAs: Date())
        
        if allCompleted && (hasntCelebratedToday || !showingCelebration) {
            lastCompletionCheck = Date()
            showingCelebration = true
        }
    }
    
    private func refreshData() async {
        await habitManager.refreshData()
    }
    
    private func deleteHabit(_ habit: Habit) {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            habitManager.deleteHabit(habit)
        }
        
        // Haptic feedback
        HapticManager.shared.success()
    }
}

struct HeaderView: View {
    let currentDate: Date
    let completionPercentage: Double
    
    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 0..<12: return "Good morning"
        case 12..<17: return "Good afternoon"
        default: return "Good evening"
        }
    }
    
    private var dateString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMMM d"
        return formatter.string(from: currentDate)
    }
    
    var body: some View {
        VStack(spacing: LayoutConstants.spacingM) {
            // Logo at top center
            HStack {
                Spacer()
                VeraLogo(size: .medium)
                Spacer()
            }
            
            // Greeting and date row
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(greeting)
                        .font(.subheadline)
                        .foregroundColor(.textSecondary)
                    
                    Text(dateString)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.textPrimary)
                }
                
                Spacer()
                
                // Mini completion indicator
                HStack(spacing: 4) {
                    Text("\(Int(completionPercentage * 100))%")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.textPrimary)
                    
                    Circle()
                        .fill(completionPercentage >= 1.0 ? .secondary : .primary)
                        .frame(width: 8, height: 8)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.surfaceSecondary)
                .cornerRadius(8)
            }
        }
        .padding(.top, LayoutConstants.spacingM)
    }
}

struct DailyProgressRing: View {
    let completed: Int
    let total: Int
    let percentage: Double
    
    @State private var animatedPercentage: Double = 0
    
    var body: some View {
        VStack(spacing: LayoutConstants.spacingM) {
            ZStack {
                Circle()
                    .stroke(Color.surfacePrimary, lineWidth: 12)
                    .frame(width: 140, height: 140)

                Circle()
                    .trim(from: 0, to: percentage)
                    .stroke(Color.primary, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                    .frame(width: 140, height: 140)
                    .rotationEffect(.degrees(-90))

                VStack(spacing: 4) {
                    Text("\(completed)")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.textPrimary)
                    Text("of \(total)")
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                }
            }
            
            Text(completed == total && total > 0 ? "Perfect day! 🎉" : "Keep going! 💪")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(completed == total && total > 0 ? .secondary : .textSecondary)
                .animation(.spring(response: 0.5, dampingFraction: 0.8), value: completed)
        }
    }
}

#Preview {
    HomeView()
        .preferredColorScheme(.dark)
}