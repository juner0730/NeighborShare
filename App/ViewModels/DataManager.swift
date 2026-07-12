//
//  DataManager.swift
//  App
//
//  全局資料管理器 - MVVM 架構的 ViewModel 層
//

import Foundation
import SwiftUI
import Combine

class DataManager: ObservableObject {
    @Published var listings: [ListingItem] = []
    
    init() {
        loadMockData()
    }
    
    // MARK: - Public Methods
    
    /// 新增貼文
    func addPost(item: ListingItem) {
        listings.append(item)
    }
    
    /// 刪除貼文
    func deletePost(id: UUID) {
        listings.removeAll { $0.id == id }
    }
    
    // MARK: - Private Methods
    
    /// 載入假資料（用於測試與開發）
    private func loadMockData() {
        listings = [
            // 租借類別
            ListingItem(
                title: "MacBook Pro 16吋 出租",
                description: "2023年款 M3 Pro 晶片，適合影片剪輯、程式開發。配件齊全，狀況良好。短租、長租皆可討論，歡迎面交確認機況。",
                authorName: "科技阿宅",
                category: 0,
                price: 800,
                deposit: 5000
            ),
            
            // 幫手類別
            ListingItem(
                title: "搬家小幫手徵求中",
                description: "下週六需要搬家到新北市，物品不多但有些重物需要協助。預計3-4小時完成，提供午餐和車馬費，地點近捷運站。",
                authorName: "小美",
                category: 1,
                price: 500
            ),
            
            // 物物交換類別
            ListingItem(
                title: "全新藍芽耳機換咖啡機",
                description: "Sony WH-1000XM5 全新未拆封（朋友送的重複禮物），想換一台膠囊咖啡機或手沖咖啡器具組。可約面交確認品項，誠可議。",
                authorName: "咖啡愛好者",
                category: 2,
                price: 0
            )
        ]
    }
}
