import SwiftUI

struct FocusModeView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var focusModeEnabled = UserDefaults.standard.bool(forKey: "focusModeEnabled")
    @State private var focusStartTime = UserDefaults.standard.object(forKey: "focusStartTime") as? Date ?? Date()
    @State private var focusEndTime = UserDefaults.standard.object(forKey: "focusEndTime") as? Date ?? Date().addingTimeInterval(3600)
    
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
                        
                        Text("Focus Mode")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.textPrimary)
                    }
                    
                    // Focus Mode Toggle
                    VStack(spacing: LayoutConstants.spacingM) {
                        NotionSectionHeader("Focus Mode", subtitle: "Minimize distractions during habits")
                        
                        FocusModeToggle(isEnabled: $focusModeEnabled)
                    }
                    
                    // Time Settings
                    if focusModeEnabled {
                        VStack(spacing: LayoutConstants.spacingM) {
                            NotionSectionHeader("Active Hours", subtitle: "When focus mode is active")
                            
                            VStack(spacing: LayoutConstants.spacingS) {
                                HStack {
                                    Text("Start Time")
                                        .font(.body)
                                        .foregroundColor(.textPrimary)
                                    
                                    Spacer()
                                    
                                    DatePicker("Start Time", selection: $focusStartTime, displayedComponents: .hourAndMinute)
                                        .labelsHidden()
                                }
                                .padding(LayoutConstants.spacingM)
                                .background(Color.surfacePrimary)
                                .cornerRadius(LayoutConstants.cornerRadiusMedium)
                                
                                HStack {
                                    Text("End Time")
                                        .font(.body)
                                        .foregroundColor(.textPrimary)
                                    
                                    Spacer()
                                    
                                    DatePicker("End Time", selection: $focusEndTime, displayedComponents: .hourAndMinute)
                                        .labelsHidden()
                                }
                                .padding(LayoutConstants.spacingM)
                                .background(Color.surfacePrimary)
                                .cornerRadius(LayoutConstants.cornerRadiusMedium)
                            }
                        }
                        .transition(.opacity.combined(with: .slide))
                    }
                    
                    // Features
                    VStack(spacing: LayoutConstants.spacingM) {
                        NotionSectionHeader("Features", subtitle: "What focus mode does")
                        
                        VStack(spacing: LayoutConstants.spacingS) {
                            FeatureRow(
                                icon: "bell.slash.fill",
                                title: "Reduced Notifications",
                                description: "Only essential habit reminders"
                            )
                            
                            FeatureRow(
                                icon: "eye.slash.fill",
                                title: "Simplified Interface",
                                description: "Focus on current habits only"
                            )
                            
                            FeatureRow(
                                icon: "timer",
                                title: "Time-based Activation",
                                description: "Automatically enables during set hours"
                            )
                        }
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
        .onChange(of: focusModeEnabled) { _, enabled in
            UserDefaults.standard.set(enabled, forKey: "focusModeEnabled")
            HapticManager.shared.lightTap()
        }
        .onChange(of: focusStartTime) { _, time in
            UserDefaults.standard.set(time, forKey: "focusStartTime")
        }
        .onChange(of: focusEndTime) { _, time in
            UserDefaults.standard.set(time, forKey: "focusEndTime")
        }
    }
}

struct FocusModeToggle: View {
    @Binding var isEnabled: Bool
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Enable Focus Mode")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.textPrimary)
                
                Text(isEnabled ? "Focus mode is active" : "Focus mode is disabled")
                    .font(.caption)
                    .foregroundColor(.textSecondary)
            }
            
            Spacer()
            
            Toggle("", isOn: $isEnabled)
                .tint(.accent)
        }
        .padding(LayoutConstants.spacingM)
        .background(Color.surfacePrimary)
        .cornerRadius(LayoutConstants.cornerRadiusMedium)
    }
}

struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: LayoutConstants.spacingM) {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.accent.opacity(0.15))
                    .frame(width: 32, height: 32)
                
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.accent)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.body)
                    .fontWeight(.medium)
                    .foregroundColor(.textPrimary)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(.textSecondary)
            }
            
            Spacer()
        }
        .padding(LayoutConstants.spacingM)
        .background(Color.surfacePrimary)
        .cornerRadius(LayoutConstants.cornerRadiusMedium)
    }
}

#Preview {
    FocusModeView()
        .preferredColorScheme(.dark)
}