
import SwiftUI

struct ProfileView: View {
    var body: some View {
        EnhancedProfileView()
    }
}

struct UserStatsSection: View {
    @ObservedObject private var habitManager = HabitManager.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: LayoutConstants.spacingM) {
            HStack {
                Text("Your Journey")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.textPrimary)
                
                Spacer()
            }
            .padding(.horizontal, LayoutConstants.horizontalMargin)
            
            VStack(spacing: LayoutConstants.spacingS) {
                UserStatRow(
                    title: "Active Habits",
                    value: "\(habitManager.activeHabitsCount)",
                    icon: "list.bullet.circle.fill",
                    color: .primary
                )
                
                UserStatRow(
                    title: "Total Completions",
                    value: "\(habitManager.totalLifetimeCompletions)",
                    icon: "checkmark.circle.fill",
                    color: .secondary
                )
                
                UserStatRow(
                    title: "Current Streak",
                    value: "\(habitManager.longestCurrentStreak) days",
                    icon: "flame.fill",
                    color: .accent
                )
                
                UserStatRow(
                    title: "This Week",
                    value: "\(habitManager.totalCompletionsThisWeek)",
                    icon: "calendar.circle.fill",
                    color: .purple
                )
            }
            .padding(.horizontal, LayoutConstants.horizontalMargin)
        }
    }
}

struct UserStatRow: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
                .frame(width: 32)
            
            Text(title)
                .font(.body)
                .foregroundColor(.textPrimary)
            
            Spacer()
            
            Text(value)
                .font(.body)
                .fontWeight(.semibold)
                .foregroundColor(.textPrimary)
        }
        .padding(LayoutConstants.spacingM)
        .background(Color.surfacePrimary)
        .cornerRadius(LayoutConstants.cardCornerRadius)
    }
}

struct AchievementsSection: View {
    @State private var showingSettings = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: LayoutConstants.spacingM) {
            HStack {
                Text("Quick Actions")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.textPrimary)
                
                Spacer()
            }
            .padding(.horizontal, LayoutConstants.horizontalMargin)
            
            VStack(spacing: LayoutConstants.spacingS) {
                QuickActionRow(
                    icon: "gear.circle.fill",
                    title: "Settings",
                    subtitle: "Preferences, data export, and more",
                    color: .gray
                ) {
                    showingSettings = true
                }
                
                QuickActionRow(
                    icon: "crown.fill",
                    title: "Upgrade to Vera Pro",
                    subtitle: "Unlock unlimited habits and premium features",
                    color: .accent
                ) {
                    // Show premium paywall
                }
                
                QuickActionRow(
                    icon: "square.and.arrow.up.fill",
                    title: "Share Vera.",
                    subtitle: "Tell your friends about habit tracking",
                    color: .blue
                ) {
                    // Share functionality
                }
            }
            .padding(.horizontal, LayoutConstants.horizontalMargin)
        }
        .sheet(isPresented: $showingSettings) {
            SettingsView()
        }
    }
}

struct QuickActionRow: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: {
            HapticManager.shared.lightTap()
            action()
        }) {
            HStack(spacing: LayoutConstants.spacingM) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.15))
                        .frame(width: 40, height: 40)
                    
                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(color)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.body)
                        .fontWeight(.medium)
                        .foregroundColor(Color.textPrimary)
                    
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(Color.textSecondary)
                        .lineLimit(2)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(Color.textTertiary)
            }
            .padding(LayoutConstants.spacingM)
            .background(Color.surfacePrimary)
            .cornerRadius(LayoutConstants.cornerRadiusMedium)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    ProfileView()
        .preferredColorScheme(.dark)
}
