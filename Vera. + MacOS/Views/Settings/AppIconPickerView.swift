
import SwiftUI

struct AppIconPickerView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedIcon: String = "Default"
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: LayoutConstants.spacingL) {
                    // Header
                    VStack(spacing: LayoutConstants.spacingM) {
                        HStack {
                            Spacer()
                            VeraLogo(size: .medium)
                            Spacer()
                        }
                        
                        Text("App Icon")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.textPrimary)
                        
                        Text("Personalize your home screen")
                            .font(.subheadline)
                            .foregroundColor(.textSecondary)
                    }
                    
                    // Icon Grid
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: LayoutConstants.spacingM) {
                        // Placeholder for app icons
                    }
                    
                    Spacer()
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
                    .foregroundColor(.primary)
                    .fontWeight(.semibold)
                }
            }
        }
    }
}

#Preview {
    AppIconPickerView()
        .preferredColorScheme(.dark)
}
