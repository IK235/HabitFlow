import SwiftUI

struct QuickStatsSection: View {
    let currentStreak: Int
    let totalCompleted: Int
    let averageDaily: Double
    
    var body: some View {
        VStack(alignment: .leading, spacing: LayoutConstants.spacingM) {
            Text("Quick Stats")
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(.textPrimary)
            
            HStack(spacing: LayoutConstants.spacingS) {
                StatCard(
                    title: "Current Streak",
                    value: "\(currentStreak)",
                    subtitle: currentStreak == 1 ? "day" : "days",
                    icon: "flame.fill",
                    color: .accent
                )
                
                StatCard(
                    title: "This Week",
                    value: "\(totalCompleted)",
                    subtitle: "completed",
                    icon: "checkmark.circle.fill",
                    color: .secondary
                )
                
                StatCard(
                    title: "Daily Average",
                    value: String(format: "%.1f", averageDaily),
                    subtitle: "habits",
                    icon: "chart.line.uptrend.xyaxis",
                    color: .primary
                )
            }
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let subtitle: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: LayoutConstants.spacingS) {
            HStack {
                Image(systemName: icon)
                    .font(.caption)
                    .foregroundColor(color)
                
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.textPrimary)
                
                Text(subtitle)
                    .font(.caption2)
                    .foregroundColor(.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.textSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(LayoutConstants.spacingM)
        .background(Color.surfacePrimary)
        .cornerRadius(LayoutConstants.cardCornerRadius)
        .frame(maxWidth: .infinity)
    }
}

struct CelebrationMessage: View {
    var body: some View {
        NotionCard {
            HStack(spacing: LayoutConstants.spacingM) {
                Image(systemName: "star.fill")
                    .font(.title2)
                    .foregroundColor(.accent)

                Text("Amazing work! You've completed all your habits for today.")
                    .font(.body)
                    .foregroundColor(.textPrimary)
            }
            .padding(LayoutConstants.spacingS)
        }
    }
}

struct EncouragementMessage: View {
    var body: some View {
        NotionCard {
            HStack(spacing: LayoutConstants.spacingM) {
                Image(systemName: "flame.fill")
                    .font(.title2)
                    .foregroundColor(.secondary)

                Text("You're doing great! Keep pushing forward to reach your daily goals.")
                    .font(.body)
                    .foregroundColor(.textPrimary)
            }
            .padding(LayoutConstants.spacingS)
        }
    }
}