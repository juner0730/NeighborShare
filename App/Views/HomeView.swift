//
//  HomeView.swift
//  App
//
//  首頁視圖 - 顯示所有貼文列表
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var selectedCategory: Int? = nil
    @State private var searchText: String = ""
    
    // 計算過濾後的列表
    private var filteredListings: [ListingItem] {
        var listings = dataManager.listings
        
        // 先按分類篩選
        if let category = selectedCategory {
            listings = listings.filter { $0.category == category }
        }
        
        // 再按搜尋文字篩選
        if !searchText.isEmpty {
            listings = listings.filter { 
                $0.title.localizedCaseInsensitiveContains(searchText) ||
                $0.description.localizedCaseInsensitiveContains(searchText) ||
                $0.authorName.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        return listings
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 0) {
                    // 分類篩選按鈕（現代化風格）
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            CategoryFilterButton(
                                title: "全部",
                                icon: "square.grid.2x2",
                                isSelected: selectedCategory == nil,
                                action: { 
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                        selectedCategory = nil
                                    }
                                }
                            )
                            
                            CategoryFilterButton(
                                title: "租借",
                                icon: "cube.box",
                                isSelected: selectedCategory == 0,
                                action: { 
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                        selectedCategory = 0
                                    }
                                }
                            )
                            
                            CategoryFilterButton(
                                title: "幫手",
                                icon: "hand.raised",
                                isSelected: selectedCategory == 1,
                                action: { 
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                        selectedCategory = 1
                                    }
                                }
                            )
                            
                            CategoryFilterButton(
                                title: "物物交換",
                                icon: "arrow.left.arrow.right",
                                isSelected: selectedCategory == 2,
                                action: { 
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                        selectedCategory = 2
                                    }
                                }
                            )
                        }
                        .padding(.horizontal, 20)
                    }
                    .padding(.vertical, 16)
                    .background(Color(UIColor.systemBackground))
                    
                    // 貼文列表
                    LazyVStack(spacing: 20) {
                        ForEach(filteredListings) { item in
                            NavigationLink(destination: ItemDetailView(item: item)
                                .environmentObject(dataManager)) {
                                ListingCardView(item: item)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .padding(.bottom, 24)
                }
            }
            .background(Color(UIColor.systemGroupedBackground))
            .navigationTitle("探索")
            .navigationBarTitleDisplayMode(.large)
            .searchable(
                text: $searchText,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: "搜尋貼文、用戶..."
            )
        }
    }
}

// MARK: - 分類篩選按鈕（現代化風格）
struct CategoryFilterButton: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .medium))
                
                Text(title)
                    .font(.system(size: 15, weight: isSelected ? .semibold : .medium))
            }
            .foregroundColor(isSelected ? .white : Color.primary)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                Capsule()
                    .fill(isSelected ? Color(hex: "#3CAEA3") : Color(UIColor.secondarySystemGroupedBackground))
            )
            .shadow(
                color: isSelected ? Color(hex: "#3CAEA3").opacity(0.3) : Color.black.opacity(0.05),
                radius: isSelected ? 8 : 4,
                x: 0,
                y: isSelected ? 4 : 2
            )
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }
}

// MARK: - 貼文卡片視圖
struct ListingCardView: View {
    let item: ListingItem
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // 圖片區域
            if let uiImage = item.uiImage {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 220)
                    .clipped()
            } else {
                // 預設佔位符
                ZStack {
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(hex: "#3CAEA3").opacity(0.15),
                            Color(hex: "#85D1A0").opacity(0.1)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .frame(height: 220)
                    
                    VStack(spacing: 12) {
                        Image(systemName: categoryIcon(for: item.category))
                            .font(.system(size: 50, weight: .light))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color(hex: "#3CAEA3"), Color(hex: "#85D1A0")],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        
                        Text(item.categoryName)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(Color(hex: "#3CAEA3"))
                    }
                }
            }
            
            // 內容區域
            VStack(alignment: .leading, spacing: 14) {
                // 狀態標籤（移到頂部）
                HStack {
                    StatusBadge(status: item.status)
                    Spacer()
                }
                
                // 標題
                Text(item.title)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.primary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                
                // 描述
                Text(item.description)
                    .font(.system(size: 15))
                    .foregroundColor(.secondary)
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)
                
                // 分類與作者
                HStack(spacing: 8) {
                    Image(systemName: "person.circle.fill")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                    
                    Text(item.authorName)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.secondary)
                    
                    Spacer()
                }
                
                Divider()
                    .padding(.vertical, 4)
                
                // 價格與狀態
                HStack(alignment: .center) {
                    if item.category == 2 { // 物物交換
                        HStack(spacing: 6) {
                            Image(systemName: "arrow.left.arrow.right")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(Color(hex: "#3CAEA3"))
                            
                            Text("交換物品")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(Color(hex: "#3CAEA3"))
                        }
                    } else {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(alignment: .firstTextBaseline, spacing: 4) {
                                Text("NT$")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(Color(hex: "#3CAEA3"))
                                
                                Text("\(item.price)")
                                    .font(.system(size: 24, weight: .bold))
                                    .foregroundColor(Color(hex: "#3CAEA3"))
                            }
                            
                            if let deposit = item.deposit {
                                HStack(spacing: 4) {
                                    Image(systemName: "lock.shield")
                                        .font(.system(size: 10))
                                        .foregroundColor(.secondary)
                                    
                                    Text("押金 NT$ \(deposit)")
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                    }
                    
                    Spacer()
                    
                    // 查看詳情按鈕
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.secondary)
                }
            }
            .padding(20)
        }
        .background(Color(UIColor.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: Color.black.opacity(0.08), radius: 12, x: 0, y: 4)
        .shadow(color: Color.black.opacity(0.04), radius: 4, x: 0, y: 2)
    }
    
    // 根據分類返回對應圖示
    private func categoryIcon(for category: Int) -> String {
        switch category {
        case 0: return "cube.box.fill"        // 租借
        case 1: return "hand.raised.fill"     // 幫手
        case 2: return "arrow.left.arrow.right.circle.fill" // 物物交換
        default: return "questionmark.circle.fill"
        }
    }
}

// MARK: - 狀態標籤
struct StatusBadge: View {
    let status: ItemStatus
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: statusIcon)
                .font(.system(size: 10, weight: .bold))
            
            Text(status.displayName)
                .font(.system(size: 12, weight: .semibold))
        }
        .foregroundColor(statusTextColor)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(statusBackgroundColor)
        )
    }
    
    private var statusIcon: String {
        switch status {
        case .available:
            return "checkmark.circle.fill"
        case .processing:
            return "clock.fill"
        case .completed:
            return "checkmark.seal.fill"
        }
    }
    
    private var statusTextColor: Color {
        switch status {
        case .available:
            return Color(hex: "#2D7A5F") // 深綠
        case .processing:
            return Color(hex: "#D97757") // 深橘紅
        case .completed:
            return Color(UIColor.secondaryLabel)
        }
    }
    
    private var statusBackgroundColor: Color {
        switch status {
        case .available:
            return Color(hex: "#85D1A0").opacity(0.2) // 柔和草綠
        case .processing:
            return Color(hex: "#F48B8B").opacity(0.2) // 珊瑚粉紅
        case .completed:
            return Color(UIColor.secondarySystemFill)
        }
    }
}

// MARK: - 自訂圓角擴展
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners
    
    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}


#Preview {
    HomeView()
        .environmentObject(DataManager())
}
