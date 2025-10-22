import SwiftUI

struct PremiumThemesView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var subscriptionManager = SubscriptionManager.shared
    @State private var selectedTheme: ThemeOption = .defaultDark
    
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
                        
                        Text("Premium Themes")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.textPrimary)
                        
                        Text("Personalize your Vera. experience")
                            .font(.body)
                            .foregroundColor(.textSecondary)
                    }
                    
                    // Current Theme
                    if subscriptionManager.hasAccess(to: .premiumThemes) {
                        currentThemeSection
                        themesGrid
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
        .onAppear {
            loadSelectedTheme()
        }
    }
    
    private var currentThemeSection: some View {
        VStack(spacing: LayoutConstants.spacingM) {
            NotionSectionHeader("Current Theme", subtitle: "Your active appearance")
            
            ThemePreviewCard(theme: selectedTheme, isSelected: true, isLarge: true) {
                // Current theme - no action
            }
        }
    }
    
    private var themesGrid: some View {
        VStack(spacing: LayoutConstants.spacingM) {
            NotionSectionHeader("Available Themes", subtitle: "Tap to apply")
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: LayoutConstants.spacingM) {
                ForEach(ThemeOption.allCases.filter { $0 != selectedTheme }, id: \.self) { theme in
                    ThemePreviewCard(theme: theme, isSelected: false) {
                        applyTheme(theme)
                    }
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
                    
                    Image(systemName: "paintpalette.fill")
                        .font(.largeTitle)
                        .foregroundColor(.accent)
                }
                
                Text("Unlock Premium Themes")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.textPrimary)
                
                Text("Personalize Vera. with beautiful color schemes, custom accents, and exclusive themes designed by our team.")
                    .font(.body)
                    .foregroundColor(.textSecondary)
                    .multilineTextAlignment(.center)
                
                // Theme previews (locked)
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: LayoutConstants.spacingS) {
                    ForEach(ThemeOption.allCases.prefix(4), id: \.self) { theme in
                        ThemePreviewCard(theme: theme, isSelected: false, isLocked: true) {
                            // Show premium paywall
                        }
                    }
                }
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
    
    private func loadSelectedTheme() {
        if let themeRawValue = UserDefaults.standard.object(forKey: "selectedTheme") as? String,
           let theme = ThemeOption(rawValue: themeRawValue) {
            selectedTheme = theme
        }
    }
    
    private func applyTheme(_ theme: ThemeOption) {
        selectedTheme = theme
        UserDefaults.standard.set(theme.rawValue, forKey: "selectedTheme")
        HapticManager.shared.lightTap()
        
        // Here you would update the app's color scheme
        // This would require updating the color definitions throughout the app
        print("🎨 Applied theme: \(theme.displayName)")
    }
}

enum ThemeOption: String, CaseIterable {
    case defaultDark = "default_dark"
    case oceanBlue = "ocean_blue"
    case forestGreen = "forest_green"
    case sunsetOrange = "sunset_orange"
    case lavenderPurple = "lavender_purple"
    case rosyPink = "rosy_pink"
    case mintGreen = "mint_green"
    case cosmicPurple = "cosmic_purple"
    
    var displayName: String {
        switch self {
        case .defaultDark: return "Default Dark"
        case .oceanBlue: return "Ocean Blue"
        case .forestGreen: return "Forest Green"
        case .sunsetOrange: return "Sunset Orange"
        case .lavenderPurple: return "Lavender Purple"
        case .rosyPink: return "Rosy Pink"
        case .mintGreen: return "Mint Green"
        case .cosmicPurple: return "Cosmic Purple"
        }
    }
    
    var primaryColor: Color {
        switch self {
        case .defaultDark: return Color.accent
        case .oceanBlue: return Color.blue
        case .forestGreen: return Color.green
        case .sunsetOrange: return Color.orange
        case .lavenderPurple: return Color.purple
        case .rosyPink: return Color.pink
        case .mintGreen: return Color.mint
        case .cosmicPurple: return Color.indigo
        }
    }
    
    var secondaryColor: Color {
        switch self {
        case .defaultDark: return Color.secondary
        case .oceanBlue: return Color.cyan
        case .forestGreen: return Color.mint
        case .sunsetOrange: return Color.yellow
        case .lavenderPurple: return Color.pink
        case .rosyPink: return Color.red
        case .mintGreen: return Color.teal
        case .cosmicPurple: return Color.purple
        }
    }
    
    var backgroundGradient: LinearGradient {
        LinearGradient(
            colors: [primaryColor.opacity(0.8), secondaryColor.opacity(0.6)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

struct ThemePreviewCard: View {
    let theme: ThemeOption
    let isSelected: Bool
    var isLarge: Bool = false
    var isLocked: Bool = false
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: LayoutConstants.spacingS) {
                // Color preview
                ZStack {
                    RoundedRectangle(cornerRadius: LayoutConstants.cornerRadiusMedium)
                        .fill(theme.backgroundGradient)
                        .frame(height: isLarge ? 120 : 80)
                    
                    if isLocked {
                        VStack {
                            Image(systemName: "lock.fill")
                                .font(.title2)
                                .foregroundColor(.white)
                            
                            Text("Pro")
                                .font(.caption2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                        }
                    } else if isSelected {
                        VStack {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.title2)
                                .foregroundColor(.white)
                            
                            Text("Active")
                                .font(.caption2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                        }
                    } else {
                        // Sample UI elements
                        VStack(spacing: 4) {
                            Circle()
                                .fill(Color.white.opacity(0.9))
                                .frame(width: 20, height: 20)
                            
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.white.opacity(0.7))
                                .frame(width: 40, height: 8)
                            
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.white.opacity(0.5))
                                .frame(width: 30, height: 6)
                        }
                    }
                }
                
                // Theme name
                Text(theme.displayName)
                    .font(isLarge ? .headline : .caption)
                    .fontWeight(.medium)
                    .foregroundColor(.textPrimary)
                    .multilineTextAlignment(.center)
            }
            .opacity(isLocked ? 0.6 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(isSelected ? 1.05 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }
}

#Preview {
    PremiumThemesView()
        .preferredColorScheme(.dark)
}