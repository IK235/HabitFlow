import SwiftUI

struct TimeTrackingView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var enableTimeTracking = true
    @State private var trackCompletionTime = true
    @State private var trackHabitDuration = false
    @State private var showTimeInInsights = true
    @State private var reminderBeforeDeadline = true
    @State private var deadlineBuffer: Int = 30 // minutes
    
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
                        
                        Text("Time Tracking")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.textPrimary)
                        
                        Text("Analyze when and how long you spend on habits")
                            .font(.subheadline)
                            .foregroundColor(.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                    
                    // Premium Banner
                    NotionCard(showShadow: true) {
                        HStack {
                            VStack(alignment: .leading, spacing: LayoutConstants.spacingXS) {
                                HStack {
                                    Image(systemName: "crown.fill")
                                        .font(.title3)
                                        .foregroundColor(.accent)
                                    
                                    Text("Vera Pro Feature")
                                        .font(.headline)
                                        .fontWeight(.bold)
                                        .foregroundColor(.accent)
                                }
                                
                                Text("Advanced time tracking and analytics")
                                    .font(.subheadline)
                                    .foregroundColor(.textSecondary)
                            }
                            
                            Spacer()
                            
                            Image(systemName: "timer.circle.fill")
                                .font(.largeTitle)
                                .foregroundColor(.accent)
                        }
                    }
                    
                    // Tracking Options
                    VStack(spacing: LayoutConstants.spacingM) {
                        NotionSectionHeader("Tracking Features", subtitle: "What to track")
                        
                        VStack(spacing: LayoutConstants.spacingS) {
                            TimeTrackingToggleRow(
                                icon: "clock.fill",
                                title: "Enable Time Tracking",
                                subtitle: "Track completion times for habits",
                                isEnabled: $enableTimeTracking,
                                color: .blue
                            )
                            
                            TimeTrackingToggleRow(
                                icon: "stopwatch.fill",
                                title: "Track Completion Time",
                                subtitle: "When you complete each habit",
                                isEnabled: $trackCompletionTime,
                                color: .secondary,
                                isDisabled: !enableTimeTracking
                            )
                            
                            TimeTrackingToggleRow(
                                icon: "hourglass.fill",
                                title: "Track Duration",
                                subtitle: "How long habits take to complete",
                                isEnabled: $trackHabitDuration,
                                color: .purple,
                                isDisabled: !enableTimeTracking
                            )
                        }
                    }
                    
                    // Analytics Options
                    if enableTimeTracking {
                        VStack(spacing: LayoutConstants.spacingM) {
                            NotionSectionHeader("Analytics", subtitle: "How to use the data")
                            
                            VStack(spacing: LayoutConstants.spacingS) {
                                TimeTrackingToggleRow(
                                    icon: "chart.line.uptrend.xyaxis",
                                    title: "Show in Insights",
                                    subtitle: "Display time data in analytics",
                                    isEnabled: $showTimeInInsights,
                                    color: .orange
                                )
                                
                                TimeTrackingToggleRow(
                                    icon: "bell.circle.fill",
                                    title: "Deadline Reminders",
                                    subtitle: "Remind before optimal completion time",
                                    isEnabled: $reminderBeforeDeadline,
                                    color: .red
                                )
                                
                                if reminderBeforeDeadline {
                                    TimeBufferCard(
                                        deadlineBuffer: $deadlineBuffer
                                    )
                                }
                            }
                        }
                    }
                    
                    // Insights Preview
                    if enableTimeTracking {
                        VStack(spacing: LayoutConstants.spacingM) {
                            NotionSectionHeader("Insights Preview", subtitle: "What you'll see")
                            
                            NotionCard {
                                VStack(alignment: .leading, spacing: LayoutConstants.spacingM) {
                                    Text("Time Analytics")
                                        .font(.headline)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.textPrimary)
                                    
                                    VStack(spacing: LayoutConstants.spacingS) {
                                        TimeInsightRow(
                                            title: "Best Time to Exercise",
                                            value: "Morning (7:30 AM)",
                                            color: .secondary
                                        )
                                        
                                        TimeInsightRow(
                                            title: "Average Reading Time",
                                            value: "23 minutes",
                                            color: .blue
                                        )
                                        
                                        TimeInsightRow(
                                            title: "Most Productive Day",
                                            value: "Tuesday",
                                            color: .purple
                                        )
                                    }
                                }
                            }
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
                        saveSettings()
                        dismiss()
                    }
                    .foregroundColor(.primary)
                    .fontWeight(.semibold)
                }
            }
        }
        .onAppear {
            loadSettings()
        }
    }
    
    private func loadSettings() {
        enableTimeTracking = UserDefaults.standard.object(forKey: "enableTimeTracking") as? Bool ?? true
        trackCompletionTime = UserDefaults.standard.object(forKey: "trackCompletionTime") as? Bool ?? true
        trackHabitDuration = UserDefaults.standard.object(forKey: "trackHabitDuration") as? Bool ?? false
        showTimeInInsights = UserDefaults.standard.object(forKey: "showTimeInInsights") as? Bool ?? true
        reminderBeforeDeadline = UserDefaults.standard.object(forKey: "reminderBeforeDeadline") as? Bool ?? true
        deadlineBuffer = UserDefaults.standard.object(forKey: "deadlineBuffer") as? Int ?? 30
    }
    
    private func saveSettings() {
        UserDefaults.standard.set(enableTimeTracking, forKey: "enableTimeTracking")
        UserDefaults.standard.set(trackCompletionTime, forKey: "trackCompletionTime")
        UserDefaults.standard.set(trackHabitDuration, forKey: "trackHabitDuration")
        UserDefaults.standard.set(showTimeInInsights, forKey: "showTimeInInsights")
        UserDefaults.standard.set(reminderBeforeDeadline, forKey: "reminderBeforeDeadline")
        UserDefaults.standard.set(deadlineBuffer, forKey: "deadlineBuffer")
    }
}

struct TimeTrackingToggleRow: View {
    let icon: String
    let title: String
    let subtitle: String
    @Binding var isEnabled: Bool
    let color: Color
    var isDisabled: Bool = false
    
    var body: some View {
        NotionCard {
            HStack {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(isDisabled ? .textTertiary : color)
                    .frame(width: 24)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.headline)
                        .fontWeight(.medium)
                        .foregroundColor(isDisabled ? .textTertiary : .textPrimary)
                    
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(isDisabled ? .textTertiary : .textSecondary)
                }
                
                Spacer()
                
                Toggle("", isOn: $isEnabled)
                    .tint(color)
                    .disabled(isDisabled)
            }
        }
    }
}

struct TimeBufferCard: View {
    @Binding var deadlineBuffer: Int
    
    var body: some View {
        NotionCard {
            VStack(spacing: LayoutConstants.spacingM) {
                HStack {
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.title3)
                        .foregroundColor(.orange)
                        .frame(width: 24)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Reminder Buffer")
                            .font(.headline)
                            .fontWeight(.medium)
                            .foregroundColor(.textPrimary)
                        
                        Text("Minutes before optimal time")
                            .font(.caption)
                            .foregroundColor(.textSecondary)
                    }
                    
                    Spacer()
                    
                    Text("\(deadlineBuffer) min")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.orange)
                }
                
                Slider(
                    value: Binding(
                        get: { Double(deadlineBuffer) },
                        set: { deadlineBuffer = Int($0) }
                    ),
                    in: 5...120,
                    step: 5
                )
                .tint(.orange)
            }
        }
    }
}

struct TimeInsightRow: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.textSecondary)
            
            Spacer()
            
            Text(value)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.textPrimary)
        }
    }
}

#Preview {
    TimeTrackingView()
        .preferredColorScheme(.dark)
}