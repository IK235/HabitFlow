import Foundation
import StoreKit
import SwiftUI

// MARK: - Premium Feature Definitions
enum PremiumFeature: String, CaseIterable {
    case unlimitedHabits = "unlimited_habits"
    case advancedAnalytics = "advanced_analytics"
    case customReminders = "custom_reminders"
    case habitTemplates = "habit_templates"
    case dataExport = "data_export"
    case premiumThemes = "premium_themes"
    case goalSetting = "goal_setting"
    case habitsWidget = "habits_widget"
    case aiInsights = "ai_insights"
    case habitStreakFreeze = "streak_freeze"
    
    var displayName: String {
        switch self {
        case .unlimitedHabits: return "Unlimited Habits"
        case .advancedAnalytics: return "Advanced Analytics"
        case .customReminders: return "Smart Reminders"
        case .habitTemplates: return "Habit Templates"
        case .dataExport: return "Data Export"
        case .premiumThemes: return "Premium Themes"
        case .goalSetting: return "Goal Setting"
        case .habitsWidget: return "Interactive Widgets"
        case .aiInsights: return "AI-Powered Insights"
        case .habitStreakFreeze: return "Streak Freeze"
        }
    }
    
    var description: String {
        switch self {
        case .unlimitedHabits: return "Create unlimited habits - completely free!"
        case .advancedAnalytics: return "Detailed insights and trends"
        case .customReminders: return "Multiple smart reminders per habit"
        case .habitTemplates: return "Pre-built habit routines from experts"
        case .dataExport: return "Export your data to CSV/PDF"
        case .premiumThemes: return "Beautiful color themes and customization"
        case .goalSetting: return "Set and track long-term goals"
        case .habitsWidget: return "Interactive home screen widgets"
        case .aiInsights: return "Personalized recommendations and insights"
        case .habitStreakFreeze: return "Protect your streaks on off days"
        }
    }
    
    var icon: String {
        switch self {
        case .unlimitedHabits: return "infinity"
        case .advancedAnalytics: return "chart.bar.xaxis"
        case .customReminders: return "bell.badge.fill"
        case .habitTemplates: return "doc.text.below.ecg"
        case .dataExport: return "square.and.arrow.up"
        case .premiumThemes: return "paintpalette.fill"
        case .goalSetting: return "target"
        case .habitsWidget: return "apps.iphone"
        case .aiInsights: return "brain.head.profile"
        case .habitStreakFreeze: return "snowflake"
        }
    }
    
    var color: Color {
        switch self {
        case .unlimitedHabits: return .primary
        case .advancedAnalytics: return .secondary
        case .customReminders: return .accent
        case .habitTemplates: return .purple
        case .dataExport: return .learning
        case .premiumThemes: return .creative
        case .goalSetting: return .fitness
        case .habitsWidget: return .productivity
        case .aiInsights: return .mindfulness
        case .habitStreakFreeze: return .health
        }
    }
}

// MARK: - Subscription Manager
@MainActor
class SubscriptionManager: ObservableObject {
    static let shared = SubscriptionManager()
    
    @Published var isSubscribed = false
    
    func hasAccess(to feature: PremiumFeature) -> Bool {
        // Debug: Check if premium is enabled for testing
        let debugPremiumEnabled = UserDefaults.standard.bool(forKey: "debugPremiumEnabled")
        
        switch feature {
        case .unlimitedHabits:
            return true // Always free - core functionality
        case .habitsWidget, .advancedAnalytics, .customReminders, .habitTemplates,
             .dataExport, .premiumThemes, .goalSetting, .aiInsights, .habitStreakFreeze:
            return isSubscribed || debugPremiumEnabled
        }
    }
}