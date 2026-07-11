//
//  MainTabView.swift
//  App
//
//  主要 TabView 導航結構
//

import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var dataManager: DataManager
    
    var body: some View {
        TabView {
            // 首頁
            HomeView()
                .tabItem {
                    Label("首頁", systemImage: "house.fill")
                }
            
            // 發布頁面
            PostView()
                .tabItem {
                    Label("發布", systemImage: "plus.circle.fill")
                }
            
            // 個人主頁（暫時佔位）
            Text("個人主頁")
                .font(.title)
                .foregroundColor(.gray)
                .tabItem {
                    Label("我的", systemImage: "person.fill")
                }
        }
        .accentColor(Color(hex: "#3CAEA3")) // 湖水藍主色調
    }
}

// MARK: - Color Extension (支援 Hex 色碼)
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
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

#Preview {
    MainTabView()
        .environmentObject(DataManager())
}
