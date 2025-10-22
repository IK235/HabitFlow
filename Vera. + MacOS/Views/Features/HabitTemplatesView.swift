import SwiftUI

struct HabitTemplatesView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var habitManager = HabitManager.shared
    @StateObject private var subscriptionManager = SubscriptionManager.shared
    @State private var selectedCategory: HabitCategory?
    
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
                        
                        Text("Habit Templates")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.textPrimary)
                        
                        Text("Expert-designed habit routines")
                            .font(.body)
                            .foregroundColor(.textSecondary)
                    }
                    
                    // Category Filter
                    categoryFilter
                    
                    // Templates
                    if subscriptionManager.hasAccess(to: .habitTemplates) {
                        templatesGrid
                    } else {
                        premiumPrompt
                    }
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
    }
    
    private var categoryFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: LayoutConstants.spacingS) {
                HabitCategoryFilterChip(
                    title: "All",
                    isSelected: selectedCategory == nil
                ) {
                    selectedCategory = nil
                }
                
                ForEach(HabitCategory.allCases, id: \.self) { category in
                    HabitCategoryFilterChip(
                        title: category.displayName,
                        isSelected: selectedCategory == category
                    ) {
                        selectedCategory = category
                    }
                }
            }
            .padding(.horizontal, LayoutConstants.horizontalMargin)
        }
    }
    
    private var templatesGrid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: LayoutConstants.spacingM) {
            ForEach(filteredTemplates, id: \.title) { template in
                HabitTemplateCard(template: template) {
                    addHabitsFromTemplate(template)
                }
            }
        }
    }
    
    private var premiumPrompt: some View {
        VStack(spacing: LayoutConstants.spacingL) {
            VStack(spacing: LayoutConstants.spacingM) {
                ZStack {
                    Circle()
                        .fill(Color.accent.opacity(0.15))
                        .frame(width: 80, height: 80)
                    
                    Image(systemName: "doc.text.below.ecg")
                        .font(.largeTitle)
                        .foregroundColor(.accent)
                }
                
                Text("Unlock Habit Templates")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.textPrimary)
                
                Text("Access expert-designed habit routines created by wellness professionals, productivity experts, and successful habit builders.")
                    .font(.body)
                    .foregroundColor(.textSecondary)
                    .multilineTextAlignment(.center)
            }
            
            Button(action: {
                // Show premium paywall
            }) {
                HStack {
                    Image(systemName: "crown.fill")
                    Text("Upgrade to Vera Pro")
                }
                .font(.headline)
                .foregroundColor(.black)
                .padding()
                .background(Color.accent)
                .cornerRadius(LayoutConstants.cornerRadiusMedium)
            }
        }
        .padding(LayoutConstants.spacingXL)
        .background(Color.surfacePrimary)
        .cornerRadius(LayoutConstants.cornerRadiusLarge)
    }
    
    private var filteredTemplates: [HabitTemplate] {
        let templates = availableTemplates
        
        if let category = selectedCategory {
            return templates.filter { $0.category == category }
        }
        
        return templates
    }
    
    private var availableTemplates: [HabitTemplate] {
        [
            HabitTemplate(
                title: "Morning Routine",
                description: "Start your day with intention",
                category: .productivity,
                habits: ["Meditate 10 minutes", "Journal gratitude", "Review daily goals"],
                difficulty: .beginner
            ),
            HabitTemplate(
                title: "Fitness Fundamentals",
                description: "Build a strong foundation",
                category: .fitness,
                habits: ["30-minute workout", "Drink 8 glasses of water", "Track steps"],
                difficulty: .beginner
            ),
            HabitTemplate(
                title: "Mindful Evening",
                description: "Wind down peacefully",
                category: .mindfulness,
                habits: ["Evening meditation", "Read for 30 minutes", "Prepare tomorrow's clothes"],
                difficulty: .intermediate
            ),
            HabitTemplate(
                title: "Productivity Pro",
                description: "Maximize your output",
                category: .productivity,
                habits: ["Plan top 3 priorities", "Time-block calendar", "Review completed tasks"],
                difficulty: .advanced
            ),
            HabitTemplate(
                title: "Creative Flow",
                description: "Nurture your creativity",
                category: .creative,
                habits: ["Morning pages", "Creative practice", "Inspiration collection"],
                difficulty: .intermediate
            ),
            HabitTemplate(
                title: "Health & Wellness",
                description: "Complete lifestyle approach",
                category: .health,
                habits: ["Take vitamins", "Healthy breakfast", "Evening walk", "Early bedtime"],
                difficulty: .beginner
            )
        ]
    }
    
    private func addHabitsFromTemplate(_ template: HabitTemplate) {
        for habitName in template.habits {
            let habit = Habit(
                name: habitName,
                category: template.category,
                scheduledDays: DayOfWeek.allCases,
                userId: "local_user"
            )
            habitManager.addHabit(habit)
        }
        
        HapticManager.shared.success()
        dismiss()
    }
}

struct HabitTemplate {
    let title: String
    let description: String
    let category: HabitCategory
    let habits: [String]
    let difficulty: Difficulty
    
    enum Difficulty: String, CaseIterable {
        case beginner = "Beginner"
        case intermediate = "Intermediate"
        case advanced = "Advanced"
        
        var color: Color {
            switch self {
            case .beginner: return .secondary
            case .intermediate: return .accent
            case .advanced: return .warning
            }
        }
    }
}

struct HabitCategoryFilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(isSelected ? .black : .textSecondary)
                .padding(.horizontal, LayoutConstants.spacingM)
                .padding(.vertical, LayoutConstants.spacingS)
                .background(isSelected ? Color.accent : Color.surfaceSecondary)
                .cornerRadius(LayoutConstants.cornerRadiusSmall)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct HabitTemplateCard: View {
    let template: HabitTemplate
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: LayoutConstants.spacingM) {
                // Header
                VStack(alignment: .leading, spacing: LayoutConstants.spacingS) {
                    HStack {
                        Text(template.title)
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(.textPrimary)
                        
                        Spacer()
                        
                        Text(template.difficulty.rawValue)
                            .font(.caption2)
                            .fontWeight(.bold)
                            .foregroundColor(.black)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(template.difficulty.color)
                            .cornerRadius(4)
                    }
                    
                    Text(template.description)
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                }
                
                // Habits preview
                VStack(alignment: .leading, spacing: LayoutConstants.spacingXS) {
                    ForEach(template.habits.prefix(3), id: \.self) { habit in
                        HStack(spacing: LayoutConstants.spacingXS) {
                            Image(systemName: "circle")
                                .font(.caption2)
                                .foregroundColor(template.category.color)
                            
                            Text(habit)
                                .font(.caption)
                                .foregroundColor(.textSecondary)
                                .lineLimit(1)
                        }
                    }
                    
                    if template.habits.count > 3 {
                        Text("+ \(template.habits.count - 3) more")
                            .font(.caption2)
                            .foregroundColor(.textTertiary)
                    }
                }
                
                Spacer()
                
                // Add button
                HStack {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(.accent)
                    
                    Text("Add Template")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.accent)
                    
                    Spacer()
                }
            }
            .padding(LayoutConstants.spacingM)
            .background(Color.surfacePrimary)
            .cornerRadius(LayoutConstants.cornerRadiusMedium)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    HabitTemplatesView()
        .preferredColorScheme(.dark)
}