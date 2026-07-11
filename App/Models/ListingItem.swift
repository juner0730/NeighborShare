//
//  ListingItem.swift
//  App
//
//  資料模型 - 貼文項目
//

import Foundation
import SwiftUI
import FirebaseFirestore

// MARK: - 貼文狀態
enum ItemStatus: String, Codable {
    case available = "available"
    case processing = "processing"
    case completed = "completed"
    
    var displayName: String {
        switch self {
        case .available: return "可用"
        case .processing: return "處理中"
        case .completed: return "已完成"
        }
    }
}

// MARK: - 貼文項目
struct ListingItem: Identifiable, Codable {
    var id: UUID
    var title: String
    var description: String
    var authorName: String
    var category: Int
    var price: Int
    var deposit: Int?
    var status: ItemStatus
    var createdAt: Date
    var imageURL: String?
    
    var uiImage: UIImage? {
        get { nil }
        set { }
    }
    
    var categoryName: String {
        switch category {
        case 0: return "租借"
        case 1: return "幫手"
        case 2: return "物物交換"
        default: return "未知"
        }
    }
    
    init(
        id: UUID = UUID(),
        title: String,
        description: String,
        authorName: String,
        category: Int,
        price: Int,
        deposit: Int? = nil,
        status: ItemStatus = .available,
        createdAt: Date = Date(),
        imageURL: String? = nil
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.authorName = authorName
        self.category = category
        self.price = price
        self.deposit = deposit
        self.status = status
        self.createdAt = createdAt
        self.imageURL = imageURL
    }
    
    func toDictionary() throws -> [String: Any] {
        var dict: [String: Any] = [
            "id": id.uuidString,
            "title": title,
            "description": description,
            "authorName": authorName,
            "category": category,
            "price": price,
            "status": status.rawValue,
            "createdAt": Timestamp(date: createdAt)
        ]
        
        if let deposit = deposit {
            dict["deposit"] = deposit
        }
        
        if let imageURL = imageURL {
            dict["imageURL"] = imageURL
        }
        
        return dict
    }
    
    static func fromDictionary(_ data: [String: Any], id documentID: String? = nil) throws -> ListingItem {
        guard let title = data["title"] as? String,
              let description = data["description"] as? String,
              let authorName = data["authorName"] as? String,
              let category = data["category"] as? Int,
              let price = data["price"] as? Int else {
            throw NSError(domain: "ListingItem", code: 1, userInfo: [NSLocalizedDescriptionKey: "Missing required fields"])
        }
        
        let itemID: UUID
        if let idString = data["id"] as? String, let uuid = UUID(uuidString: idString) {
            itemID = uuid
        } else {
            itemID = UUID()
        }
        
        let statusString = data["status"] as? String ?? "available"
        let status = ItemStatus(rawValue: statusString) ?? .available
        
        let createdAt: Date
        if let timestamp = data["createdAt"] as? Timestamp {
            createdAt = timestamp.dateValue()
        } else {
            createdAt = Date()
        }
        
        return ListingItem(
            id: itemID,
            title: title,
            description: description,
            authorName: authorName,
            category: category,
            price: price,
            deposit: data["deposit"] as? Int,
            status: status,
            createdAt: createdAt,
            imageURL: data["imageURL"] as? String
        )
    }
}
