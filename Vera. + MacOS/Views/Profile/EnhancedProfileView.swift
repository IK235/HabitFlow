import SwiftUI

struct EnhancedProfileView: View {
    @StateObject private var habitManager = HabitManager.shared
    @StateObject private var subscriptionManager = SubscriptionManager.shared
    @State private var showingSettings = false
    @State private var showingPaywall = false
    @State private var showingDataExport = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: LayoutConstants.spacingL) {
                    // Logo at top center
                    HStack {
                        Spacer()
                        VeraLogo(size: .medium)
                        Spacer()
                    }
                    .padding(.top, LayoutConstants.spacingM)
                    
                    // Enhanced Header
                    enhancedHeader
                    
                    // Premium Status Card
                    premiumStatusCard
                    
                    // Enhanced User Stats
                    enhancedStatsSection
                    
                    // Feature Access Grid
                    featureAccessGrid
                    
                    // Settings & Actions
                    settingsSection
                    
                    // App Information
                    appInfoSection
                }
                .padding(.horizontal, LayoutConstants.horizontalMargin)
            }
            .background(Color.backgroundPrimary)
        }
        .sheet(isPresented: $showingSettings) {
            SettingsView()
        }
        .sheet(isPresented: $showingPaywall) {
            PremiumPaywallView()
        }
        .sheet(isPresented: $showingDataExport) {
            DataExportView()
        }
    }
    
    private var enhancedHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: LayoutConstants.spacingS) {
                HStack(spacing: LayoutConstants.spacingS) {
                    Text("Profile")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(Color.textPrimary)
                    
                    if subscriptionManager.isSubscribed {
                        PremiumBadge(size: .medium)
                    }
                }
                
                Text("Your habit journey overview")
                    .font(.subheadline)
                    .foregroundColor(Color.textSecondary)
            }
            
            Spacer()
            
            Button(action: {
                print("🔧 Settings button tapped")
                showingSettings = true
            }) {
                Image(systemName: "gearshape.fill")
                    .font(.title3)
                    .foregroundColor(Color.primary)
                    .frame(width: 44, height: 44)
                    .background(Color.surfacePrimary)
                    .cornerRadius(LayoutConstants.cornerRadiusMedium)
            }
            .buttonStyle(PlainButtonStyle())
            .onTapGesture {
                print("🔧 Settings tap gesture triggered")
                showingSettings = true
            }
        }
        .slideIn()
    }
    
    private var premiumStatusCard: some View {
        Group {
            if subscriptionManager.isSubscribed {
                NotionCard {
                    HStack(spacing: LayoutConstants.spacingM) {
                        ZStack {
                            Circle()
                                .fill(Color.accent.opacity(0.2))
                                .frame(width: 44, height: 44)
                            
                            Image(systemName: "crown.fill")
                                .font(.title3)
                                .foregroundColor(Color.accent)
                        }

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Vera Pro")
                                .font(.headline)
                                .fontWeight(.bold)
                                .foregroundColor(Color.textPrimary)

                            Text("Active Subscription")
                                .font(.caption)
                                .foregroundColor(Color.textSecondary)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "checkmark.shield.fill")
                            .font(.title3)
                            .foregroundColor(Color.secondary)
                    }
                }
                .slideIn(delay: 0.1)
            } else {
                Button(action: { showingPaywall = true }) {
                    NotionCard {
                        HStack(spacing: LayoutConstants.spacingM) {
                            Image(systemName: "crown.fill")
                                .font(.title3)
                                .foregroundColor(Color.accent)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Upgrade to Pro")
                                    .font(.headline)
                                    .fontWeight(.semibold)
                                    .foregroundColor(Color.textPrimary)
                                
                                Text("Unlock all premium features")
                                    .font(.caption)
                                    .foregroundColor(Color.textSecondary)
                            }
                            
                            Spacer()
                            
                            Image(systemName: "arrow.right.circle.fill")
                                .font(.title3)
                                .foregroundColor(Color.accent)
                        }
                    }
                }
                .buttonStyle(PlainButtonStyle())
                .slideIn(delay: 0.1)
            }
        }
    }
    
    private var enhancedStatsSection: some View {
        VStack(alignment: .leading, spacing: LayoutConstants.spacingM) {
            NotionSectionHeader("Your Journey", subtitle: "Track your progress")
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: LayoutConstants.spacingS) {
                NotionMetricCard(
                    title: "Active Habits",
                    value: "\(habitManager.activeHabitsCount)",
                    subtitle: "Tracking daily",
                    icon: "list.bullet.circle.fill",
                    color: .primary,
                    trend: .stable,
                    trendValue: nil
                )
                
                NotionMetricCard(
                    title: "Total Completions",
                    value: "\(habitManager.totalLifetimeCompletions)",
                    subtitle: "All time",
                    icon: "checkmark.circle.fill",
                    color: .secondary,
                    trend: .up,
                    trendValue: "+15%"
                )
                
                NotionMetricCard(
                    title: "Best Streak",
                    value: "\(habitManager.longestCurrentStreak)",
                    subtitle: "Days in a row",
                    icon: "flame.fill",
                    color: .accent,
                    trend: habitManager.longestCurrentStreak > 7 ? .up : .stable,
                    trendValue: habitManager.longestCurrentStreak > 7 ? "+\(habitManager.longestCurrentStreak - 7)" : nil
                )
                
                NotionMetricCard(
                    title: "This Week",
                    value: "\(habitManager.totalCompletionsThisWeek)",
                    subtitle: "Completions",
                    icon: "calendar.circle.fill",
                    color: .purple,
                    trend: .up,
                    trendValue: "+8%"
                )
            }
        }
        .slideIn(delay: 0.2)
    }
    
    private var featureAccessGrid: some View {
        VStack(alignment: .leading, spacing: LayoutConstants.spacingM) {
            NotionSectionHeader("Features", subtitle: "What you have access to")
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: LayoutConstants.spacingS) {
                ForEach(PremiumFeature.allCases.prefix(6), id: \.self) { feature in
                    FeatureAccessCard(feature: feature)
                        .onTapGesture {
                            if !subscriptionManager.hasAccess(to: feature) {
                                showingPaywall = true
                            }
                        }
                }
            }
        }
        .slideIn(delay: 0.3)
    }
    
    private var settingsSection: some View {
        VStack(spacing: LayoutConstants.spacingS) {
            Button(action: { showingDataExport = true }) {
                ProfileSettingsRow(
                    icon: "square.and.arrow.up",
                    title: "Export Data",
                    subtitle: subscriptionManager.hasAccess(to: .dataExport) ? "Download your data" : "Pro feature",
                    isPremium: !subscriptionManager.hasAccess(to: .dataExport)
                )
            }
            .buttonStyle(PlainButtonStyle())
            .disabled(!subscriptionManager.hasAccess(to: .dataExport))
            
            Button(action: {}) {
                ProfileSettingsRow(
                    icon: "bell.fill",
                    title: "Notifications",
                    subtitle: "Manage reminders"
                )
            }
            .buttonStyle(PlainButtonStyle())
            
            Button(action: {}) {
                ProfileSettingsRow(
                    icon: "paintpalette.fill",
                    title: "Themes",
                    subtitle: subscriptionManager.hasAccess(to: .premiumThemes) ? "Customize appearance" : "Pro feature",
                    isPremium: !subscriptionManager.hasAccess(to: .premiumThemes)
                )
            }
            .buttonStyle(PlainButtonStyle())
            
            Button(action: {}) {
                ProfileSettingsRow(
                    icon: "hand.raised.fill",
                    title: "Privacy",
                    subtitle: "Privacy settings"
                )
            }
            .buttonStyle(PlainButtonStyle())
        }
        .slideIn(delay: 0.4)
    }
    
    private var appInfoSection: some View {
        VStack(spacing: LayoutConstants.spacingS) {
            ProfileSettingsRow(
                icon: "info.circle.fill",
                title: "Version",
                subtitle: "1.0.0 (Premium Edition)"
            )
            
            Button(action: {}) {
                ProfileSettingsRow(
                    icon: "envelope.fill",
                    title: "Contact Support",
                    subtitle: "Get help"
                )
            }
            .buttonStyle(PlainButtonStyle())
            
            Button(action: {}) {
                ProfileSettingsRow(
                    icon: "star.fill",
                    title: "Rate Vera.",
                    subtitle: "Share your experience"
                )
            }
            .buttonStyle(PlainButtonStyle())
        }
        .slideIn(delay: 0.5)
    }
}

struct FeatureAccessCard: View {
    let feature: PremiumFeature
    @StateObject private var subscriptionManager = SubscriptionManager.shared
    
    private var hasAccess: Bool {
        subscriptionManager.hasAccess(to: feature)
    }
    
    var body: some View {
        VStack(spacing: LayoutConstants.spacingS) {
            ZStack {
                Circle()
                    .fill(hasAccess ? feature.color.opacity(0.2) : Color.textTertiary.opacity(0.1))
                    .frame(width: 32, height: 32)
                
                Image(systemName: hasAccess ? feature.icon : "lock.fill")
                    .font(.caption)
                    .foregroundColor(hasAccess ? feature.color : Color.textTertiary)
            }
            
            VStack(spacing: 2) {
                Text(feature.displayName)
                    .font(.caption2)
                    .fontWeight(.medium)
                    .foregroundColor(hasAccess ? Color.textPrimary : Color.textTertiary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                
                if hasAccess {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 8))
                        .foregroundColor(Color.secondary)
                } else {
                    Text("PRO")
                        .font(.system(size: 6))
                        .fontWeight(.bold)
                        .foregroundColor(.black)
                        .padding(.horizontal, 4)
                        .padding(.vertical, 1)
                        .background(Color.accent)
                        .cornerRadius(2)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(LayoutConstants.spacingS)
        .background(Color.surfacePrimary)
        .cornerRadius(LayoutConstants.cornerRadiusMedium)
        .overlay(
            RoundedRectangle(cornerRadius: LayoutConstants.cornerRadiusMedium)
                .stroke(hasAccess ? feature.color.opacity(0.2) : Color.surfaceSecondary, lineWidth: 1)
        )
        .scaleEffect(hasAccess ? 1.0 : 0.95)
        .opacity(hasAccess ? 1.0 : 0.6)
    }
}

struct ProfileSettingsRow: View {
    let icon: String
    let title: String
    let subtitle: String
    var isPremium: Bool = false
    
    var body: some View {
        HStack(spacing: LayoutConstants.spacingM) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(isPremium ? Color.textTertiary : Color.primary)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(title)
                        .font(.body)
                        .fontWeight(.medium)
                        .foregroundColor(isPremium ? Color.textTertiary : Color.textPrimary)
                    
                    if isPremium {
                        PremiumBadge(size: .small)
                    }
                }
                
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(Color.textSecondary)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(Color.textSecondary)
        }
        .padding(LayoutConstants.spacingM)
        .background(Color.surfacePrimary)
        .cornerRadius(LayoutConstants.cornerRadiusMedium)
    }
}

#Preview {
    EnhancedProfileView()
        .preferredColorScheme(.dark)
}
