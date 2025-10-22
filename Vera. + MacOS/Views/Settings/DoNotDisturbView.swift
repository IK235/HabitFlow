import SwiftUI

struct DoNotDisturbView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var enableDND = false
    @State private var startTime = Date()
    @State private var endTime = Date()
    @State private var enableWeekends = true
    @State private var emergencyBreakthrough = true
    @State private var showInLockScreen = false
    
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
                        
                        Text("Do Not Disturb")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.textPrimary)
                        
                        Text("Set quiet hours when you don't want to receive habit reminders")
                            .font(.subheadline)
                            .foregroundColor(.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                    
                    // Enable/Disable DND
                    VStack(spacing: LayoutConstants.spacingM) {
                        NotionSectionHeader("Status", subtitle: "Control your quiet time")
                        
                        NotionCard {
                            HStack {
                                Image(systemName: enableDND ? "moon.fill" : "sun.max.fill")
                                    .font(.title2)
                                    .foregroundColor(enableDND ? .purple : .secondary)
                                    .frame(width: 28)
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Do Not Disturb")
                                        .font(.headline)
                                        .fontWeight(.medium)
                                        .foregroundColor(.textPrimary)
                                    
                                    Text(enableDND ? "Quiet hours enabled" : "All notifications allowed")
                                        .font(.caption)
                                        .foregroundColor(.textSecondary)
                                }
                                
                                Spacer()
                                
                                Toggle("", isOn: $enableDND)
                                    .tint(.purple)
                            }
                        }
                    }
                    
                    // Time Settings
                    if enableDND {
                        VStack(spacing: LayoutConstants.spacingM) {
                            NotionSectionHeader("Quiet Hours", subtitle: "When to silence notifications")
                            
                            VStack(spacing: LayoutConstants.spacingS) {
                                DNDTimeCard(
                                    icon: "moon.zzz.fill",
                                    title: "Start Time",
                                    subtitle: "Begin quiet hours",
                                    time: $startTime,
                                    color: .purple
                                )
                                
                                DNDTimeCard(
                                    icon: "sunrise.fill",
                                    title: "End Time",
                                    subtitle: "Resume notifications",
                                    time: $endTime,
                                    color: .secondary
                                )
                            }
                        }
                        
                        // Additional Options
                        VStack(spacing: LayoutConstants.spacingM) {
                            NotionSectionHeader("Options", subtitle: "Customize quiet time behavior")
                            
                            VStack(spacing: LayoutConstants.spacingS) {
                                DNDToggleRow(
                                    icon: "calendar.badge.clock",
                                    title: "Include Weekends",
                                    subtitle: "Apply Do Not Disturb on weekends too",
                                    isEnabled: $enableWeekends,
                                    color: .orange
                                )
                                
                                DNDToggleRow(
                                    icon: "exclamationmark.triangle.fill",
                                    title: "Emergency Breakthrough",
                                    subtitle: "Allow critical streak reminders",
                                    isEnabled: $emergencyBreakthrough,
                                    color: .accent
                                )
                                
                                DNDToggleRow(
                                    icon: "lock.shield.fill",
                                    title: "Show in Lock Screen",
                                    subtitle: "Display quiet time status",
                                    isEnabled: $showInLockScreen,
                                    color: .blue
                                )
                            }
                        }
                        
                        // Preview
                        VStack(spacing: LayoutConstants.spacingM) {
                            NotionSectionHeader("Preview", subtitle: "How it works")
                            
                            NotionCard {
                                VStack(alignment: .leading, spacing: LayoutConstants.spacingS) {
                                    HStack {
                                        Image(systemName: "info.circle.fill")
                                            .font(.title3)
                                            .foregroundColor(.blue)
                                        
                                        Text("During Quiet Hours")
                                            .font(.headline)
                                            .fontWeight(.medium)
                                            .foregroundColor(.textPrimary)
                                    }
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        DNDPreviewRow(
                                            icon: "bell.slash.fill",
                                            text: "Habit reminders are silenced",
                                            isActive: true
                                        )
                                        
                                        DNDPreviewRow(
                                            icon: "flame.fill",
                                            text: "Critical streak alerts still show",
                                            isActive: emergencyBreakthrough
                                        )
                                        
                                        DNDPreviewRow(
                                            icon: "chart.bar.fill",
                                            text: "Weekly reports are postponed",
                                            isActive: true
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
        enableDND = UserDefaults.standard.object(forKey: "enableDND") as? Bool ?? false
        
        // Default quiet hours: 10 PM to 8 AM
        if let startData = UserDefaults.standard.data(forKey: "dndStartTime"),
           let loadedStartTime = try? JSONDecoder().decode(Date.self, from: startData) {
            startTime = loadedStartTime
        } else {
            startTime = Calendar.current.date(bySettingHour: 22, minute: 0, second: 0, of: Date()) ?? Date()
        }
        
        if let endData = UserDefaults.standard.data(forKey: "dndEndTime"),
           let loadedEndTime = try? JSONDecoder().decode(Date.self, from: endData) {
            endTime = loadedEndTime
        } else {
            endTime = Calendar.current.date(bySettingHour: 8, minute: 0, second: 0, of: Date()) ?? Date()
        }
        
        enableWeekends = UserDefaults.standard.object(forKey: "enableWeekendsDND") as? Bool ?? true
        emergencyBreakthrough = UserDefaults.standard.object(forKey: "emergencyBreakthrough") as? Bool ?? true
        showInLockScreen = UserDefaults.standard.object(forKey: "showDNDInLockScreen") as? Bool ?? false
    }
    
    private func saveSettings() {
        UserDefaults.standard.set(enableDND, forKey: "enableDND")
        UserDefaults.standard.set(enableWeekends, forKey: "enableWeekendsDND")
        UserDefaults.standard.set(emergencyBreakthrough, forKey: "emergencyBreakthrough")
        UserDefaults.standard.set(showInLockScreen, forKey: "showDNDInLockScreen")
        
        // Save time objects
        if let startData = try? JSONEncoder().encode(startTime) {
            UserDefaults.standard.set(startData, forKey: "dndStartTime")
        }
        
        if let endData = try? JSONEncoder().encode(endTime) {
            UserDefaults.standard.set(endData, forKey: "dndEndTime")
        }
    }
}

struct DNDTimeCard: View {
    let icon: String
    let title: String
    let subtitle: String
    @Binding var time: Date
    let color: Color
    
    var body: some View {
        NotionCard {
            HStack {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(color)
                    .frame(width: 24)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.headline)
                        .fontWeight(.medium)
                        .foregroundColor(.textPrimary)
                    
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                }
                
                Spacer()
                
                DatePicker("", selection: $time, displayedComponents: .hourAndMinute)
                    .datePickerStyle(.compact)
                    .tint(color)
            }
        }
    }
}

struct DNDToggleRow: View {
    let icon: String
    let title: String
    let subtitle: String
    @Binding var isEnabled: Bool
    let color: Color
    
    var body: some View {
        NotionCard {
            HStack {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(color)
                    .frame(width: 24)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.headline)
                        .fontWeight(.medium)
                        .foregroundColor(.textPrimary)
                    
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                }
                
                Spacer()
                
                Toggle("", isOn: $isEnabled)
                    .tint(color)
            }
        }
    }
}

struct DNDPreviewRow: View {
    let icon: String
    let text: String
    let isActive: Bool
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(isActive ? .secondary : .textTertiary)
                .frame(width: 16)
            
            Text(text)
                .font(.caption)
                .foregroundColor(isActive ? .textSecondary : .textTertiary)
            
            Spacer()
            
            if isActive {
                Image(systemName: "checkmark.circle.fill")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }
}

#Preview {
    DoNotDisturbView()
        .preferredColorScheme(.dark)
}