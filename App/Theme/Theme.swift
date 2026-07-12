//
//  Theme.swift
//  NeighborShare
//
//  Created on 2026-07-13.
//  Futuristic Design System with Apple Liquid Glass aesthetics
//

import SwiftUI

// MARK: - Color System
struct AppColors {
    // MARK: - Base Colors (OLED Dark Mode optimized)
    static let background = Color(hex: "#000000") // Pure OLED black
    static let surfaceDim = Color(hex: "#0A0A0A")
    static let surface = Color(hex: "#121212")
    static let surfaceElevated = Color(hex: "#1C1C1E")
    
    // MARK: - Primary (Titanium Teal with futuristic glow)
    static let primary = Color(hex: "#00D9CC")
    static let primaryDim = Color(hex: "#00A89E")
    static let primaryBright = Color(hex: "#5FFFF5")
    static let onPrimary = Color(hex: "#000000")
    
    // MARK: - Secondary (Neon Amber/Gold)
    static let secondary = Color(hex: "#FFB84D")
    static let secondaryDim = Color(hex: "#FF9500")
    static let onSecondary = Color(hex: "#000000")
    
    // MARK: - Accent (Aurora Purple)
    static let accent = Color(hex: "#BF5AF2")
    static let accentDim = Color(hex: "#9D4EDD")
    
    // MARK: - Semantic Colors
    static let success = Color(hex: "#30D158")
    static let warning = Color(hex: "#FF9F0A")
    static let error = Color(hex: "#FF453A")
    
    // MARK: - Text Colors
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.7)
    static let textTertiary = Color.white.opacity(0.5)
    
    // MARK: - Gradients
    static let primaryGradient = LinearGradient(
        colors: [primary, primaryBright],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let secondaryGradient = LinearGradient(
        colors: [secondary, secondaryDim],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let accentGradient = LinearGradient(
        colors: [accent, accentDim, primary],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let glassGradient = LinearGradient(
        colors: [
            Color.white.opacity(0.15),
            Color.white.opacity(0.05)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    // MARK: - Glow Effects
    static let primaryGlow = Color(hex: "#00D9CC").opacity(0.3)
    static let secondaryGlow = Color(hex: "#FFB84D").opacity(0.3)
}

// MARK: - Typography System (Dynamic Type)
struct AppTypography {
    // MARK: - Display
    static let displayLarge = Font.system(size: 57, weight: .bold, design: .rounded)
    static let displayMedium = Font.system(size: 45, weight: .bold, design: .rounded)
    static let displaySmall = Font.system(size: 36, weight: .semibold, design: .rounded)
    
    // MARK: - Headline
    static let headlineLarge = Font.system(size: 32, weight: .bold, design: .rounded)
    static let headlineMedium = Font.system(size: 28, weight: .semibold, design: .rounded)
    static let headlineSmall = Font.system(size: 24, weight: .semibold, design: .rounded)
    
    // MARK: - Title
    static let titleLarge = Font.system(size: 22, weight: .semibold, design: .rounded)
    static let titleMedium = Font.system(size: 18, weight: .medium, design: .rounded)
    static let titleSmall = Font.system(size: 16, weight: .medium, design: .rounded)
    
    // MARK: - Body
    static let bodyLarge = Font.system(size: 17, weight: .regular, design: .default)
    static let bodyMedium = Font.system(size: 15, weight: .regular, design: .default)
    static let bodySmall = Font.system(size: 13, weight: .regular, design: .default)
    
    // MARK: - Label
    static let labelLarge = Font.system(size: 14, weight: .semibold, design: .default)
    static let labelMedium = Font.system(size: 12, weight: .semibold, design: .default)
    static let labelSmall = Font.system(size: 11, weight: .medium, design: .default)
    
    // MARK: - Caption
    static let caption = Font.system(size: 12, weight: .regular, design: .default)
    static let captionSmall = Font.system(size: 11, weight: .regular, design: .default)
}

// MARK: - Spacing System (HIG compliant)
struct AppSpacing {
    static let xxxs: CGFloat = 2
    static let xxs: CGFloat = 4
    static let xs: CGFloat = 8
    static let sm: CGFloat = 12
    static let md: CGFloat = 16
    static let lg: CGFloat = 20
    static let xl: CGFloat = 24
    static let xxl: CGFloat = 32
    static let xxxl: CGFloat = 48
    static let huge: CGFloat = 64
}

// MARK: - Corner Radius System
struct AppRadius {
    static let xs: CGFloat = 8
    static let sm: CGFloat = 12
    static let md: CGFloat = 16
    static let lg: CGFloat = 20
    static let xl: CGFloat = 24
    static let xxl: CGFloat = 32
    static let full: CGFloat = 9999
}

// MARK: - Shadow System
struct AppShadow {
    static let small = Shadow(
        color: Color.black.opacity(0.1),
        radius: 4,
        x: 0,
        y: 2
    )
    
    static let medium = Shadow(
        color: Color.black.opacity(0.15),
        radius: 8,
        x: 0,
        y: 4
    )
    
    static let large = Shadow(
        color: Color.black.opacity(0.2),
        radius: 16,
        x: 0,
        y: 8
    )
    
    static let glow = Shadow(
        color: AppColors.primaryGlow,
        radius: 20,
        x: 0,
        y: 0
    )
}

struct Shadow {
    let color: Color
    let radius: CGFloat
    let x: CGFloat
    let y: CGFloat
}

// MARK: - Color Extension for Hex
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
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
