//
//  FuturisticProfileView.swift
//  NeighborShare
//
//  Created on 2026-07-13.
//  User profile with AI Trust Score visualization
//

import SwiftUI

struct FuturisticProfileView: View {
    @State private var trustScore: CGFloat = 920
    @State private var animateScore: Bool = false
    
    var body: some View {
        ZStack {
            // OLED Background
            AppColors.background
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: AppSpacing.xl) {
                    // Profile Header
                    profileHeader
                    
                    // Trust Score Gauge
                    trustScoreSection
                    
                    // Stats Pills
                    statsSection
                    
                    // Privileges
                    privilegesSection
                    
                    // Recent Activity
                    recentActivitySection
                }
                .padding(.horizontal, AppSpacing.md)
                .padding(.top, AppSpacing.xl)
                .padding(.bottom, 100)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 1.5, dampingFraction: 0.6).delay(0.3)) {
                animateScore = true
            }
        }
    }
    
    // MARK: - Profile Header
    private var profileHeader: some View {
        HStack(spacing: AppSpacing.md) {
            // Avatar with glow
            ZStack {
                Circle()
                    .fill(AppColors.primaryGradient)
                    .frame(width: 80, height: 80)
                    .glow(color: AppColors.primaryGlow, radius: 20)
                
                Image(systemName: "person.fill")
                    .font(.system(size: 36, weight: .semibold))
                    .foregroundColor(AppColors.onPrimary)
                    .symbolRenderingMode(.hierarchical)
            }
            
            VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                Text("David (王大明)")
                    .font(AppTypography.headlineMedium)
                    .foregroundColor(AppColors.textPrimary)
                
                HStack(spacing: AppSpacing.xxs) {
                    Image(systemName: "location.fill")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(AppColors.textTertiary)
                    
                    Text("遠見社區 A棟")
                        .font(AppTypography.bodySmall)
                        .foregroundColor(AppColors.textSecondary)
                }
            }
            
            Spacer()
        }
    }
    
    // MARK: - Trust Score Section
    private var trustScoreSection: some View {
        GlassCard {
            VStack(spacing: AppSpacing.lg) {
                HStack {
                    Text("AI TRUST SCORE")
                        .font(AppTypography.labelSmall)
                        .foregroundColor(AppColors.textTertiary)
                        .tracking(2)
                    
                    Spacer()
                    
                    Image(systemName: "shield.checkered")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(AppColors.primary)
                        .symbolRenderingMode(.hierarchical)
                }
                
                // Circular Gauge
                ZStack {
                    // Background ring
                    Circle()
                        .stroke(
                            AppColors.surfaceElevated,
                            style: StrokeStyle(lineWidth: 12, lineCap: .round)
                        )
                        .frame(width: 200, height: 200)
                    
                    // Progress ring with gradient
                    Circle()
                        .trim(from: 0, to: animateScore ? (trustScore / 1000) : 0)
                        .stroke(
                            AngularGradient(
                                colors: [
                                    AppColors.primary,
                                    AppColors.secondary,
                                    AppColors.accent,
                                    AppColors.primary
                                ],
                                center: .center,
                                startAngle: .degrees(0),
                                endAngle: .degrees(360)
                            ),
                            style: StrokeStyle(lineWidth: 12, lineCap: .round)
                        )
                        .frame(width: 200, height: 200)
                        .rotationEffect(.degrees(-90))
                        .glow(color: AppColors.primaryGlow, radius: 20)
                    
                    // Center content
                    VStack(spacing: AppSpacing.xs) {
                        Text("\(Int(trustScore))")
                            .font(.system(size: 64, weight: .bold, design: .rounded))
                            .foregroundColor(AppColors.textPrimary)
                            .shimmer()
                        
                        FuturisticBadge("卓越鄰居", icon: "star.fill", style: .primary)
                        
                        Text("Excellent Neighbor")
                            .font(AppTypography.captionSmall)
                            .foregroundColor(AppColors.textTertiary)
                    }
                }
            }
        }
    }
    
    // MARK: - Stats Section
    private var statsSection: some View {
        HStack(spacing: AppSpacing.sm) {
            StatPill(icon: "checkmark.circle.fill", text: "100% 按時歸還", color: AppColors.success)
            StatPill(icon: "star.fill", text: "4.9 平均評價", color: AppColors.secondary)
            StatPill(icon: "hand.thumbsup.fill", text: "45 次成功", color: AppColors.accent)
        }
    }
    
    // MARK: - Privileges Section
    private var privilegesSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            Text("你的信用特權")
                .font(AppTypography.headlineSmall)
                .foregroundColor(AppColors.textPrimary)
            
            VStack(spacing: AppSpacing.md) {
                PrivilegeCard(
                    icon: "crown.fill",
                    title: "免押金特權",
                    subtitle: "Zero Deposit",
                    description: "因信用卓越，租借 $5,000 以下物品無需預先授權額度。",
                    level: "Level 4",
                    gradient: AppColors.primaryGradient
                )
                
                PrivilegeCard(
                    icon: "tag.fill",
                    title: "手續費 8 折",
                    subtitle: "20% Off Fees",
                    description: "所有平台手續費自動享有 20% 減免優惠。",
                    level: "Level 3+",
                    gradient: AppColors.secondaryGradient
                )
            }
        }
    }
    
    // MARK: - Recent Activity Section
    private var recentActivitySection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            Text("RECENT TRUST ACTIVITY")
                .font(AppTypography.labelSmall)
                .foregroundColor(AppColors.textTertiary)
                .tracking(2)
            
            GlassCard(padding: AppSpacing.md) {
                VStack(spacing: AppSpacing.md) {
                    ActivityRow(
                        icon: "arrow.uturn.backward.circle.fill",
                        title: "歸還 萬用鋁梯",
                        time: "2 days ago",
                        points: "+5"
                    )
                    
                    GlowDivider()
                    
                    ActivityRow(
                        icon: "plus.circle.fill",
                        title: "上架 Switch 遊戲機",
                        time: "1 week ago",
                        points: "+2"
                    )
                }
            }
        }
    }
}

// MARK: - Stat Pill
struct StatPill: View {
    let icon: String
    let text: String
    let color: Color
    
    var body: some View {
        HStack(spacing: AppSpacing.xs) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(color)
                .symbolRenderingMode(.hierarchical)
            
            Text(text)
                .font(AppTypography.captionSmall)
                .foregroundColor(AppColors.textPrimary)
        }
        .padding(.horizontal, AppSpacing.sm)
        .padding(.vertical, AppSpacing.sm)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                .fill(.ultraThinMaterial)
        )
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                .strokeBorder(color.opacity(0.3), lineWidth: 1)
        )
    }
}

// MARK: - Privilege Card
struct PrivilegeCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let description: String
    let level: String
    let gradient: LinearGradient
    
    var body: some View {
        GlassCard(padding: AppSpacing.md) {
            HStack(alignment: .top, spacing: AppSpacing.md) {
                // Icon
                ZStack {
                    RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
                        .fill(gradient)
                        .frame(width: 48, height: 48)
                        .glow(color: AppColors.primaryGlow, radius: 15)
                    
                    Image(systemName: icon)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(AppColors.onPrimary)
                        .symbolRenderingMode(.hierarchical)
                }
                
                VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                    HStack {
                        Text(title)
                            .font(AppTypography.labelLarge)
                            .foregroundColor(AppColors.textPrimary)
                        
                        Spacer()
                        
                        FuturisticBadge(level, style: .info)
                    }
                    
                    Text(subtitle)
                        .font(AppTypography.captionSmall)
                        .foregroundColor(AppColors.textTertiary)
                    
                    Text(description)
                        .font(AppTypography.bodySmall)
                        .foregroundColor(AppColors.textSecondary)
                        .padding(.top, AppSpacing.xxs)
                }
            }
        }
    }
}

// MARK: - Activity Row
struct ActivityRow: View {
    let icon: String
    let title: String
    let time: String
    let points: String
    
    var body: some View {
        HStack(spacing: AppSpacing.md) {
            Image(systemName: icon)
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(AppColors.primary)
                .symbolRenderingMode(.hierarchical)
                .frame(width: 40, height: 40)
                .background(
                    Circle()
                        .fill(AppColors.primary.opacity(0.15))
                )
            
            VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                Text(title)
                    .font(AppTypography.bodyMedium)
                    .foregroundColor(AppColors.textPrimary)
                
                Text(time)
                    .font(AppTypography.captionSmall)
                    .foregroundColor(AppColors.textTertiary)
            }
            
            Spacer()
            
            Text(points)
                .font(AppTypography.labelMedium)
                .fontWeight(.bold)
                .foregroundColor(AppColors.success)
                .padding(.horizontal, AppSpacing.sm)
                .padding(.vertical, AppSpacing.xxs)
                .background(
                    Capsule()
                        .fill(AppColors.success.opacity(0.15))
                )
        }
    }
}

#Preview {
    FuturisticProfileView()
}
