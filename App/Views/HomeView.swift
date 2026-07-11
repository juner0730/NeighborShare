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
            VStack(spacing: 0) {
                // 搜尋列
                SearchBar(text: $searchText)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                
                // 分類篩選按鈕（現代化風格）
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        CategoryFilterButton(
                            title: "全部",
                            isSelected: selectedCategory == nil,
                            action: { 
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    selectedCategory = nil
                                }
                            }
                        )
                        
                        CategoryFilterButton(
                            title: "租借",
                            isSelected: selectedCategory == 0,
                            action: { 
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    selectedCategory = 0
                                }
                            }
                        )
                        
                        CategoryFilterButton(
                            title: "幫手",
                            isSelected: selectedCategory == 1,
                            action: { 
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    selectedCategory = 1
                                }
                            }
                        )
                        
                        CategoryFilterButton(
                            title: "物物交換",
                            isSelected: selectedCategory == 2,
                            action: { 
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    selectedCategory = 2
                                }
                            }
                        )
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                }
                .background(
                    Color.white
                        .shadow(color: Color.black.opacity(0.03), radius: 2, x: 0, y: 1)
                )
                
                Divider()
                
                // 貼文列表
                ScrollView {
                    VStack(spacing: 16) {
                        ForEach(filteredListings) { item in
                            ListingCardView(item: item)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 20)
                }
                .background(Color(hex: "#F8F9FA")) // 極淺灰背景
            }
            .navigationTitle("搜尋")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

// MARK: - 分類篩選按鈕（現代化風格）
struct CategoryFilterButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: isSelected ? .semibold : .medium))
                .foregroundColor(isSelected ? .white : Color(hex: "#4A4A4A"))
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(isSelected ? Color(hex: "#3CAEA3") : Color(hex: "#F0F0F0"))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(isSelected ? Color(hex: "#3CAEA3") : Color.clear, lineWidth: 1.5)
                )
        }
        .animation(.easeInOut(duration: 0.2), value: isSelected)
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
                    .frame(height: 200)
                    .clipped()
                    .cornerRadius(16, corners: [.topLeft, .topRight])
            } else {
                // 預設佔位符
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(hex: "#85D1A0").opacity(0.2)) // 柔和草綠
                        .frame(height: 200)
                    
                    Image(systemName: categoryIcon(for: item.category))
                        .font(.system(size: 60))
                        .foregroundColor(Color(hex: "#85D1A0"))
                }
                .cornerRadius(16, corners: [.topLeft, .topRight])
            }
            
            // 內容區域
            VStack(alignment: .leading, spacing: 12) {
                // 標題
                Text(item.title)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.primary)
                    .lineLimit(2)
                
                // 描述
                Text(item.description)
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
                    .lineLimit(2)
                
                // 分類與作者
                HStack {
                    Text(item.categoryName)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Color(hex: "#3CAEA3"))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Color(hex: "#3CAEA3").opacity(0.1))
                        .cornerRadius(8)
                    
                    Text("by \(item.authorName)")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                    
                    Spacer()
                }
                
                Divider()
                
                // 價格與狀態
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        if item.category == 2 { // 物物交換
                            Text("交換物品")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.primary)
                        } else {
                            Text("NT$ \(item.price)")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(Color(hex: "#3CAEA3"))
                            
                            if let deposit = item.deposit {
                                Text("押金 NT$ \(deposit)")
                                    .font(.system(size: 12))
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    
                    Spacer()
                    
                    // 狀態標籤
                    StatusBadge(status: item.status)
                }
            }
            .padding(16)
        }
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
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
        Text(status.displayName)
            .font(.system(size: 12, weight: .semibold))
            .foregroundColor(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(statusColor)
            .cornerRadius(12)
    }
    
    private var statusColor: Color {
        switch status {
        case .available:
            return Color(hex: "#85D1A0") // 柔和草綠
        case .processing:
            return Color(hex: "#F48B8B") // 珊瑚粉紅
        case .completed:
            return Color.gray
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

// MARK: - 搜尋列
struct SearchBar: View {
    @Binding var text: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            
            TextField("搜尋貼文、用戶...", text: $text)
                .textFieldStyle(PlainTextFieldStyle())
            
            if !text.isEmpty {
                Button(action: {
                    text = ""
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                }
            }
        }
        .padding(12)
        .background(Color(hex: "#F0F0F0"))
        .cornerRadius(12)
    }
}

// MARK: - Color Hex Extension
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

#Preview {
    HomeView()
        .environmentObject(DataManager())
}
