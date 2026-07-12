//
//  DataManager.swift
//  App
//
//  全局資料管理器 - MVVM 架構的 ViewModel 層
//  使用 Firebase Firestore 進行即時資料同步
//

import Foundation
import SwiftUI
import Combine
import FirebaseFirestore

class DataManager: ObservableObject {
    @Published var listings: [ListingItem] = []
    
    private let db = Firestore.firestore()
    private var listingsListener: ListenerRegistration?
    
    init() {
        fetchListings()
    }
    
    deinit {
        listingsListener?.remove()
    }
    
    // MARK: - Public Methods
    
    /// 監聽 Firestore 中的 listings 集合，即時更新資料
    func fetchListings() {
        listingsListener = db.collection("listings")
            .order(by: "createdAt", descending: true)
            .addSnapshotListener { [weak self] querySnapshot, error in
                guard let self = self else { return }
                
                if let error = error {
                    print("❌ Error fetching listings: \(error.localizedDescription)")
                    return
                }
                
                guard let documents = querySnapshot?.documents else {
                    print("⚠️ No documents found")
                    return
                }
                
                self.listings = documents.compactMap { document -> ListingItem? in
                    do {
                        let item = try ListingItem.fromDictionary(
                            document.data(),
                            id: document.documentID
                        )
                        return item
                    } catch {
                        print("❌ Error decoding listing: \(error.localizedDescription)")
                        return nil
                    }
                }
                
                print("✅ Successfully fetched \(self.listings.count) listings")
            }
    }
    
    /// 新增貼文到 Firestore
    func addPost(item: ListingItem) {
        do {
            let data = try item.toDictionary()
            
            db.collection("listings").document(item.id.uuidString).setData(data) { error in
                if let error = error {
                    print("❌ Error adding post: \(error.localizedDescription)")
                } else {
                    print("✅ Successfully added post: \(item.title)")
                }
            }
        } catch {
            print("❌ Error converting item to dictionary: \(error.localizedDescription)")
        }
    }
    
    /// 刪除貼文
    func deletePost(id: UUID) {
        db.collection("listings").document(id.uuidString).delete { error in
            if let error = error {
                print("❌ Error deleting post: \(error.localizedDescription)")
            } else {
                print("✅ Successfully deleted post")
            }
        }
    }
    
    /// 更新貼文狀態
    func updatePostStatus(id: UUID, status: ItemStatus) {
        db.collection("listings").document(id.uuidString).updateData([
            "status": status.rawValue
        ]) { error in
            if let error = error {
                print("❌ Error updating post status: \(error.localizedDescription)")
            } else {
                print("✅ Successfully updated post status to \(status.displayName)")
            }
        }
    }
    
    /// 更新物件狀態（使用 itemId 字串）
    func updateItemStatus(itemId: String, newStatus: ItemStatus) {
        db.collection("listings").document(itemId).updateData([
            "status": newStatus.rawValue
        ]) { error in
            if let error = error {
                print("❌ Error updating item status: \(error.localizedDescription)")
            } else {
                print("✅ Successfully updated item \(itemId) to status: \(newStatus.displayName)")
            }
        }
    }
}
