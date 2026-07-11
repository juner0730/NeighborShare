//
//  Models.swift
//  App
//
//  資料模型定義
//
//  設計風格色系參考：
//  - Primary (主色調): 湖水藍/晴空藍 #3CAEA3 或 #5C9CE6
//  - Secondary (輔助色): 柔和草綠 #85D1A0
//  - Accent (點綴色): 珊瑚粉紅 #F48B8B
//  - Background (背景色): 純白或極淺灰 #F8F9FA
//

import Foundation
import UIKit

// MARK: - ItemStatus Enum
enum ItemStatus: Int, Codable {
    case available = 0      // 可用
    case processing = 1     // 處理中
    case completed = 2      // 已完成
    
    var displayName: String {
        switch self {
        case .available: return "可借用"
        case .processing: return "處理中"
        case .completed: return "已完成"
        }
    }
}

// MARK: - ListingItem Model
struct ListingItem: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var description: String
    var authorName: String
    var category: Int           // 0:租借, 1:幫手, 2:物物交換
    var price: Int
    var deposit: Int?           // 押金（可選）
    var status: ItemStatus
    var uiImage: UIImage?       // 支援真實照片上傳（不會被編碼）
    
    // 自訂 CodingKeys 以忽略 uiImage
    enum CodingKeys: String, CodingKey {
        case id, title, description, authorName, category, price, deposit, status
    }
    
    // 分類名稱輔助屬性
    var categoryName: String {
        switch category {
        case 0: return "租借"
        case 1: return "幫手"
        case 2: return "物物交換"
        default: return "未知"
        }
    }
    
    // 初始化方法
    init(id: UUID = UUID(),
         title: String,
         description: String,
         authorName: String,
         category: Int,
         price: Int,
         deposit: Int? = nil,
         status: ItemStatus = .available,
         uiImage: UIImage? = nil) {
        self.id = id
        self.title = title
        self.description = description
        self.authorName = authorName
        self.category = category
        self.price = price
        self.deposit = deposit
        self.status = status
        self.uiImage = uiImage
    }
    
    // 手動實作 Equatable，忽略 uiImage 屬性
    static func == (lhs: ListingItem, rhs: ListingItem) -> Bool {
        return lhs.id == rhs.id &&
               lhs.title == rhs.title &&
               lhs.description == rhs.description &&
               lhs.authorName == rhs.authorName &&
               lhs.category == rhs.category &&
               lhs.price == rhs.price &&
               lhs.deposit == rhs.deposit &&
               lhs.status == rhs.status
    }
}
