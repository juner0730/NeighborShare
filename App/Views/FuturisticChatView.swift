//
//  FuturisticChatView.swift
//  NeighborShare
//
//  Created on 2026-07-13.
//  Smart chat interface with handoff tracking
//

import SwiftUI

struct FuturisticChatView: View {
    @State private var messageText: String = ""
    @State private var messages: [ChatMessage] = [
        ChatMessage(
            id: UUID(),
            text: "我已經把鋁梯放在 A 棟管理室了喔！",
            isFromCurrentUser: false,
            timestamp: Date(),
            type: .text
        )
    ]
    
    var body: some View {
        ZStack {
            // OLED Background
            AppColors.background
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                chatHeader
                
                // Progress Stepper
                progressStepper
                
                GlowDivider()
                    .padding(.horizontal, AppSpacing.md)
                
                // Messages
                ScrollView {
                    LazyVStack(spacing: AppSpacing.md) {
                        // System message
                        systemMessage
                        
                        // Chat messages
                        ForEach(messages) { message in
                            MessageBubble(message: message)
                        }
                        
                        // Handoff card
                        handoffCard
                    }
                    .padding(.horizontal, AppSpacing.md)
                    .padding(.vertical, AppSpacing.lg)
                }
                
                // Input area
                chatInputArea
            }
        }
    }
    
    // MARK: - Chat Header
    private var chatHeader: some View {
        HStack(spacing: AppSpacing.md) {
            Button {
                // Back action
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(AppColors.textPrimary)
                    .frame(width: 44, height: 44)
                    .background(
                        Circle()
                            .fill(.ultraThinMaterial)
                    )
            }
            
            VStack(spacing: AppSpacing.xxs) {
                HStack(spacing: AppSpacing.xs) {
                    Text("王先生")
                        .font(AppTypography.titleMedium)
                        .foregroundColor(AppColors.textPrimary)
                    
                    FuturisticBadge("信用分 920", icon: "checkmark.seal.fill", style: .primary)
                }
            }
            
            Spacer()
            
            Button {
                // More options
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(AppColors.textPrimary)
                    .frame(width: 44, height: 44)
                    .background(
                        Circle()
                            .fill(.ultraThinMaterial)
                    )
            }
        }
        .padding(.horizontal, AppSpacing.md)
        .padding(.vertical, AppSpacing.sm)
        .background(
            .ultraThinMaterial
        )
    }
    
    // MARK: - Progress Stepper
    private var progressStepper: some View {
        HStack(spacing: 0) {
            ForEach(0..<4) { index in
                VStack(spacing: AppSpacing.xs) {
                    ZStack {
                        Circle()
                            .fill(index == 0 ? AppColors.primaryGradient : AppColors.surfaceElevated)
                            .frame(width: 32, height: 32)
                            .glow(color: index == 0 ? AppColors.primaryGlow : .clear, radius: 15)
                        
                        if index == 0 {
                            Image(systemName: "hand.wave.fill")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(AppColors.onPrimary)
                                .symbolRenderingMode(.hierarchical)
                        } else {
                            Text("\(index + 1)")
                                .font(AppTypography.captionSmall)
                                .fontWeight(.bold)
                                .foregroundColor(AppColors.textTertiary)
                        }
                    }
                    
                    Text(stepTitle(for: index))
                        .font(AppTypography.captionSmall)
                        .foregroundColor(index == 0 ? AppColors.primary : AppColors.textTertiary)
                }
                .frame(maxWidth: .infinity)
                
                if index < 3 {
                    Rectangle()
                        .fill(index == 0 ? AppColors.primary : AppColors.surfaceElevated)
                        .frame(height: 2)
                        .frame(maxWidth: .infinity)
                        .padding(.bottom, 24)
                }
            }
        }
        .padding(.horizontal, AppSpacing.md)
        .padding(.vertical, AppSpacing.md)
    }
    
    private func stepTitle(for index: Int) -> String {
        switch index {
        case 0: return "待交接"
        case 1: return "使用中"
        case 2: return "待歸還"
        case 3: return "已結算"
        default: return ""
        }
    }
    
    // MARK: - System Message
    private var systemMessage: some View {
        HStack(spacing: AppSpacing.xs) {
            Image(systemName: "lock.shield.fill")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(AppColors.secondary)
                .symbolRenderingMode(.hierarchical)
            
            Text("系統：押金 $500 已預先授權凍結 (Auth-Hold active)")
                .font(AppTypography.captionSmall)
                .foregroundColor(AppColors.textSecondary)
        }
        .padding(.horizontal, AppSpacing.md)
        .padding(.vertical, AppSpacing.sm)
        .background(
            Capsule()
                .fill(.ultraThinMaterial)
        )
        .overlay(
            Capsule()
                .strokeBorder(AppColors.secondary.opacity(0.3), lineWidth: 1)
        )
    }
    
    // MARK: - Handoff Card
    private var handoffCard: some View {
        GlassCard(padding: 0) {
            VStack(spacing: 0) {
                // Header
                HStack(spacing: AppSpacing.sm) {
                    ZStack {
                        Circle()
                            .fill(AppColors.primaryGradient)
                            .frame(width: 40, height: 40)
                            .glow(color: AppColors.primaryGlow, radius: 15)
                        
                        Image(systemName: "shippingbox.fill")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(AppColors.onPrimary)
                            .symbolRenderingMode(.hierarchical)
                    }
                    
                    VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                        Text("交接紀錄單")
                            .font(AppTypography.labelLarge)
                            .foregroundColor(AppColors.textPrimary)
                        
                        Text("數位存證 #NS-8924")
                            .font(AppTypography.captionSmall)
                            .foregroundColor(AppColors.primary)
                    }
                    
                    Spacer()
                }
                .padding(AppSpacing.md)
                .background(AppColors.primary.opacity(0.05))
                
                // Content
                HStack(spacing: AppSpacing.md) {
                    // Image
                    RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
                        .fill(AppColors.surfaceElevated)
                        .frame(width: 80, height: 80)
                        .overlay(
                            Image(systemName: "photo.fill")
                                .font(.system(size: 24))
                                .foregroundColor(AppColors.textTertiary)
                        )
                    
                    VStack(alignment: .leading, spacing: AppSpacing.xs) {
                        HStack(spacing: AppSpacing.xs) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(AppColors.success)
                                .symbolRenderingMode(.hierarchical)
                            
                            Text("物品已放置")
                                .font(AppTypography.labelMedium)
                                .foregroundColor(AppColors.textPrimary)
                        }
                        
                        VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                            HStack(spacing: AppSpacing.xxs) {
                                Image(systemName: "calendar")
                                    .font(.system(size: 10))
                                    .foregroundColor(AppColors.textTertiary)
                                Text("2026-06-24 14:30")
                                    .font(AppTypography.captionSmall)
                                    .foregroundColor(AppColors.textSecondary)
                            }
                            
                            HStack(spacing: AppSpacing.xxs) {
                                Image(systemName: "location.fill")
                                    .font(.system(size: 10))
                                    .foregroundColor(AppColors.textTertiary)
                                Text("A 棟管理室")
                                    .font(AppTypography.captionSmall)
                                    .foregroundColor(AppColors.textSecondary)
                            }
                        }
                    }
                    
                    Spacer()
                }
                .padding(AppSpacing.md)
                
                // Footer
                Text("雙方確認後將自動解鎖使用權限")
                    .font(AppTypography.captionSmall)
                    .foregroundColor(AppColors.textTertiary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, AppSpacing.sm)
                    .background(AppColors.surfaceElevated)
            }
        }
    }
    
    // MARK: - Chat Input Area
    private var chatInputArea: some View {
        VStack(spacing: AppSpacing.sm) {
            // Quick replies
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: AppSpacing.sm) {
                    QuickReplyChip(text: "我現在去拿")
                    QuickReplyChip(text: "物品確認無誤")
                }
                .padding(.horizontal, AppSpacing.md)
            }
            
            // Input row
            HStack(spacing: AppSpacing.sm) {
                FuturisticButton(
                    "智能交接",
                    icon: "camera.fill",
                    style: .secondary
                ) {
                    // Handle AI handoff
                }
                
                HStack(spacing: AppSpacing.sm) {
                    TextField("輸入訊息...", text: $messageText)
                        .font(AppTypography.bodyMedium)
                        .foregroundColor(AppColors.textPrimary)
                        .padding(.horizontal, AppSpacing.md)
                        .padding(.vertical, AppSpacing.sm)
                        .background(
                            RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous)
                                .fill(.ultraThinMaterial)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous)
                                .strokeBorder(Color.white.opacity(0.2), lineWidth: 1)
                        )
                    
                    Button {
                        // Send message
                    } label: {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.system(size: 32, weight: .semibold))
                            .foregroundColor(AppColors.primary)
                            .symbolRenderingMode(.hierarchical)
                    }
                }
            }
            .padding(.horizontal, AppSpacing.md)
            .padding(.bottom, AppSpacing.md)
        }
        .background(
            .ultraThinMaterial
        )
    }
}

// MARK: - Message Bubble
struct MessageBubble: View {
    let message: ChatMessage
    
    var body: some View {
        HStack {
            if message.isFromCurrentUser {
                Spacer()
            }
            
            VStack(alignment: message.isFromCurrentUser ? .trailing : .leading, spacing: AppSpacing.xxs) {
                Text(message.text)
                    .font(AppTypography.bodyMedium)
                    .foregroundColor(AppColors.textPrimary)
                    .padding(.horizontal, AppSpacing.md)
                    .padding(.vertical, AppSpacing.sm)
                    .background(
                        RoundedRectangle(
                            cornerRadius: AppRadius.md,
                            style: .continuous
                        )
                        .fill(
                            message.isFromCurrentUser ?
                            AppColors.primaryGradient :
                            AnyShapeStyle(.ultraThinMaterial)
                        )
                    )
                
                Text(message.timestamp, style: .time)
                    .font(AppTypography.captionSmall)
                    .foregroundColor(AppColors.textTertiary)
                    .padding(.horizontal, AppSpacing.xs)
            }
            
            if !message.isFromCurrentUser {
                Spacer()
            }
        }
    }
}

// MARK: - Quick Reply Chip
struct QuickReplyChip: View {
    let text: String
    
    var body: some View {
        Button {
            // Handle quick reply
        } label: {
            Text(text)
                .font(AppTypography.labelMedium)
                .foregroundColor(AppColors.primary)
                .padding(.horizontal, AppSpacing.md)
                .padding(.vertical, AppSpacing.sm)
                .background(
                    Capsule()
                        .fill(.ultraThinMaterial)
                )
                .overlay(
                    Capsule()
                        .strokeBorder(AppColors.primary.opacity(0.3), lineWidth: 1)
                )
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Chat Message Model
struct ChatMessage: Identifiable {
    let id: UUID
    let text: String
    let isFromCurrentUser: Bool
    let timestamp: Date
    let type: MessageType
    
    enum MessageType {
        case text
        case system
        case handoff
    }
}

#Preview {
    FuturisticChatView()
}
