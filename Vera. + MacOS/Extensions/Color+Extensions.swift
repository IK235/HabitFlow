import SwiftUI

extension Color {
    // MARK: - Luna-inspired Dark Theme Colors
    
    // Primary Colors (Dark Theme Only)
    static let backgroundPrimary = Color.black
    static let surfacePrimary = Color(hex: "1C1C1E")
    static let surfaceSecondary = Color(hex: "2C2C2E") 
    static let surfaceTertiary = Color(hex: "3A3A3C")
    
    // Accent Colors
    static let primary = Color(hex: "007AFF") // iOS Blue
    static let secondary = Color(hex: "30D158") // Success Green
    static let accent = Color(hex: "FF9F0A") // Orange
    static let warning = Color(hex: "FF453A") // Red
    static let purple = Color(hex: "AF52DE") // Premium features
    
    // Text Colors
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.6)
    static let textTertiary = Color.white.opacity(0.3)
    static let textDisabled = Color(hex: "48484A")
    
    // Border Colors
    static let borderPrimary = Color(hex: "48484A")
    
    // Habit Category Colors
    static let health = Color(hex: "30D158") // Green
    static let productivity = Color(hex: "007AFF") // Blue
    static let mindfulness = Color(hex: "AF52DE") // Purple
    static let social = Color(hex: "FF9F0A") // Orange
    static let learning = Color(hex: "5AC8FA") // Light Blue
    static let creative = Color(hex: "FF453A") // Red
    static let fitness = Color(hex: "34C759") // Bright Green
    static let personal = Color(hex: "FFCC00") // Yellow
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
    
    func toHex() -> String {
        #if canImport(UIKit)
        let uic = UIColor(self)
        guard let components = uic.cgColor.components, components.count >= 3 else {
            return "000000"
        }
        #elseif canImport(AppKit)
        let nsc = NSColor(self)
        guard let components = nsc.cgColor.components, components.count >= 3 else {
            return "000000"
        }
        #else
        return "000000"
        #endif

        let r = Float(components[0])
        let g = Float(components[1])
        let b = Float(components[2])
        return String(format: "%02lX%02lX%02lX", lroundf(r * 255), lroundf(g * 255), lroundf(b * 255))
    }
}

// MARK: - Typography Extensions
extension Font {
    // Custom typography system matching iOS Dynamic Type
    static let largeTitle = Font.system(size: 34, weight: .bold, design: .default)
    static let title1 = Font.system(size: 28, weight: .bold, design: .default)
    static let title2 = Font.system(size: 22, weight: .bold, design: .default)
    static let title3 = Font.system(size: 20, weight: .semibold, design: .default)
    static let headline = Font.system(size: 17, weight: .semibold, design: .default)
    static let body = Font.system(size: 17, weight: .regular, design: .default)
    static let callout = Font.system(size: 16, weight: .regular, design: .default)
    static let subheadline = Font.system(size: 15, weight: .regular, design: .default)
    static let footnote = Font.system(size: 13, weight: .regular, design: .default)
    static let caption = Font.system(size: 12, weight: .regular, design: .default)
    
    // Custom weights for emphasis
    static let extraBold = Font.system(size: 17, weight: .heavy, design: .default)
    static let medium = Font.system(size: 17, weight: .medium, design: .default)
}

// MARK: - Layout Constants
struct LayoutConstants {
    // Spacing Scale (8pt grid system)
    static let spacingXS: CGFloat = 4
    static let spacingS: CGFloat = 8
    static let spacingM: CGFloat = 16
    static let spacingL: CGFloat = 24
    static let spacingXL: CGFloat = 32
    static let spacingXXL: CGFloat = 48
    static let spacingXXXL: CGFloat = 64
    
    // Corner Radius
    static let cornerRadiusSmall: CGFloat = 8
    static let cornerRadiusMedium: CGFloat = 12
    static let cornerRadiusLarge: CGFloat = 16
    static let cornerRadiusXLarge: CGFloat = 20
    static let cornerRadiusXXLarge: CGFloat = 24
    
    // Card Styling
    static let cardPadding: CGFloat = 16
    static let cardCornerRadius: CGFloat = 12
    static let separatorHeight: CGFloat = 0.5
    
    // Safe Areas
    static let topSafeArea: CGFloat = 44
    static let bottomSafeArea: CGFloat = 34
    static let horizontalMargin: CGFloat = 16
}