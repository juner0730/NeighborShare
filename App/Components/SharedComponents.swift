//
//  SharedComponents.swift
//  NeighborShare
//
//  Created on 2026-07-13.
//  Futuristic reusable UI components with Liquid Glass effects
//

import SwiftUI

// MARK: - Glass Card Component
struct GlassCard<Content: View>: View {
    let content: Content
    var padding: CGFloat = AppSpacing.lg
    var cornerRadius: CGFloat = AppRadius.xl
    var showBorder: Bool = true
    
    init(
        padding: CGFloat = AppSpacing.lg,
        cornerRadius: CGFloat = AppRadius.xl,
        showBorder: Bool = true,
        @ViewBuilder content: () -> Content
    ) {
        self.padding = padding
        self.cornerRadius = cornerRadius
        self.showBorder = showBorder
        self.content = content()
    }
    
    var body: some View {
        content
            .padding(padding)
            .background(
                ZStack {
                    // Base glass effect
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(.ultraThinMaterial)
                    
                    // Gradient overlay for depth
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(AppColors.glassGradient)
                    
                    // Border
                    if showBorder {
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .strokeBorder(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(0.3),
                                        Color.white.opacity(0.1)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    }
                }
            )
            .shadow(color: Color.black.opacity(0.3), radius: 20, x: 0, y: 10)
    }
}

// MARK: - Futuristic Button
struct FuturisticButton: View {
    let title: String
    let icon: String?
    let style: ButtonStyleType
    let action: () -> Void
    
    @State private var isPressed = false
    
    enum ButtonStyleType {
        case primary
        case secondary
        case accent
        case ghost
    }
    
    init(
        _ title: String,
        icon: String? = nil,
        style: ButtonStyleType = .primary,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.icon = icon
        self.style = style
        self.action = action
    }
    
    var body: some View {
        Button(action: {
            let impactMed = UIImpactFeedbackGenerator(style: .medium)
            impactMed.impactOccurred()
            action()
        }) {
            HStack(spacing: AppSpacing.sm) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .semibold))
                        .symbolRenderingMode(.hierarchical)
                }
                
                Text(title)
                    .font(AppTypography.labelLarge)
                    .fontWeight(.semibold)
            }
            .foregroundColor(foregroundColor)
            .padding(.horizontal, AppSpacing.xl)
            .padding(.vertical, AppSpacing.md)
            .frame(maxWidth: style == .primary ? .infinity : nil)
            .background(backgroundView)
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.xl, style: .continuous))
            .shadow(color: shadowColor, radius: isPressed ? 10 : 20, x: 0, y: isPressed ? 5 : 10)
            .scaleEffect(isPressed ? 0.96 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
        }
        .buttonStyle(PressableButtonStyle(isPressed: $isPressed))
    }
    
    private var backgroundView: some View {
        Group {
            switch style {
            case .primary:
                AppColors.primaryGradient
            case .secondary:
                AppColors.secondaryGradient
            case .accent:
                AppColors.accentGradient
            case .ghost:
                Color.white.opacity(0.1)
            }
        }
    }
    
    private var foregroundColor: Color {
        switch style {
        case .primary, .secondary, .accent:
            return AppColors.onPrimary
        case .ghost:
            return AppColors.primary
        }
    }
    
    private var shadowColor: Color {
        switch style {
        case .primary:
            return AppColors.primaryGlow
        case .secondary:
            return AppColors.secondaryGlow
        case .accent:
            return AppColors.accent.opacity(0.3)
        case .ghost:
            return Color.clear
        }
    }
}

// MARK: - Pressable Button Style
struct PressableButtonStyle: ButtonStyle {
    @Binding var isPressed: Bool
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .onChange(of: configuration.isPressed) { oldValue, newValue in
                isPressed = newValue
            }
    }
}

// MARK: - Glow Modifier
struct GlowModifier: ViewModifier {
    let color: Color
    let radius: CGFloat
    
    func body(content: Content) -> some View {
        content
            .shadow(color: color, radius: radius, x: 0, y: 0)
            .shadow(color: color.opacity(0.5), radius: radius * 0.5, x: 0, y: 0)
    }
}

extension View {
    func glow(color: Color, radius: CGFloat = 20) -> some View {
        self.modifier(GlowModifier(color: color, radius: radius))
    }
}

// MARK: - Badge Component
struct FuturisticBadge: View {
    let text: String
    let icon: String?
    let style: BadgeStyle
    
    enum BadgeStyle {
        case primary
        case secondary
        case success
        case warning
        case info
    }
    
    init(_ text: String, icon: String? = nil, style: BadgeStyle = .primary) {
        self.text = text
        self.icon = icon
        self.style = style
    }
    
    var body: some View {
        HStack(spacing: AppSpacing.xxs) {
            if let icon = icon {
                Image(systemName: icon)
                    .font(.system(size: 10, weight: .bold))
                    .symbolRenderingMode(.hierarchical)
            }
            
            Text(text)
                .font(AppTypography.captionSmall)
                .fontWeight(.semibold)
        }
        .foregroundColor(foregroundColor)
        .padding(.horizontal, AppSpacing.sm)
        .padding(.vertical, AppSpacing.xxs)
        .background(
            Capsule()
                .fill(backgroundColor)
        )
        .overlay(
            Capsule()
                .strokeBorder(borderColor, lineWidth: 1)
        )
    }
    
    private var backgroundColor: Color {
        switch style {
        case .primary:
            return AppColors.primary.opacity(0.2)
        case .secondary:
            return AppColors.secondary.opacity(0.2)
        case .success:
            return AppColors.success.opacity(0.2)
        case .warning:
            return AppColors.warning.opacity(0.2)
        case .info:
            return AppColors.accent.opacity(0.2)
        }
    }
    
    private var foregroundColor: Color {
        switch style {
        case .primary:
            return AppColors.primary
        case .secondary:
            return AppColors.secondary
        case .success:
            return AppColors.success
        case .warning:
            return AppColors.warning
        case .info:
            return AppColors.accent
        }
    }
    
    private var borderColor: Color {
        foregroundColor.opacity(0.3)
    }
}

// MARK: - Shimmer Effect
struct ShimmerModifier: ViewModifier {
    @State private var phase: CGFloat = 0
    
    func body(content: Content) -> some View {
        content
            .overlay(
                LinearGradient(
                    colors: [
                        Color.white.opacity(0),
                        Color.white.opacity(0.3),
                        Color.white.opacity(0)
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .offset(x: phase)
                .mask(content)
            )
            .onAppear {
                withAnimation(
                    Animation.linear(duration: 2)
                        .repeatForever(autoreverses: false)
                ) {
                    phase = 400
                }
            }
    }
}

extension View {
    func shimmer() -> some View {
        self.modifier(ShimmerModifier())
    }
}

// MARK: - Divider with Glow
struct GlowDivider: View {
    var color: Color = AppColors.primary
    
    var body: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: [
                        color.opacity(0),
                        color.opacity(0.5),
                        color.opacity(0)
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(height: 1)
            .glow(color: color, radius: 10)
    }
}
