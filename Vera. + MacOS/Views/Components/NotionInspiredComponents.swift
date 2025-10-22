import SwiftUI

// MARK: - Notion-inspired Design Components

struct NotionCard: View {
    let content: AnyView
    var padding: CGFloat = LayoutConstants.spacingM
    var showShadow: Bool = false
    
    init<Content: View>(padding: CGFloat = LayoutConstants.spacingM, showShadow: Bool = false, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.showShadow = showShadow
        self.content = AnyView(content())
    }
    
    var body: some View {
        content
            .padding(padding)
            .background(Color.surfacePrimary)
            .cornerRadius(LayoutConstants.cornerRadiusMedium)
            .overlay(
                RoundedRectangle(cornerRadius: LayoutConstants.cornerRadiusMedium)
                    .stroke(Color.surfaceSecondary.opacity(0.5), lineWidth: 0.5)
            )
            .shadow(color: showShadow ? .black.opacity(0.1) : .clear, radius: 8, x: 0, y: 2)
    }
}

struct NotionSectionHeader: View {
    let title: String
    let subtitle: String?
    let icon: String?
    let action: (() -> Void)?
    
    init(_ title: String, subtitle: String? = nil, icon: String? = nil, action: (() -> Void)? = nil) {
        self.title = title
        self.subtitle = subtitle
        self.icon = icon
        self.action = action
    }
    
    var body: some View {
        HStack {
            HStack(spacing: LayoutConstants.spacingS) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.title3)
                        .foregroundColor(Color.primary)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(Color.textPrimary)
                    
                    if let subtitle = subtitle {
                        Text(subtitle)
                            .font(.subheadline)
                            .foregroundColor(Color.textSecondary)
                    }
                }
            }
            
            Spacer()
            
            if let action = action {
                Button(action: action) {
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundColor(Color.textSecondary)
                }
            }
        }
        .padding(.horizontal, LayoutConstants.horizontalMargin)
    }
}

struct NotionProgressBar: View {
    let progress: Double
    let color: Color
    let height: CGFloat
    let animationDuration: Double
    
    @State private var animatedProgress: Double = 0
    
    init(progress: Double, color: Color = .primary, height: CGFloat = 8, animationDuration: Double = 0.8) {
        self.progress = progress
        self.color = color
        self.height = height
        self.animationDuration = animationDuration
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                // Background
                RoundedRectangle(cornerRadius: height / 2)
                    .fill(Color.surfaceSecondary)
                    .frame(height: height)
                
                // Progress
                RoundedRectangle(cornerRadius: height / 2)
                    .fill(
                        LinearGradient(
                            colors: [color, color.opacity(0.8)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: geometry.size.width * animatedProgress, height: height)
                    .animation(.easeInOut(duration: animationDuration), value: animatedProgress)
            }
        }
        .frame(height: height)
        .onAppear {
            animatedProgress = progress
        }
        .onChange(of: progress) { _, newProgress in
            withAnimation(.easeInOut(duration: animationDuration)) {
                animatedProgress = newProgress
            }
        }
    }
}

struct NotionToggle: View {
    @Binding var isOn: Bool
    let title: String
    let subtitle: String?
    let icon: String?
    let accentColor: Color
    
    init(_ title: String, isOn: Binding<Bool>, subtitle: String? = nil, icon: String? = nil, accentColor: Color = .primary) {
        self.title = title
        self._isOn = isOn
        self.subtitle = subtitle
        self.icon = icon
        self.accentColor = accentColor
    }
    
    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                isOn.toggle()
            }
        }) {
            HStack(spacing: LayoutConstants.spacingM) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.title3)
                        .foregroundColor(isOn ? accentColor : Color.textSecondary)
                        .frame(width: 24)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.body)
                        .fontWeight(.medium)
                        .foregroundColor(Color.textPrimary)
                    
                    if let subtitle = subtitle {
                        Text(subtitle)
                            .font(.caption)
                            .foregroundColor(Color.textSecondary)
                    }
                }
                
                Spacer()
                
                // Custom toggle
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(isOn ? accentColor : Color.surfaceSecondary)
                        .frame(width: 52, height: 32)
                    
                    Circle()
                        .fill(.white)
                        .frame(width: 28, height: 28)
                        .offset(x: isOn ? 10 : -10)
                        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: isOn)
                }
            }
            .padding(LayoutConstants.spacingM)
            .background(Color.surfacePrimary)
            .cornerRadius(LayoutConstants.cornerRadiusMedium)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct NotionMetricCard: View {
    let title: String
    let value: String
    let subtitle: String?
    let icon: String
    let color: Color
    let trend: TrendDirection?
    let trendValue: String?
    
    enum TrendDirection {
        case up, down, stable
        
        var icon: String {
            switch self {
            case .up: return "arrow.up.right"
            case .down: return "arrow.down.right"
            case .stable: return "minus"
            }
        }
        
        var color: Color {
            switch self {
            case .up: return .secondary
            case .down: return .warning
            case .stable: return .textSecondary
            }
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: LayoutConstants.spacingM) {
            HStack {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(color)
                    .frame(width: 24)
                
                Spacer()
                
                if let trend = trend, let trendValue = trendValue {
                    HStack(spacing: 4) {
                        Image(systemName: trend.icon)
                            .font(.caption)
                        
                        Text(trendValue)
                            .font(.caption)
                    }
                    .foregroundColor(trend.color)
                }
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(value)
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(Color.textPrimary)
                
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(Color.textSecondary)
                
                if let subtitle = subtitle {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(Color.textTertiary)
                }
            }
        }
        .padding(LayoutConstants.spacingM)
        .background(Color.surfacePrimary)
        .cornerRadius(LayoutConstants.cornerRadiusMedium)
        .overlay(
            RoundedRectangle(cornerRadius: LayoutConstants.cornerRadiusMedium)
                .stroke(Color.surfaceSecondary.opacity(0.5), lineWidth: 0.5)
        )
    }
}

struct NotionButton: View {
    let title: String
    let icon: String?
    let style: ButtonStyle
    let size: ButtonSize
    let action: () -> Void
    
    enum ButtonStyle {
        case primary, secondary, ghost
        
        func backgroundColor(for color: Color) -> Color {
            switch self {
            case .primary: return color
            case .secondary: return color.opacity(0.1)
            case .ghost: return .clear
            }
        }
        
        func foregroundColor(for color: Color) -> Color {
            switch self {
            case .primary: return .black
            case .secondary: return color
            case .ghost: return color
            }
        }
    }
    
    enum ButtonSize {
        case small, medium, large
        
        var padding: EdgeInsets {
            switch self {
            case .small: return EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16)
            case .medium: return EdgeInsets(top: 12, leading: 20, bottom: 12, trailing: 20)
            case .large: return EdgeInsets(top: 16, leading: 24, bottom: 16, trailing: 24)
            }
        }
        
        var font: Font {
            switch self {
            case .small: return .caption
            case .medium: return .body
            case .large: return .headline
            }
        }
    }
    
    init(_ title: String, icon: String? = nil, style: ButtonStyle = .primary, size: ButtonSize = .medium, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.style = style
        self.size = size
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(size.font)
                }
                
                Text(title)
                    .font(size.font)
                    .fontWeight(.medium)
            }
            .foregroundColor(style.foregroundColor(for: .primary))
            .padding(size.padding)
            .background(style.backgroundColor(for: .primary))
            .cornerRadius(LayoutConstants.cornerRadiusMedium)
            .overlay(
                RoundedRectangle(cornerRadius: LayoutConstants.cornerRadiusMedium)
                    .stroke(style == .ghost ? Color.primary : .clear, lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct NotionEmptyState: View {
    let icon: String
    let title: String
    let subtitle: String
    let actionTitle: String?
    let action: (() -> Void)?
    
    var body: some View {
        VStack(spacing: LayoutConstants.spacingL) {
            VStack(spacing: LayoutConstants.spacingM) {
                Image(systemName: icon)
                    .font(.system(size: 48))
                    .foregroundColor(Color.textTertiary)
                
                VStack(spacing: LayoutConstants.spacingS) {
                    Text(title)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(Color.textPrimary)
                    
                    Text(subtitle)
                        .font(.body)
                        .foregroundColor(Color.textSecondary)
                        .multilineTextAlignment(.center)
                }
            }
            
            if let actionTitle = actionTitle, let action = action {
                NotionButton(actionTitle, icon: "plus", action: action)
            }
        }
        .padding(LayoutConstants.spacingXL)
        .frame(maxWidth: .infinity)
        .background(Color.surfacePrimary)
        .cornerRadius(LayoutConstants.cornerRadiusLarge)
    }
}

// MARK: - Notion-style animations and transitions
struct SlideInTransition: ViewModifier {
    let delay: Double
    @State private var offset: CGFloat = 50
    @State private var opacity: Double = 0
    
    func body(content: Content) -> some View {
        content
            .offset(y: offset)
            .opacity(opacity)
            .onAppear {
                withAnimation(.easeOut(duration: 0.6).delay(delay)) {
                    offset = 0
                    opacity = 1
                }
            }
    }
}

extension View {
    func slideIn(delay: Double = 0) -> some View {
        modifier(SlideInTransition(delay: delay))
    }
}