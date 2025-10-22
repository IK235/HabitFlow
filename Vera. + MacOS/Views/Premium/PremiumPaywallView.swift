import SwiftUI

struct PremiumPaywallView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var subscriptionManager = SubscriptionManager.shared

    var body: some View {
        ScrollView {
            VStack(spacing: LayoutConstants.spacingXL) {
                // Header
                VStack(spacing: LayoutConstants.spacingM) {
                    Image(systemName: "crown.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.accent)

                    Text("Vera Pro")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.textPrimary)

                    Text("Unlock all premium features")
                        .font(.title3)
                        .foregroundColor(.textSecondary)
                }
                .padding(.top, LayoutConstants.spacingXL)

                // Features
                VStack(spacing: LayoutConstants.spacingM) {
                    ForEach(PremiumFeature.allCases.filter { $0 != .unlimitedHabits }, id: \.self) { feature in
                        PremiumFeatureRow(feature: feature)
                    }
                }
                .padding(.horizontal, LayoutConstants.horizontalMargin)

                // CTA Button
                Button(action: {
                    // Handle subscription
                    dismiss()
                }) {
                    Text("Start Free Trial")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.accent)
                        .cornerRadius(LayoutConstants.cornerRadiusMedium)
                }
                .padding(.horizontal, LayoutConstants.horizontalMargin)

                // Close button
                Button(action: {
                    dismiss()
                }) {
                    Text("Maybe Later")
                        .font(.subheadline)
                        .foregroundColor(.textSecondary)
                }
                .padding(.bottom, LayoutConstants.spacingXL)
            }
        }
        .background(Color.backgroundPrimary)
    }
}

#Preview {
    PremiumPaywallView()
}
