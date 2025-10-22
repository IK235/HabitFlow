
import SwiftUI
import StoreKit

struct SettingsView: View {
    @StateObject private var subscriptionManager = SubscriptionManager.shared
    @StateObject private var notificationManager = NotificationManager.shared
    @StateObject private var cloudSyncManager = CloudSyncManager.shared
    @State private var showingPaywall = false
    @State private var showingExportOptions = false
    @State private var showingDeleteConfirmation = false
    @State private var showingFocusMode = false
    @State private var showingGamification = false
    @State private var showingHabitTemplates = false
    @State private var showingPremiumThemes = false
    @State private var showingReminderSettings = false
    @State private var showingWeekStartPicker = false
    @State private var showingAppIconPicker = false
    @State private var showingGoalsSettings = false
    @State private var showingTimeTracking = false
    @State private var showingDNDSettings = false
    @State private var selectedWeekStart: DayOfWeek = .monday
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: LayoutConstants.spacingXL) {
                    // Header with logo
                    VStack(spacing: LayoutConstants.spacingM) {
                        HStack {
                            Spacer()
                            VeraLogo(size: .medium)
                            Spacer()
                        }
                        
                        Text("Settings")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.textPrimary)
                    }
                    
                    // Subscription Section
                    subscriptionSection
                    
                    // Preferences Section
                    preferencesSection
                    
                    // Data Section
                    dataSection
                    
                    // Productivity Section
                    productivitySection
                    
                    // Support Section
                    supportSection
                    
                    // About Section
                    aboutSection
                    
                    // Danger Zone
                    dangerZoneSection
                }
                .padding(.horizontal, LayoutConstants.horizontalMargin)
                .padding(.vertical, LayoutConstants.spacingL)
            }
            .background(Color.backgroundPrimary)
            .navigationBarHidden(true)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(Color.primary)
                }
            }
        }
        .sheet(isPresented: $showingPaywall) {
            PremiumPaywallView()
        }
        .sheet(isPresented: $showingExportOptions) {
            DataExportView()
        }
        .sheet(isPresented: $showingFocusMode) {
            FocusModeView()
        }
        .sheet(isPresented: $showingGamification) {
            GamificationView()
        }
        .sheet(isPresented: $showingHabitTemplates) {
            HabitTemplatesView()
        }
        .sheet(isPresented: $showingPremiumThemes) {
            PremiumThemesView()
        }
        .sheet(isPresented: $showingReminderSettings) {
            ReminderSettingsView()
        }
        .sheet(isPresented: $showingWeekStartPicker) {
            WeekStartPickerView(selectedWeekStart: $selectedWeekStart)
        }
        .sheet(isPresented: $showingAppIconPicker) {
            AppIconPickerView()
        }
        .sheet(isPresented: $showingGoalsSettings) {
            GoalsSettingsView()
        }
        .sheet(isPresented: $showingTimeTracking) {
            TimeTrackingView()
        }
        .sheet(isPresented: $showingDNDSettings) {
            DoNotDisturbView()
        }
        .alert("Delete All Data", isPresented: $showingDeleteConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                deleteAllData()
            }
        } message: {
            Text("This will permanently delete all your habits and data. This action cannot be undone.")
        }
    }
    
    
    private var subscriptionSection: some View {
        VStack(spacing: LayoutConstants.spacingM) {
            NotionSectionHeader("Subscription", subtitle: "Vera Pro features")
            
            VStack(spacing: LayoutConstants.spacingS) {
                if subscriptionManager.isSubscribed {
                    // Active subscription
                    VStack(spacing: LayoutConstants.spacingM) {
                        HStack {
                            Image(systemName: "crown.fill")
                                .foregroundColor(.accent)
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Vera Pro")
                                    .font(.headline)
                                    .fontWeight(.semibold)
                                    .foregroundColor(Color.textPrimary)
                                
                                Text(subscriptionManager.subscriptionStatus.displayText)
                                    .font(.caption)
                                    .foregroundColor(Color.textSecondary)
                            }
                            
                            Spacer()
                            
                            PremiumBadge(size: .small)
                        }
                        .padding(LayoutConstants.spacingM)
                        .background(Color.accent.opacity(0.1))
                        .cornerRadius(LayoutConstants.cornerRadiusMedium)
                        
                    }
                } else {
                    // Not subscribed
                    SettingsRow(
                        icon: "crown.fill",
                        title: "Upgrade to Vera Pro",
                        subtitle: "Unlock all premium features",
                        color: .accent,
                        showChevron: true
                    ) {
                        showingPaywall = true
                    }
                    
                }
            }
        }
    }
    
    private var preferencesSection: some View {
        VStack(spacing: LayoutConstants.spacingM) {
            NotionSectionHeader("Preferences", subtitle: "Customize your experience")
            
            VStack(spacing: LayoutConstants.spacingS) {
                SettingsRow(
                    icon: "bell.fill",
                    title: "Notifications",
                    subtitle: notificationManager.isEnabled ? "Enabled" : "Disabled",
                    color: .accent
                ) {
                    Task {
                        await notificationManager.requestPermission()
                    }
                }
                
                SettingsRow(
                    icon: "moon.fill",
                    title: "Dark Mode",
                    subtitle: "Always enabled for premium experience",
                    color: Color.purple
                ) {
                    // Dark mode is always on for this design
                }
                
                SettingsRow(
                    icon: "speaker.wave.3.fill",
                    title: "Haptic Feedback",
                    subtitle: "Feel the interactions",
                    color: Color.orange
                ) {
                    // Haptic settings
                }
                
                SettingsRow(
                    icon: "clock.fill",
                    title: "Reminder Settings",
                    subtitle: "Manage notification times",
                    color: Color.blue,
                    showChevron: true
                ) {
                    showingReminderSettings = true
                }
                
                SettingsRow(
                    icon: "chart.bar.fill",
                    title: "Week Start Day",
                    subtitle: selectedWeekStart.rawValue,
                    color: Color.orange,
                    showChevron: true
                ) {
                    showingWeekStartPicker = true
                }
                
                SettingsRow(
                    icon: "eye.fill",
                    title: "App Icon",
                    subtitle: "Choose your app icon",
                    color: Color.purple,
                    showChevron: true
                ) {
                    showingAppIconPicker = true
                }
                
                SettingsRow(
                    icon: "paintpalette.fill",
                    title: "Premium Themes",
                    subtitle: subscriptionManager.hasAccess(to: .premiumThemes) ? "Customize appearance" : "Vera Pro feature",
                    color: Color.purple,
                    showChevron: subscriptionManager.hasAccess(to: .premiumThemes),
                    isPremium: !subscriptionManager.hasAccess(to: .premiumThemes)
                ) {
                    if subscriptionManager.hasAccess(to: .premiumThemes) {
                        showingPremiumThemes = true
                    } else {
                        showingPaywall = true
                    }
                }
                
                SettingsRow(
                    icon: "doc.text.below.ecg",
                    title: "Habit Templates",
                    subtitle: subscriptionManager.hasAccess(to: .habitTemplates) ? "Expert-designed routines" : "Vera Pro feature",
                    color: Color.blue,
                    showChevron: subscriptionManager.hasAccess(to: .habitTemplates),
                    isPremium: !subscriptionManager.hasAccess(to: .habitTemplates)
                ) {
                    if subscriptionManager.hasAccess(to: .habitTemplates) {
                        showingHabitTemplates = true
                    } else {
                        showingPaywall = true
                    }
                }
            }
        }
    }
    
    private var dataSection: some View {
        VStack(spacing: LayoutConstants.spacingM) {
            NotionSectionHeader("Data", subtitle: "Manage your information")
            
            VStack(spacing: LayoutConstants.spacingS) {
                SettingsRow(
                    icon: "square.and.arrow.up.fill",
                    title: "Export Data",
                    subtitle: subscriptionManager.hasAccess(to: .dataExport) ? "Export to CSV, JSON or PDF" : "Vera Pro feature",
                    color: Color.green,
                    showChevron: subscriptionManager.hasAccess(to: .dataExport),
                    isPremium: !subscriptionManager.hasAccess(to: .dataExport)
                ) {
                    if subscriptionManager.hasAccess(to: .dataExport) {
                        showingExportOptions = true
                    } else {
                        showingPaywall = true
                    }
                }
                
                SettingsRow(
                    icon: cloudSyncManager.syncStatusIcon,
                    title: "iCloud Sync",
                    subtitle: cloudSyncManager.syncStatus.displayText,
                    color: cloudSyncManager.syncStatus.color
                ) {
                    Task {
                        await cloudSyncManager.forceSyncIfNeeded()
                    }
                }
                
                SettingsRow(
                    icon: "chart.line.uptrend.xyaxis",
                    title: "Statistics",
                    subtitle: "View detailed analytics",
                    color: Color.secondary,
                    showChevron: true
                ) {
                    // Open advanced analytics
                }
                
                SettingsRow(
                    icon: "target",
                    title: "Goals & Streaks",
                    subtitle: "Manage your achievement goals",
                    color: Color.accent,
                    showChevron: true
                ) {
                    showingGoalsSettings = true
                }
            }
        }
    }
    
    private var productivitySection: some View {
        VStack(spacing: LayoutConstants.spacingM) {
            NotionSectionHeader("Productivity", subtitle: "Focus and time tracking")
            
            VStack(spacing: LayoutConstants.spacingS) {
                SettingsRow(
                    icon: "timer.circle.fill",
                    title: "Time Tracking",
                    subtitle: subscriptionManager.hasAccess(to: .advancedAnalytics) ? "Track habit completion time" : "Vera Pro feature",
                    color: Color.blue,
                    showChevron: subscriptionManager.hasAccess(to: .advancedAnalytics),
                    isPremium: !subscriptionManager.hasAccess(to: .advancedAnalytics)
                ) {
                    if subscriptionManager.hasAccess(to: .advancedAnalytics) {
                        showingTimeTracking = true
                    } else {
                        showingPaywall = true
                    }
                }
                
                SettingsRow(
                    icon: "moon.circle.fill",
                    title: "Focus Mode",
                    subtitle: "Minimize distractions during habits",
                    color: Color.purple,
                    showChevron: true
                ) {
                    showingFocusMode = true
                }
                
                SettingsRow(
                    icon: "bell.slash.fill",
                    title: "Do Not Disturb",
                    subtitle: "Quiet hours for notifications",
                    color: Color.gray,
                    showChevron: true
                ) {
                    showingDNDSettings = true
                }
                
                SettingsRow(
                    icon: "gamecontroller.fill",
                    title: "Gamification",
                    subtitle: "Points, badges, and achievements",
                    color: Color.secondary
                ) {
                    showingGamification = true
                }
            }
        }
    }
    
    private var supportSection: some View {
        VStack(spacing: LayoutConstants.spacingM) {
            NotionSectionHeader("Support", subtitle: "Get help")
            
            VStack(spacing: LayoutConstants.spacingS) {
                SettingsRow(
                    icon: "questionmark.circle.fill",
                    title: "Help Center",
                    subtitle: "Find answers to common questions",
                    color: Color.blue,
                    showChevron: true
                ) {
                    
                }
                
                SettingsRow(
                    icon: "envelope.fill",
                    title: "Contact Support",
                    subtitle: "Get personalized help",
                    color: Color.orange,
                    showChevron: true
                ) {
                    
                }
                
                SettingsRow(
                    icon: "heart.fill",
                    title: "Rate Vera.",
                    subtitle: "Share your experience",
                    color: Color.pink,
                    showChevron: true
                ) {
                    
                }
            }
        }
    }
    
    private var aboutSection: some View {
        VStack(spacing: LayoutConstants.spacingM) {
            NotionSectionHeader("About", subtitle: "Legal and information")
            
            VStack(spacing: LayoutConstants.spacingS) {
                SettingsRow(
                    icon: "doc.text.fill",
                    title: "Privacy Policy",
                    subtitle: "How we protect your data",
                    color: Color.gray,
                    showChevron: true
                ) {
                    
                }
                
                SettingsRow(
                    icon: "doc.plaintext.fill",
                    title: "Terms of Service",
                    subtitle: "Usage terms and conditions",
                    color: Color.gray,
                    showChevron: true
                ) {
                    
                }
                
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Vera.")
                            .font(.body)
                            .fontWeight(.medium)
                            .foregroundColor(Color.textPrimary)
                        
                        Text("Version 1.0.0")
                            .font(.caption)
                            .foregroundColor(Color.textTertiary)
                    }
                    
                    Spacer()
                    
                    Text("Made with ❤️")
                        .font(.caption)
                        .foregroundColor(Color.textSecondary)
                }
                .padding(LayoutConstants.spacingM)
                .background(Color.surfacePrimary)
                .cornerRadius(LayoutConstants.cornerRadiusMedium)
            }
        }
    }
    
    private var dangerZoneSection: some View {
        VStack(spacing: LayoutConstants.spacingM) {
            NotionSectionHeader("Danger Zone", subtitle: "Irreversible actions")
            
            VStack(spacing: LayoutConstants.spacingS) {
                SettingsRow(
                    icon: "trash.fill",
                    title: "Delete All Data",
                    subtitle: "Permanently remove all habits and data",
                    color: Color.red
                ) {
                    showingDeleteConfirmation = true
                }
            }
        }
    }
    
    private func deleteAllData() {
        HapticManager.shared.warning()
        
        // Clear all habits and data using HabitManager
        HabitManager.shared.deleteAllData()
        
        // Reset onboarding flag to start fresh
        UserDefaults.standard.removeObject(forKey: "hasCompletedOnboarding")
        
        print("✅ All user data deleted successfully")
    }
}

struct SettingsRow: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    var showChevron = false
    var isPremium = false
    let action: () -> Void
    
    var body: some View {
        Button(action: {
            HapticManager.shared.lightTap()
            action()
        }) {
            HStack(spacing: LayoutConstants.spacingM) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(color.opacity(0.15))
                        .frame(width: 32, height: 32)
                    
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(color)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: LayoutConstants.spacingXS) {
                        Text(title)
                            .font(.body)
                            .fontWeight(.medium)
                            .foregroundColor(Color.textPrimary)
                        
                        if isPremium {
                            PremiumBadge(size: .small)
                        }
                    }
                    
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(Color.textSecondary)
                        .lineLimit(1)
                }
                
                Spacer()
                
                if showChevron {
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundColor(Color.textTertiary)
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
    SettingsView()
        .preferredColorScheme(.dark)
}
