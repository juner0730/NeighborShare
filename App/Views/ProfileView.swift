//
//  ProfileView.swift
//  App
//
//  個人主頁 - 顯示用戶資訊、貼文、交易紀錄與設定
//

import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var dataManager: DataManager
    @EnvironmentObject var authManager: AuthManager
    @State private var showSettings = false
    @State private var showNotifications = false
    
    // 模擬當前用戶資訊
    private let currentUserName = "王小明"
    private let currentUserScore = 95
    
    var body: some View {
        NavigationView {
            List {
                // 用戶資訊區塊
                Section {
                    HStack(spacing: 16) {
                        // 用戶頭像
                        Image(systemName: "person.circle.fill")
                            .resizable()
                            .frame(width: 80, height: 80)
                            .foregroundColor(Color(hex: "#3CAEA3"))
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text(currentUserName)
                                .font(.system(size: 22, weight: .bold))
                            
                            HStack(spacing: 4) {
                                Image(systemName: "star.fill")
                                    .foregroundColor(.yellow)
                                    .font(.system(size: 14))
                                
                                Text("信用評分：\(currentUserScore)")
                                    .font(.system(size: 14))
                                    .foregroundColor(.secondary)
                            }
                        }
                        
                        Spacer()
                    }
                    .padding(.vertical, 8)
                }
                
                // 我的貼文
                Section(header: Text("我的貼文")) {
                    let myListings = dataManager.listings.filter { $0.authorName == currentUserName }
                    
                    if myListings.isEmpty {
                        Text("尚未有貼文活動")
                            .foregroundColor(.secondary)
                            .font(.system(size: 14))
                            .padding(.vertical, 8)
                    } else {
                        ForEach(myListings) { item in
                            VStack(alignment: .leading, spacing: 6) {
                                Text(item.title)
                                    .font(.system(size: 16, weight: .semibold))
                                
                                HStack {
                                    Text(item.categoryName)
                                        .font(.system(size: 12))
                                        .foregroundColor(Color(hex: "#3CAEA3"))
                                    
                                    Spacer()
                                    
                                    Text(item.status.displayName)
                                        .font(.system(size: 12))
                                        .foregroundColor(.secondary)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
                
                // 交易紀錄
                Section(header: Text("交易紀錄")) {
                    let completedListings = dataManager.listings.filter { 
                        $0.authorName == currentUserName && $0.status == .completed 
                    }
                    
                    if completedListings.isEmpty {
                        Text("尚未有完成的交易")
                            .foregroundColor(.secondary)
                            .font(.system(size: 14))
                            .padding(.vertical, 8)
                    } else {
                        ForEach(completedListings) { item in
                            VStack(alignment: .leading, spacing: 6) {
                                Text(item.title)
                                    .font(.system(size: 16, weight: .semibold))
                                
                                Text("已完成 - \(item.categoryName)")
                                    .font(.system(size: 12))
                                    .foregroundColor(.secondary)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
                
                // 設定
                Section(header: Text("設定")) {
                    NavigationLink(destination: FAQView()) {
                        HStack {
                            Image(systemName: "questionmark.circle")
                                .foregroundColor(Color(hex: "#3CAEA3"))
                            Text("常見問題")
                        }
                    }
                    
                    NavigationLink(destination: ContactView()) {
                        HStack {
                            Image(systemName: "envelope")
                                .foregroundColor(Color(hex: "#3CAEA3"))
                            Text("聯絡客服")
                        }
                    }
                    
                    Button(action: {
                        authManager.logout()
                    }) {
                        HStack {
                            Image(systemName: "arrow.right.square")
                                .foregroundColor(.red)
                            Text("登出")
                                .foregroundColor(.red)
                        }
                    }
                }
            }
            .navigationTitle("個人主頁")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { showSettings = true }) {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 20))
                            .foregroundColor(Color(hex: "#3CAEA3"))
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showNotifications = true }) {
                        ZStack(alignment: .topTrailing) {
                            Image(systemName: "bell.fill")
                                .font(.system(size: 20))
                                .foregroundColor(Color(hex: "#3CAEA3"))
                            
                            // 未讀通知小紅點
                            Circle()
                                .fill(Color.red)
                                .frame(width: 8, height: 8)
                                .offset(x: 4, y: -4)
                        }
                    }
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
            .sheet(isPresented: $showNotifications) {
                NotificationView()
            }
        }
    }
}

// MARK: - 常見問題頁面
struct FAQView: View {
    var body: some View {
        List {
            Section("使用說明") {
                Text("如何發布貼文？")
                    .font(.system(size: 14, weight: .semibold))
                Text("點擊底部「發布」按鈕，選擇類別後填寫相關資訊即可。")
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
            }
            
            Section("安全須知") {
                Text("如何確保交易安全？")
                    .font(.system(size: 14, weight: .semibold))
                Text("建議面交確認物品狀況，並保留交易紀錄。")
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
            }
        }
        .navigationTitle("常見問題")
    }
}

// MARK: - 聯絡客服頁面
struct ContactView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "envelope.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(Color(hex: "#3CAEA3"))
            
            Text("聯絡客服")
                .font(.system(size: 24, weight: .bold))
            
            Text("如有任何問題，請透過以下方式聯繫我們：")
                .font(.system(size: 14))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: "envelope.fill")
                        .foregroundColor(Color(hex: "#3CAEA3"))
                    Text("support@community.app")
                        .font(.system(size: 14))
                }
                
                HStack {
                    Image(systemName: "phone.fill")
                        .foregroundColor(Color(hex: "#3CAEA3"))
                    Text("0800-123-456")
                        .font(.system(size: 14))
                }
            }
            
            Spacer()
        }
        .padding(.top, 40)
        .navigationTitle("聯絡客服")
    }
}

#Preview {
    ProfileView()
        .environmentObject(DataManager())
}
