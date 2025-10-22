import SwiftUI

struct VeraLogo: View {
    enum Size {
        case small, medium, large, xlarge
        
        var logoSize: CGFloat {
            switch self {
            case .small: return 40
            case .medium: return 60
            case .large: return 120
            case .xlarge: return 160
            }
        }
    }
    
    let size: Size
    var animated: Bool = false
    @State private var animateScale = false
    
    var body: some View {
        Image("Vera logo")
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(width: size.logoSize, height: size.logoSize)
            .scaleEffect(animateScale ? 1.05 : 1.0)
            .onAppear {
                if animated {
                    withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                        animateScale = true
                    }
                }
            }
    }
}

struct VeraLogoWithText: View {
    enum Size {
        case small, medium, large
        
        var logoSize: VeraLogo.Size {
            switch self {
            case .small: return .small
            case .medium: return .medium
            case .large: return .large
            }
        }
        
        var titleFont: Font {
            switch self {
            case .small: return .title3
            case .medium: return .title
            case .large: return .largeTitle
            }
        }
        
        var spacing: CGFloat {
            switch self {
            case .small: return 8
            case .medium: return 12
            case .large: return 20
            }
        }
    }
    
    let size: Size
    var animated: Bool = false
    var showSubtitle: Bool = true
    
    var body: some View {
        VStack(spacing: size.spacing) {
            VeraLogo(size: size.logoSize, animated: animated)
            
            VStack(spacing: 4) {
                Text("Vera.")
                    .font(size.titleFont)
                    .fontWeight(.bold)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.accent, Color.primary],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                
                if showSubtitle && size != .small {
                    Text("Build better habits")
                        .font(.subheadline)
                        .foregroundColor(.textSecondary)
                }
            }
        }
    }
}

// Preview
#Preview {
    VStack(spacing: 40) {
        VeraLogo(size: .large, animated: true)
        
        VeraLogoWithText(size: .large, animated: true)
        
        HStack(spacing: 20) {
            VeraLogo(size: .small)
            VeraLogo(size: .medium)
            VeraLogo(size: .large)
        }
    }
    .padding()
    .preferredColorScheme(.dark)
    .background(Color.backgroundPrimary)
}