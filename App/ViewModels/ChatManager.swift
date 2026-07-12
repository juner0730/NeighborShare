//
//  ChatManager.swift
//  App
//
//  聊天管理器 - 處理 Firebase Firestore 即時訊息
//

import Foundation
import SwiftUI
import Combine
import FirebaseFirestore

class ChatManager: ObservableObject {
    @Published var conversations: [Conversation] = []
    @Published var messages: [String: [ChatMessage]] = [:] // chatId -> messages
    
    private let db = Firestore.firestore()
    private var conversationsListener: ListenerRegistration?
    private var messagesListeners: [String: ListenerRegistration] = [:]
    
    var currentUserId: String = "currentUser" // 應從 AuthManager 獲取
    
    deinit {
        conversationsListener?.remove()
        messagesListeners.values.forEach { $0.remove() }
    }
    
    // MARK: - 監聽對話列表
    func fetchConversations() {
        conversationsListener = db.collection("conversations")
            .whereField("participants", arrayContains: currentUserId)
            .order(by: "lastMessageTimestamp", descending: true)
            .addSnapshotListener { [weak self] querySnapshot, error in
                guard let self = self else { return }
                
                if let error = error {
                    print("❌ Error fetching conversations: \(error.localizedDescription)")
                    return
                }
                
                guard let documents = querySnapshot?.documents else {
                    print("⚠️ No conversations found")
                    return
                }
                
                self.conversations = documents.compactMap { document -> Conversation? in
                    let data = document.data()
                    
                    guard let participants = data["participants"] as? [String],
                          let lastMessage = data["lastMessage"] as? String,
                          let timestamp = data["lastMessageTimestamp"] as? Timestamp else {
                        return nil
                    }
                    
                    // 找出對方的 ID
                    let otherUserId = participants.first { $0 != self.currentUserId } ?? ""
                    let userName = data["otherUserName"] as? String ?? "未知用戶"
                    
                    // 獲取未讀數量
                    let unreadCount = (data["unreadCount_\(self.currentUserId)"] as? Int) ?? 0
                    
                    return Conversation(
                        id: UUID(uuidString: document.documentID) ?? UUID(),
                        chatId: document.documentID,
                        userName: userName,
                        lastMessage: lastMessage,
                        timestamp: timestamp.dateValue(),
                        unreadCount: unreadCount,
                        userAvatar: "person.circle.fill"
                    )
                }
                
                print("✅ Successfully fetched \(self.conversations.count) conversations")
            }
    }
    
    // MARK: - 監聽特定聊天室的訊息
    func listenForMessages(chatId: String) {
        // 如果已經在監聽，先移除
        messagesListeners[chatId]?.remove()
        
        messagesListeners[chatId] = db.collection("chats")
            .document(chatId)
            .collection("messages")
            .order(by: "timestamp", descending: false)
            .addSnapshotListener { [weak self] querySnapshot, error in
                guard let self = self else { return }
                
                if let error = error {
                    print("❌ Error fetching messages: \(error.localizedDescription)")
                    return
                }
                
                guard let documents = querySnapshot?.documents else {
                    print("⚠️ No messages found")
                    return
                }
                
                let fetchedMessages = documents.compactMap { document -> ChatMessage? in
                    let data = document.data()
                    
                    guard let text = data["text"] as? String,
                          let senderId = data["senderId"] as? String,
                          let timestamp = data["timestamp"] as? Timestamp else {
                        return nil
                    }
                    
                    return ChatMessage(
                        id: UUID(uuidString: document.documentID) ?? UUID(),
                        text: text,
                        isFromCurrentUser: senderId == self.currentUserId,
                        timestamp: timestamp.dateValue(),
                        senderId: senderId
                    )
                }
                
                self.messages[chatId] = fetchedMessages
                
                // 檢查是否有新訊息（不是當前用戶發送的）
                if let lastMessage = fetchedMessages.last,
                   !lastMessage.isFromCurrentUser {
                    // 更新未讀數量
                    self.incrementUnreadCount(chatId: chatId)
                }
                
                print("✅ Successfully fetched \(fetchedMessages.count) messages for chat \(chatId)")
            }
    }
    
    // MARK: - 發送訊息
    func sendMessage(text: String, to recipientId: String, chatId: String? = nil) {
        let messageText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !messageText.isEmpty else { return }
        
        // 如果沒有 chatId，創建新的對話
        if let existingChatId = chatId {
            sendMessageToExistingChat(text: messageText, chatId: existingChatId)
        } else {
            createNewChatAndSendMessage(text: messageText, recipientId: recipientId)
        }
    }
    
    private func sendMessageToExistingChat(text: String, chatId: String) {
        let messageData: [String: Any] = [
            "text": text,
            "senderId": currentUserId,
            "timestamp": Timestamp(date: Date())
        ]
        
        // 添加訊息到子集合
        db.collection("chats")
            .document(chatId)
            .collection("messages")
            .addDocument(data: messageData) { [weak self] error in
                if let error = error {
                    print("❌ Error sending message: \(error.localizedDescription)")
                } else {
                    print("✅ Message sent successfully")
                    // 更新對話的最後訊息
                    self?.updateLastMessage(chatId: chatId, text: text)
                }
            }
    }
    
    private func createNewChatAndSendMessage(text: String, recipientId: String) {
        let chatId = UUID().uuidString
        
        let chatData: [String: Any] = [
            "participants": [currentUserId, recipientId],
            "lastMessage": text,
            "lastMessageTimestamp": Timestamp(date: Date()),
            "otherUserName": "新用戶", // 應從用戶資料庫獲取
            "unreadCount_\(currentUserId)": 0,
            "unreadCount_\(recipientId)": 1
        ]
        
        // 創建對話
        db.collection("conversations").document(chatId).setData(chatData) { [weak self] error in
            if let error = error {
                print("❌ Error creating chat: \(error.localizedDescription)")
            } else {
                print("✅ Chat created successfully")
                // 發送第一條訊息
                self?.sendMessageToExistingChat(text: text, chatId: chatId)
            }
        }
    }
    
    // MARK: - 更新最後訊息
    private func updateLastMessage(chatId: String, text: String) {
        db.collection("conversations").document(chatId).updateData([
            "lastMessage": text,
            "lastMessageTimestamp": Timestamp(date: Date())
        ]) { error in
            if let error = error {
                print("❌ Error updating last message: \(error.localizedDescription)")
            }
        }
    }
    
    // MARK: - 增加未讀數量
    private func incrementUnreadCount(chatId: String) {
        db.collection("conversations").document(chatId).updateData([
            "unreadCount_\(currentUserId)": FieldValue.increment(Int64(1))
        ]) { error in
            if let error = error {
                print("❌ Error incrementing unread count: \(error.localizedDescription)")
            }
        }
    }
    
    // MARK: - 標記為已讀
    func markAsRead(chatId: String) {
        db.collection("conversations").document(chatId).updateData([
            "unreadCount_\(currentUserId)": 0
        ]) { error in
            if let error = error {
                print("❌ Error marking as read: \(error.localizedDescription)")
            } else {
                print("✅ Marked chat \(chatId) as read")
            }
        }
    }
    
    // MARK: - 停止監聽特定聊天室
    func stopListeningToMessages(chatId: String) {
        messagesListeners[chatId]?.remove()
        messagesListeners.removeValue(forKey: chatId)
    }
}
