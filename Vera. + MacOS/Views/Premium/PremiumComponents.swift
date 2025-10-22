import SwiftUI
import StoreKit

struct PremiumFeatureRow: View {
    let feature: PremiumFeature

    var body: some View {
        HStack(spacing: LayoutConstants.spacingM) {
            // Icon
            ZStack {
                Circle()
                    .fill(feature.color.opacity(0.2))
                    .frame(width: 44, height: 44)

                Image(systemName: feature.icon)
                    .font(.title3)
                    .foregroundColor(feature.color)
            }

            // Feature info
            VStack(alignment: .leading, spacing: 4) {
                Text(feature.displayName)
                    .font(.body)
                    .fontWeight(.semibold)
                    .foregroundColor(Color.textPrimary)

                Text(feature.description)
                    .font(.caption)
                    .foregroundColor(Color.textSecondary)
                    .lineLimit(2)
            }

            Spacer()

            // Checkmark
            Image(systemName: "checkmark.circle.fill")
                .font(.title3)
                .foregroundColor(Color.secondary)
        }
        .padding(LayoutConstants.spacingM)
        .background(Color.surfacePrimary)
        .cornerRadius(LayoutConstants.cornerRadiusMedium)
        .overlay(
            RoundedRectangle(cornerRadius: LayoutConstants.cornerRadiusMedium)
                .stroke(feature.color.opacity(0.2), lineWidth: 1)
        )
    }
}

struct PremiumGate: View {
    let feature: PremiumFeature
    @State private var showingPaywall = false
    @StateObject private var subscriptionManager = SubscriptionManager.shared

    var body: some View {
        Group {
            if subscriptionManager.hasAccess(to: feature) {
                // Content is accessible
                EmptyView()
            } else {
                // Show premium gate
                VStack(spacing: LayoutConstants.spacingM) {
                    ZStack {
                        Circle()
                            .fill(feature.color.opacity(0.2))
                            .frame(width: 64, height: 64)

                        Image(systemName: feature.icon)
                            .font(.title2)
                            .foregroundColor(feature.color)
                    }

                    VStack(spacing: LayoutConstants.spacingS) {
                        Text(feature.displayName)
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(Color.textPrimary)

                        Text(feature.description)
                            .font(.body)
                            .foregroundColor(Color.textSecondary)
                            .multilineTextAlignment(.center)
                    }

                    Button(action: {
                        showingPaywall = true
                    }) {
                        HStack {
                            Image(systemName: "crown.fill")
                            Text("Upgrade to Pro")
                        }
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.black)
                        .padding(.horizontal, LayoutConstants.spacingL)
                        .padding(.vertical, LayoutConstants.spacingM)
                        .background(
                            LinearGradient(
                                colors: [feature.color, feature.color.opacity(0.8)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(LayoutConstants.cornerRadiusLarge)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                .padding(LayoutConstants.spacingXL)
                .background(Color.surfacePrimary)
                .cornerRadius(LayoutConstants.cornerRadiusLarge)
                .overlay(
                    RoundedRectangle(cornerRadius: LayoutConstants.cornerRadiusLarge)
                        .stroke(feature.color.opacity(0.3), lineWidth: 1)
                )
                .sheet(isPresented: $showingPaywall) {
                    PremiumPaywallView()
                }
            }
        }
    }
}

struct PremiumBadge: View {
    let size: BadgeSize

    enum BadgeSize {
        case small, medium, large

        var font: Font {
            switch self {
            case .small: return .caption2
            case .medium: return .caption
            case .large: return .subheadline
            }
        }

        var padding: EdgeInsets {
            switch self {
            case .small: return EdgeInsets(top: 2, leading: 6, bottom: 2, trailing: 6)
            case .medium: return EdgeInsets(top: 4, leading: 8, bottom: 4, trailing: 8)
            case .large: return EdgeInsets(top: 6, leading: 12, bottom: 6, trailing: 12)
            }
        }
    }

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "crown.fill")
                .font(size.font)

            Text("PRO")
                .font(size.font)
                .fontWeight(.bold)
        }
        .foregroundColor(.black)
        .padding(size.padding)
        .background(
            LinearGradient(
                colors: [Color.accent, Color.accent.opacity(0.8)],
                startPoint: .leading,
                endPoint: .trailing
            )
        )
        .cornerRadius(8)
    }
}

struct FeatureLockedOverlay: View {
    let feature: PremiumFeature
    @State private var showingPaywall = false

    var body: some View {
        ZStack {
            // Blur effect
            Color.backgroundPrimary.opacity(0.8)

            VStack(spacing: LayoutConstants.spacingM) {
                Image(systemName: "lock.fill")
                    .font(.title)
                    .foregroundColor(Color.accent)

                Text(feature.displayName)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(Color.textPrimary)

                Text("Upgrade to Vera Pro to unlock this feature")
                    .font(.body)
                    .foregroundColor(Color.textSecondary)
                    .multilineTextAlignment(.center)

                Button(action: {
                    showingPaywall = true
                }) {
                    HStack {
                        Image(systemName: "crown.fill")
                        Text("Upgrade Now")
                    }
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.black)
                    .padding(.horizontal, LayoutConstants.spacingL)
                    .padding(.vertical, LayoutConstants.spacingS)
                    .background(Color.accent)
                    .cornerRadius(LayoutConstants.cornerRadiusMedium)
                }
                .buttonStyle(PlainButtonStyle())
            }
            .padding(LayoutConstants.spacingXL)
        }
        .cornerRadius(LayoutConstants.cornerRadiusMedium)
        .sheet(isPresented: $showingPaywall) {
            PremiumPaywallView()
        }
    }
}

// MARK: - Rounded Corner Shape (SwiftUI native - works on both platforms)
struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: Corner = .allCorners

    enum Corner {
        case topLeft, topRight, bottomLeft, bottomRight, allCorners

        var rectCorner: RectCorner {
            switch self {
            case .topLeft: return [.topLeft]
            case .topRight: return [.topRight]
            case .bottomLeft: return [.bottomLeft]
            case .bottomRight: return [.bottomRight]
            case .allCorners: return .all
            }
        }
    }

    struct RectCorner: OptionSet {
        let rawValue: Int
        static let topLeft = RectCorner(rawValue: 1 << 0)
        static let topRight = RectCorner(rawValue: 1 << 1)
        static let bottomLeft = RectCorner(rawValue: 1 << 2)
        static let bottomRight = RectCorner(rawValue: 1 << 3)
        static let all: RectCorner = [.topLeft, .topRight, .bottomLeft, .bottomRight]
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()

        let tl = corners.rectCorner.contains(.topLeft) ? radius : 0
        let tr = corners.rectCorner.contains(.topRight) ? radius : 0
        let bl = corners.rectCorner.contains(.bottomLeft) ? radius : 0
        let br = corners.rectCorner.contains(.bottomRight) ? radius : 0

        path.move(to: CGPoint(x: rect.minX + tl, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - tr, y: rect.minY))
        if tr > 0 {
            path.addArc(center: CGPoint(x: rect.maxX - tr, y: rect.minY + tr),
                       radius: tr, startAngle: .degrees(-90), endAngle: .degrees(0), clockwise: false)
        }
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - br))
        if br > 0 {
            path.addArc(center: CGPoint(x: rect.maxX - br, y: rect.maxY - br),
                       radius: br, startAngle: .degrees(0), endAngle: .degrees(90), clockwise: false)
        }
        path.addLine(to: CGPoint(x: rect.minX + bl, y: rect.maxY))
        if bl > 0 {
            path.addArc(center: CGPoint(x: rect.minX + bl, y: rect.maxY - bl),
                       radius: bl, startAngle: .degrees(90), endAngle: .degrees(180), clockwise: false)
        }
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + tl))
        if tl > 0 {
            path.addArc(center: CGPoint(x: rect.minX + tl, y: rect.minY + tl),
                       radius: tl, startAngle: .degrees(180), endAngle: .degrees(270), clockwise: false)
        }

        return path
    }
}

// Usage examples in other views
struct ExampleUsage: View {
    @StateObject private var subscriptionManager = SubscriptionManager.shared

    var body: some View {
        VStack {
            // Premium feature gating
            if subscriptionManager.hasAccess(to: .advancedAnalytics) {
                Text("Advanced analytics content here")
            } else {
                PremiumGate(feature: .advancedAnalytics)
            }

            // Premium badge
            HStack {
                Text("Feature Name")
                PremiumBadge(size: .small)
            }

            // Locked overlay
            ZStack {
                Text("Premium content")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.surfacePrimary)

                if !subscriptionManager.hasAccess(to: .habitTemplates) {
                    FeatureLockedOverlay(feature: .habitTemplates)
                }
            }
        }
    }
}

#Preview {
    ExampleUsage()
        .preferredColorScheme(.dark)
}
