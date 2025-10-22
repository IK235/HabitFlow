import SwiftUI

// MARK: - Schedule Step
struct ScheduleStep: View {
    @Binding var selectedDays: Set<DayOfWeek>
    @Binding var hasReminder: Bool
    @Binding var reminderTime: Date
    @Binding var hasTarget: Bool
    @Binding var targetCount: Int
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: LayoutConstants.spacingL) {
                // Days Selection
                VStack(alignment: .leading, spacing: LayoutConstants.spacingM) {
                    Text("When do you want to do this habit?")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(Color.textPrimary)
                    
                    VStack(spacing: LayoutConstants.spacingS) {
                        // Quick selection buttons
                        HStack(spacing: LayoutConstants.spacingS) {
                            QuickSelectButton(title: "Daily") {
                                selectedDays = Set(DayOfWeek.allCases)
                            }
                            
                            QuickSelectButton(title: "Weekdays") {
                                selectedDays = Set([.monday, .tuesday, .wednesday, .thursday, .friday])
                            }
                            
                            QuickSelectButton(title: "Weekends") {
                                selectedDays = Set([.saturday, .sunday])
                            }
                        }
                        
                        // Day selection grid
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: LayoutConstants.spacingXS) {
                            ForEach(DayOfWeek.allCases, id: \.self) { day in
                                DaySelectionButton(
                                    day: day,
                                    isSelected: selectedDays.contains(day)
                                ) {
                                    if selectedDays.contains(day) {
                                        selectedDays.remove(day)
                                    } else {
                                        selectedDays.insert(day)
                                    }
                                }
                            }
                        }
                    }
                }
                
                // Reminder Section
                VStack(alignment: .leading, spacing: LayoutConstants.spacingM) {
                    HStack {
                        Image(systemName: "bell.fill")
                            .foregroundColor(Color.accent)
                        
                        Text("Reminder")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(Color.textPrimary)
                        
                        Spacer()
                        
                        Toggle("", isOn: $hasReminder)
                            .tint(Color.accent)
                    }
                    
                    if hasReminder {
                        VStack(alignment: .leading, spacing: LayoutConstants.spacingS) {
                            Text("Time")
                                .font(.subheadline)
                                .foregroundColor(Color.textSecondary)

                            DatePicker("Reminder Time",
                                     selection: $reminderTime,
                                     displayedComponents: .hourAndMinute)
                                .datePickerStyle(.graphical)
                                .labelsHidden()
                                .background(Color.surfacePrimary)
                                .cornerRadius(LayoutConstants.cornerRadiusMedium)
                        }
                    }
                }
                
                // Target Section
                VStack(alignment: .leading, spacing: LayoutConstants.spacingM) {
                    HStack {
                        Image(systemName: "target")
                            .foregroundColor(Color.primary)
                        
                        Text("Daily Target")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(Color.textPrimary)
                        
                        Spacer()
                        
                        Toggle("", isOn: $hasTarget)
                            .tint(Color.primary)
                    }
                    
                    if hasTarget {
                        VStack(alignment: .leading, spacing: LayoutConstants.spacingS) {
                            Text("How many times per day?")
                                .font(.subheadline)
                                .foregroundColor(Color.textSecondary)
                            
                            HStack {
                                Button(action: {
                                    if targetCount > 1 { targetCount -= 1 }
                                }) {
                                    Image(systemName: "minus.circle.fill")
                                        .font(.title2)
                                        .foregroundColor(Color.primary)
                                }
                                
                                Spacer()
                                
                                Text("\(targetCount)")
                                    .font(.title)
                                    .fontWeight(.bold)
                                    .foregroundColor(Color.textPrimary)
                                
                                Spacer()
                                
                                Button(action: {
                                    if targetCount < 20 { targetCount += 1 }
                                }) {
                                    Image(systemName: "plus.circle.fill")
                                        .font(.title2)
                                        .foregroundColor(Color.primary)
                                }
                            }
                            .padding(LayoutConstants.spacingM)
                            .background(Color.surfacePrimary)
                            .cornerRadius(LayoutConstants.cornerRadiusMedium)
                        }
                    }
                }
            }
            .padding(.horizontal, LayoutConstants.horizontalMargin)
            .padding(.top, LayoutConstants.spacingL)
        }
    }
}

struct QuickSelectButton: View {
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(Color.primary)
                .padding(.horizontal, LayoutConstants.spacingS)
                .padding(.vertical, LayoutConstants.spacingXS)
                .background(Color.primary.opacity(0.1))
                .cornerRadius(LayoutConstants.cornerRadiusSmall)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct DaySelectionButton: View {
    let day: DayOfWeek
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(day.shortName)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(isSelected ? .black : Color.textPrimary)
                
                Circle()
                    .fill(isSelected ? Color.primary : Color.surfaceSecondary)
                    .frame(width: 8, height: 8)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, LayoutConstants.spacingS)
            .background(isSelected ? Color.primary.opacity(0.1) : Color.surfacePrimary)
            .cornerRadius(LayoutConstants.cornerRadiusMedium)
            .overlay(
                RoundedRectangle(cornerRadius: LayoutConstants.cornerRadiusMedium)
                    .stroke(isSelected ? Color.primary : Color.surfaceSecondary, lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Customize Step
struct CustomizeStep: View {
    @Binding var selectedIcon: String
    @Binding var selectedColor: Color
    @Binding var selectedCategory: HabitCategory
    
    private let iconOptions: [String] = [
        "heart.fill", "star.fill", "flame.fill", "bolt.fill", "leaf.fill",
        "drop.fill", "book.fill", "dumbbell.fill", "gamecontroller.fill", "music.note",
        "paintbrush.fill", "camera.fill", "phone.fill", "envelope.fill", "location.fill",
        "clock.fill", "calendar", "checkmark.circle.fill", "plus.circle.fill", "minus.circle.fill"
    ]
    
    private let colorOptions: [Color] = [
        .health, .productivity, .mindfulness, .social, .learning, .creative, .fitness, .personal,
        .primary, .secondary, .accent, .warning, .purple
    ]
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: LayoutConstants.spacingL) {
                // Icon Selection
                VStack(alignment: .leading, spacing: LayoutConstants.spacingM) {
                    Text("Choose an Icon")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(Color.textPrimary)
                    
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: LayoutConstants.spacingS) {
                        ForEach(iconOptions, id: \.self) { icon in
                            IconSelectionButton(
                                icon: icon,
                                isSelected: selectedIcon == icon,
                                color: selectedColor
                            ) {
                                selectedIcon = icon
                            }
                        }
                    }
                }
                
                // Color Selection
                VStack(alignment: .leading, spacing: LayoutConstants.spacingM) {
                    Text("Choose a Color")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(Color.textPrimary)
                    
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6), spacing: LayoutConstants.spacingS) {
                        ForEach(colorOptions.indices, id: \.self) { index in
                            ColorSelectionButton(
                                color: colorOptions[index],
                                isSelected: selectedColor.toHex() == colorOptions[index].toHex()
                            ) {
                                selectedColor = colorOptions[index]
                            }
                        }
                    }
                }
                
                // Preview
                VStack(alignment: .leading, spacing: LayoutConstants.spacingM) {
                    Text("Preview")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(Color.textPrimary)
                    
                    HStack(spacing: LayoutConstants.spacingM) {
                        ZStack {
                            Circle()
                                .fill(selectedColor)
                                .frame(width: 40, height: 40)
                            
                            Image(systemName: selectedIcon)
                                .font(.title3)
                                .foregroundColor(.black)
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Sample Habit")
                                .font(.headline)
                                .fontWeight(.medium)
                                .foregroundColor(Color.textPrimary)
                            
                            Text(selectedCategory.rawValue.capitalized)
                                .font(.caption)
                                .foregroundColor(selectedColor)
                        }
                        
                        Spacer()
                    }
                    .padding(LayoutConstants.spacingM)
                    .background(Color.surfacePrimary)
                    .cornerRadius(LayoutConstants.cornerRadiusMedium)
                }
            }
            .padding(.horizontal, LayoutConstants.horizontalMargin)
            .padding(.top, LayoutConstants.spacingL)
        }
    }
}

struct IconSelectionButton: View {
    let icon: String
    let isSelected: Bool
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(isSelected ? .black : color)
                .frame(width: 44, height: 44)
                .background(isSelected ? color : Color.surfacePrimary)
                .cornerRadius(LayoutConstants.cornerRadiusMedium)
                .overlay(
                    RoundedRectangle(cornerRadius: LayoutConstants.cornerRadiusMedium)
                        .stroke(isSelected ? color : Color.surfaceSecondary, lineWidth: 1)
                )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct ColorSelectionButton: View {
    let color: Color
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Circle()
                .fill(color)
                .frame(width: 32, height: 32)
                .overlay(
                    Circle()
                        .stroke(Color.textPrimary, lineWidth: isSelected ? 3 : 0)
                )
                .scaleEffect(isSelected ? 1.2 : 1.0)
                .animation(.spring(response: 0.3, dampingFraction: 0.8), value: isSelected)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Review Step
struct ReviewStep: View {
    let habitName: String
    let selectedCategory: HabitCategory
    let selectedDays: Set<DayOfWeek>
    let selectedIcon: String
    let selectedColor: Color
    let hasReminder: Bool
    let reminderTime: Date
    let hasTarget: Bool
    let targetCount: Int
    let notes: String
    
    private var reminderTimeString: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: reminderTime)
    }
    
    private var scheduleString: String {
        if selectedDays.count == 7 {
            return "Daily"
        } else if selectedDays.count == 5 && selectedDays.intersection([.monday, .tuesday, .wednesday, .thursday, .friday]).count == 5 {
            return "Weekdays"
        } else if selectedDays.count == 2 && selectedDays.intersection([.saturday, .sunday]).count == 2 {
            return "Weekends"
        } else {
            return selectedDays.map(\.shortName).sorted().joined(separator: ", ")
        }
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: LayoutConstants.spacingL) {
                // Header
                VStack(alignment: .leading, spacing: LayoutConstants.spacingS) {
                    Text("Review Your Habit")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(Color.textPrimary)
                    
                    Text("Make sure everything looks good before creating your habit.")
                        .font(.body)
                        .foregroundColor(Color.textSecondary)
                }
                
                // Habit Preview Card
                VStack(alignment: .leading, spacing: LayoutConstants.spacingM) {
                    HStack(spacing: LayoutConstants.spacingM) {
                        ZStack {
                            Circle()
                                .fill(selectedColor)
                                .frame(width: 60, height: 60)
                            
                            Image(systemName: selectedIcon)
                                .font(.title2)
                                .foregroundColor(.black)
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(habitName)
                                .font(.title3)
                                .fontWeight(.semibold)
                                .foregroundColor(Color.textPrimary)
                            
                            Text(selectedCategory.rawValue.capitalized)
                                .font(.subheadline)
                                .foregroundColor(selectedColor)
                        }
                        
                        Spacer()
                    }
                    
                    Divider()
                        .background(Color.surfaceSecondary)
                    
                    // Details
                    VStack(alignment: .leading, spacing: LayoutConstants.spacingS) {
                        ReviewDetailRow(
                            icon: "calendar",
                            title: "Schedule",
                            value: scheduleString
                        )
                        
                        if hasReminder {
                            ReviewDetailRow(
                                icon: "bell.fill",
                                title: "Reminder",
                                value: reminderTimeString
                            )
                        }
                        
                        if hasTarget {
                            ReviewDetailRow(
                                icon: "target",
                                title: "Daily Target",
                                value: "\(targetCount) time\(targetCount > 1 ? "s" : "")"
                            )
                        }
                        
                        if !notes.isEmpty {
                            VStack(alignment: .leading, spacing: LayoutConstants.spacingXS) {
                                HStack {
                                    Image(systemName: "note.text")
                                        .font(.caption)
                                        .foregroundColor(Color.textSecondary)
                                    
                                    Text("Notes")
                                        .font(.caption)
                                        .foregroundColor(Color.textSecondary)
                                }
                                
                                Text(notes)
                                    .font(.body)
                                    .foregroundColor(Color.textPrimary)
                                    .padding(LayoutConstants.spacingS)
                                    .background(Color.surfaceSecondary)
                                    .cornerRadius(LayoutConstants.cornerRadiusSmall)
                            }
                        }
                    }
                }
                .padding(LayoutConstants.spacingM)
                .background(Color.surfacePrimary)
                .cornerRadius(LayoutConstants.cornerRadiusLarge)
                
                // Motivational message
                VStack(alignment: .leading, spacing: LayoutConstants.spacingS) {
                    Text("🎯 You're all set!")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(Color.textPrimary)
                    
                    Text("Small consistent actions lead to big changes. You've got this!")
                        .font(.body)
                        .foregroundColor(Color.textSecondary)
                }
                .padding(LayoutConstants.spacingM)
                .background(
                    LinearGradient(
                        colors: [selectedColor.opacity(0.1), selectedColor.opacity(0.05)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(LayoutConstants.cornerRadiusMedium)
                .overlay(
                    RoundedRectangle(cornerRadius: LayoutConstants.cornerRadiusMedium)
                        .stroke(selectedColor.opacity(0.3), lineWidth: 1)
                )
            }
            .padding(.horizontal, LayoutConstants.horizontalMargin)
            .padding(.top, LayoutConstants.spacingL)
        }
    }
}

struct ReviewDetailRow: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(Color.textSecondary)
                .frame(width: 16)
            
            Text(title)
                .font(.body)
                .foregroundColor(Color.textSecondary)
            
            Spacer()
            
            Text(value)
                .font(.body)
                .fontWeight(.medium)
                .foregroundColor(Color.textPrimary)
        }
    }
}