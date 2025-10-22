import SwiftUI

struct HabitsView: View {
    @ObservedObject private var habitManager = HabitManager.shared
    @State private var searchText = ""
    @State private var selectedCategory: HabitCategory?
    
    private var filteredHabits: [Habit] {
        var habits = habitManager.habits.filter(\.isActive)
        
        if !searchText.isEmpty {
            habits = habits.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
        
        if let category = selectedCategory {
            habits = habits.filter { $0.category == category }
        }
        
        return habits.sorted { $0.createdAt > $1.createdAt }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                VStack(spacing: LayoutConstants.spacingM) {
                    // Logo at top center
                    HStack {
                        Spacer()
                        VeraLogo(size: .medium)
                        Spacer()
                    }
                    
                    HStack {
                        Text("My Habits")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.textPrimary)
                        
                        Spacer()
                    }
                    
                    // Search Bar
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.textSecondary)
                        
                        TextField("Search habits...", text: $searchText)
                            .textFieldStyle(PlainTextFieldStyle())
                            .foregroundColor(.textPrimary)
                    }
                    .padding(LayoutConstants.spacingS)
                    .background(Color.surfaceSecondary)
                    .cornerRadius(LayoutConstants.cornerRadiusMedium)
                    
                    // Category Filter
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: LayoutConstants.spacingS) {
                            CategoryFilterChip(
                                title: "All",
                                isSelected: selectedCategory == nil
                            ) {
                                selectedCategory = nil
                            }
                            
                            ForEach(HabitCategory.allCases, id: \.self) { category in
                                CategoryFilterChip(
                                    title: category.rawValue.capitalized,
                                    isSelected: selectedCategory == category,
                                    color: category.color
                                ) {
                                    selectedCategory = selectedCategory == category ? nil : category
                                }
                            }
                        }
                        .padding(.horizontal, LayoutConstants.horizontalMargin)
                    }
                }
                .padding(.horizontal, LayoutConstants.horizontalMargin)
                .padding(.top, LayoutConstants.spacingM)
                
                // Habits List
                ScrollView {
                    LazyVStack(spacing: LayoutConstants.spacingS) {
                        ForEach(filteredHabits, id: \.id) { habit in
                            HabitDetailCard(habit: habit)
                        }
                    }
                    .padding(.horizontal, LayoutConstants.horizontalMargin)
                    .padding(.vertical, LayoutConstants.spacingM)
                }
            }
            .background(Color.backgroundPrimary)
            .navigationTitle("")
        }
    }
}

struct CategoryFilterChip: View {
    let title: String
    let isSelected: Bool
    var color: Color = .primary
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(isSelected ? .black : .textSecondary)
                .padding(.horizontal, LayoutConstants.spacingS)
                .padding(.vertical, LayoutConstants.spacingXS)
                .background(isSelected ? color : Color.surfaceSecondary)
                .cornerRadius(LayoutConstants.cornerRadiusSmall)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct HabitDetailCard: View {
    let habit: Habit
    
    var body: some View {
        VStack(alignment: .leading, spacing: LayoutConstants.spacingS) {
            HStack {
                Image(systemName: habit.iconName)
                    .font(.title3)
                    .foregroundColor(habit.category.color)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(habit.name)
                        .font(.headline)
                        .fontWeight(.medium)
                        .foregroundColor(.textPrimary)
                    
                    Text(habit.category.rawValue.capitalized)
                        .font(.caption)
                        .foregroundColor(habit.category.color)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    if habit.currentStreak > 0 {
                        Text("🔥 \(habit.currentStreak)")
                            .font(.caption)
                            .fontWeight(.semibold)
                    }
                    
                    Text("\(habit.totalCompletions) total")
                        .font(.caption2)
                        .foregroundColor(.textSecondary)
                }
            }
            
            // Schedule
            HStack {
                Text("Schedule:")
                    .font(.caption)
                    .foregroundColor(.textSecondary)
                
                if habit.scheduledDays.count == 7 {
                    Text("Daily")
                        .font(.caption)
                        .foregroundColor(.textPrimary)
                } else {
                    Text(habit.scheduledDays.map(\.shortName).joined(separator: ", "))
                        .font(.caption)
                        .foregroundColor(.textPrimary)
                }
                
                Spacer()
            }
        }
        .padding(LayoutConstants.cardPadding)
        .background(Color.surfacePrimary)
        .cornerRadius(LayoutConstants.cardCornerRadius)
    }
}


#Preview {
    HabitsView()
        .preferredColorScheme(.dark)
}