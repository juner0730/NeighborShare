//
//  MainTabView.swift
//  App
//
//  主要 TabView 導航結構 - 漂浮式底部導航列
//

import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var dataManager: DataManager
    @EnvironmentObject var authManager: AuthManager
    @State private var selectedTab = 0
    
    var body: some View {
        ZStack(alignment: .bottom) {
            // 主要內容區域
            Group {
                switch selectedTab {
                case 0:
                    HomeView()
                case 1:
                    ChatView()
                case 2:
                    PostView()
                case 3:
                    ProfileView()
                default:
                    HomeView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            // 漂浮式底部導航列
            FloatingTabBar(selectedTab: $selectedTab)
                .padding(.horizontal, 20)
                .padding(.bottom, 10)
        }
        .edgesIgnoringSafeArea(.bottom)
    }
}

// MARK: - 漂浮式底部導航列
struct FloatingTabBar: View {
    @Binding var selectedTab: Int
    
    var body: some View {
        HStack(spacing: 0) {
            // 首頁（搜尋）按鈕
            TabBarButton(
                icon: "magnifyingglass",
                title: "搜尋",
                isSelected: selectedTab == 0,
                action: { selectedTab = 0 }
            )
            
            Spacer()
            
            // 聊天按鈕
            TabBarButton(
                icon: "message.fill",
                title: "聊天",
                isSelected: selectedTab == 1,
                action: { selectedTab = 1 }
            )
            
            Spacer()
            
            // 發布按鈕
            TabBarButton(
                icon: "plus.circle.fill",
                title: "發布",
                isSelected: selectedTab == 2,
                action: { selectedTab = 2 }
            )
            
            Spacer()
            
            // 我的按鈕
            TabBarButton(
                icon: "person.fill",
                title: "我的",
                isSelected: selectedTab == 3,
                action: { selectedTab = 3 }
            )
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 25)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 5)
        )
    }
}

// MARK: - 單個 Tab 按鈕
struct TabBarButton: View {
    let icon: String
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(isSelected ? Color(hex: "#3CAEA3") : Color.gray)
                
                Text(title)
                    .font(.system(size: 10, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(isSelected ? Color(hex: "#3CAEA3") : Color.gray)
            }
        }
    }
}

#Preview {
    MainTabView()
        .environmentObject(DataManager())
}
