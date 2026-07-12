//
//  FuturisticHomeView.swift
//  NeighborShare
//
//  Created on 2026-07-13.
//  Main discovery feed with futuristic glass morphism
//

import SwiftUI

struct FuturisticHomeView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var selectedCategory: Int? = nil
    @State private var searchText: String = ""
    @State private var showSearch: Bool = false
    
    private var filteredListings: [ListingItem] {
        var listings = dataManager.listings
        
        if let category = selectedCategory {
            listings = listings.filter { $0.category == category }
        }
        
        if !searchText.isEmpty {
            listings = listings.filter {
                $0.title.localizedCaseInsensitiveContains(searchText) ||
                $0.description.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        return listings
    }
    
    var body: some View {
        ZStack {
            // OLED Background
            AppColors.background
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: AppSpacing.lg) {
                    // Header Section
                    headerSection
                    
                    // AI Broadcast Banner
                    aiBroadcastBanner
                    
                    // Category Filter
                    categoryFilterSection
                    
                    // Listings Grid
                    listingsGrid
                }
                .padding(.horizontal, AppSpacing.md)
                .padding(.top, AppSpacing.md)
                .padding(.bottom, 100)
            }
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                HStack(spacing: AppSpacing.xs) {
                    Image(systemName: "location.fill")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(AppColors.primary)
                        .symbolRenderingMode(.hierarchical)
                    
                    Text("遠見社區 B棟")
                        .font(AppTypography.headlineSmall)
                        .foregroundColor(AppColors.textPrimary)
                }
                
                Text("Discover")
                    .font(AppTypography.caption)
                    .foregroundColor(AppColors.textTertiary)
            }
            
            Spacer()
            
            HStack(spacing: AppSpacing.sm) {
                // Search Button
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        showSearch.toggle()
                    }
                } label: {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(AppColors.textPrimary)
                        .frame(width: 44, height: 44)
                        .background(
                            Circle()
                                .fill(.ultraThinMaterial)
                        )
                        .overlay(
                            Circle()
                                .strokeBorder(Color.white.opacity(0.2), lineWidth: 1)
                        )
                }
                
                // Notifications Button
                Button {
                    // Handle notifications
                } label: {
                    ZStack(alignment: .topTrailing) {
                        Image(systemName: "bell.fill")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(AppColors.textPrimary)
                            .symbolRenderingMode(.hierarchical)
                            .frame(width: 44, height: 44)
                            .background(
                                Circle()
                                    .fill(.ultraThinMaterial)
                            )
                            .overlay(
                                Circle()
                                    .strokeBorder(Color.white.opacity(0.2), lineWidth: 1)
                            )
                        
                        // Notification dot
                        Circle()
                            .fill(AppColors.error)
                            .frame(width: 8, height: 8)
                            .offset(x: 2, y: 8)
                            .glow(color: AppColors.error, radius: 8)
                    }
                }
            }
        }
    }
    
    // MARK: - AI Broadcast Banner
    private var aiBroadcastBanner: some View {
        GlassCard(padding: AppSpacing.md) {
            HStack(spacing: AppSpacing.md) {
                // Icon
                ZStack {
                    Circle()
                        .fill(AppColors.primaryGradient)
                        .frame(width: 40, height: 40)
                        .glow(color: AppColors.primaryGlow, radius: 15)
                    
                    Image(systemName: "megaphone.fill")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(AppColors.onPrimary)
                        .symbolRenderingMode(.hierarchical)
                }
                
                VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                    Text("🚨 社區急件：今晚急需通馬桶工具")
                        .font(AppTypography.labelLarge)
                        .foregroundColor(AppColors.textPrimary)
                    
                    Text("(3人尋找中)")
                        .font(AppTypography.captionSmall)
                        .foregroundColor(AppColors.primary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(AppColors.textTertiary)
            }
        }
    }
    
    // MARK: - Category Filter
    private var categoryFilterSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: AppSpacing.sm) {
                CategoryChip(
                    title: "全部",
                    icon: "square.grid.2x2.fill",
                    isSelected: selectedCategory == nil
                ) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedCategory = nil
                    }
                }
                
                CategoryChip(
                    title: "借物品",
                    icon: "cube.box.fill",
                    isSelected: selectedCategory == 0
                ) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedCategory = 0
                    }
                }
                
                CategoryChip(
                    title: "找幫手",
                    icon: "hand.raised.fill",
                    isSelected: selectedCategory == 1
                ) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedCategory = 1
                    }
                }
                
                CategoryChip(
                    title: "交換",
                    icon: "arrow.left.arrow.right.circle.fill",
                    isSelected: selectedCategory == 2
                ) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedCategory = 2
                    }
                }
            }
            .padding(.horizontal, AppSpacing.xs)
        }
    }
    
    // MARK: - Listings Grid
    private var listingsGrid: some View {
        LazyVGrid(
            columns: [
                GridItem(.flexible(), spacing: AppSpacing.md),
                GridItem(.flexible(), spacing: AppSpacing.md)
            ],
            spacing: AppSpacing.md
        ) {
            ForEach(filteredListings) { item in
                FuturisticListingCard(item: item)
            }
        }
    }
}

// MARK: - Category Chip
struct CategoryChip: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: AppSpacing.xs) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                    .symbolRenderingMode(.hierarchical)
                
                Text(title)
                    .font(AppTypography.labelMedium)
                    .fontWeight(.semibold)
            }
            .foregroundColor(isSelected ? AppColors.onPrimary : AppColors.textSecondary)
            .padding(.horizontal, AppSpacing.md)
            .padding(.vertical, AppSpacing.sm)
            .background(
                Group {
                    if isSelected {
                        Capsule()
                            .fill(AppColors.primaryGradient)
                            .glow(color: AppColors.primaryGlow, radius: 15)
                    } else {
                        Capsule()
                            .fill(.ultraThinMaterial)
                    }
                }
            )
            .overlay(
                Capsule()
                    .strokeBorder(
                        isSelected ? Color.clear : Color.white.opacity(0.2),
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Futuristic Listing Card
struct FuturisticListingCard: View {
    let item: ListingItem
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Image
            ZStack(alignment: .topLeading) {
                if let uiImage = item.uiImage {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 180)
                        .clipped()
                } else {
                    Rectangle()
                        .fill(AppColors.surfaceElevated)
                        .frame(height: 180)
                        .overlay(
                            Image(systemName: "photo.fill")
                                .font(.system(size: 40))
                                .foregroundColor(AppColors.textTertiary)
                        )
                }
                
                // Location Badge
                HStack(spacing: AppSpacing.xxs) {
                    Image(systemName: "building.2.fill")
                        .font(.system(size: 10, weight: .bold))
                    Text("同棟")
                        .font(AppTypography.captionSmall)
                        .fontWeight(.semibold)
                }
                .foregroundColor(AppColors.textPrimary)
                .padding(.horizontal, AppSpacing.sm)
                .padding(.vertical, AppSpacing.xxs)
                .background(
                    Capsule()
                        .fill(.ultraThinMaterial)
                )
                .padding(AppSpacing.sm)
            }
            
            // Content
            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                Text(item.title)
                    .font(AppTypography.labelLarge)
                    .foregroundColor(AppColors.textPrimary)
                    .lineLimit(1)
                
                HStack(alignment: .bottom, spacing: AppSpacing.xxs) {
                    Text("$\(item.price)")
                        .font(AppTypography.headlineSmall)
                        .fontWeight(.bold)
                        .foregroundColor(AppColors.primary)
                    
                    Text("/天")
                        .font(AppTypography.captionSmall)
                        .foregroundColor(AppColors.textTertiary)
                }
                
                if let deposit = item.deposit {
                    HStack(spacing: AppSpacing.xxs) {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 10, weight: .bold))
                        Text("押金授權 $\(deposit)")
                            .font(AppTypography.captionSmall)
                    }
                    .foregroundColor(AppColors.primary)
                    .padding(.horizontal, AppSpacing.sm)
                    .padding(.vertical, AppSpacing.xxs)
                    .background(
                        Capsule()
                            .fill(AppColors.primary.opacity(0.15))
                    )
                }
            }
            .padding(AppSpacing.sm)
        }
        .background(
            RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous)
                .fill(.ultraThinMaterial)
        )
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous)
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
        )
        .shadow(color: Color.black.opacity(0.3), radius: 15, x: 0, y: 8)
    }
}

// MARK: - Scale Button Style
struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

#Preview {
    FuturisticHomeView()
        .environmentObject(DataManager())
}
