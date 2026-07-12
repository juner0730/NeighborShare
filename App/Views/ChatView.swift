//
//  ChatView.swift
//  App
//
//  聊天頁面 - 顯示所有對話列表
//

import SwiftUI

struct ChatView: View {
    @EnvironmentObject var authManager: AuthManager
    @State private var conversations: [Conversation] = []
    
    var body: some View {
        NavigationView {
            VStack {
                if conversations.isEmpty {
                    // 空狀態
                    VStack(spacing: 20) {
                        Image(systemName: "message.circle.fill")
                            .font(.system(size: 80))
                            .foregroundColor(Color(hex: "#3CAEA3").opacity(0.3))
                        
                        Text("尚未有對話")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.secondary)
                        
                        Text("開始與社區鄰居交流吧！")
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    // 對話列表
                    List {
                        ForEach(conversations) { conversation in
                            NavigationLink(destination: ChatDetailView(conversation: conversation)) {
                                ConversationRow(conversation: conversation)
                            }
                        }
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .navigationTitle("聊天")
            .navigationBarTitleDisplayMode(.large)
            .toolbar(.hidden, for: .tabBar)
            .onAppear {
                loadConversations()
            }
        }
    }
    
    private func loadConversations() {
        // 載入假資料（實際應從 Firebase 讀取）
        conversations = [
            Conversation(
                id: UUID(),
                chatId: UUID().uuidString,
                userName: "科技阿宅",
                lastMessage: "MacBook 還可以租嗎？",
                timestamp: Date().addingTimeInterval(-3600),
                unreadCount: 2,
                userAvatar: "person.circle.fill"
            ),
            Conversation(
                id: UUID(),
                chatId: UUID().uuidString,
                userName: "小美",
                lastMessage: "謝謝你的幫忙！",
                timestamp: Date().addingTimeInterval(-7200),
                unreadCount: 0,
                userAvatar: "person.circle.fill"
            ),
            Conversation(
                id: UUID(),
                chatId: UUID().uuidString,
                userName: "咖啡愛好者",
                lastMessage: "我有一台膠囊咖啡機可以交換",
                timestamp: Date().addingTimeInterval(-86400),
                unreadCount: 1,
                userAvatar: "person.circle.fill"
            )
        ]
    }
}

// MARK: - 對話模型
struct Conversation: Identifiable {
    let id: UUID
    let chatId: String
    let userName: String
    let lastMessage: String
    let timestamp: Date
    let unreadCount: Int
    let userAvatar: String
}

// MARK: - 對話列表項目
struct ConversationRow: View {
    let conversation: Conversation
    
    var body: some View {
        HStack(spacing: 12) {
            // 用戶頭像
            Image(systemName: conversation.userAvatar)
                .font(.system(size: 50))
                .foregroundColor(Color(hex: "#3CAEA3"))
                .frame(width: 60, height: 60)
                .background(Color(hex: "#3CAEA3").opacity(0.1))
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(conversation.userName)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                    
                    Spacer()
                    
                    Text(timeAgoString(from: conversation.timestamp))
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Text(conversation.lastMessage)
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                    
                    Spacer()
                    
                    if conversation.unreadCount > 0 {
                        Text("\(conversation.unreadCount)")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                            .frame(minWidth: 20, minHeight: 20)
                            .background(Color(hex: "#F48B8B"))
                            .clipShape(Circle())
                    }
                }
            }
        }
        .padding(.vertical, 8)
    }
    
    private func timeAgoString(from date: Date) -> String {
        let interval = Date().timeIntervalSince(date)
        
        if interval < 3600 {
            let minutes = Int(interval / 60)
            return "\(minutes)分鐘前"
        } else if interval < 86400 {
            let hours = Int(interval / 3600)
            return "\(hours)小時前"
        } else {
            let days = Int(interval / 86400)
            return "\(days)天前"
        }
    }
}

// MARK: - 聊天詳細頁面
struct ChatDetailView: View {
    let conversation: Conversation
    @State private var messageText: String = ""
    @State private var messages: [ChatMessage] = []
    @FocusState private var isInputFocused: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            // 訊息列表
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(messages) { message in
                        ChatBubble(message: message)
                    }
                }
                .padding()
            }
            
            Divider()
            
            // 輸入框
            HStack(spacing: 12) {
                TextField("輸入訊息...", text: $messageText)
                    .textFieldStyle(PlainTextFieldStyle())
                    .padding(12)
                    .background(Color(hex: "#F0F0F0"))
                    .cornerRadius(20)
                    .focused($isInputFocused)
                
                Button(action: sendMessage) {
                    Image(systemName: "paperplane.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.white)
                        .frame(width: 44, height: 44)
                        .background(
                            messageText.isEmpty ? Color.gray : Color(hex: "#3CAEA3")
                        )
                        .clipShape(Circle())
                }
                .disabled(messageText.isEmpty)
            }
            .padding()
        }
        .navigationTitle(conversation.userName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .onAppear {
            loadMessages()
        }
    }
    
    private func loadMessages() {
        // 載入假資料
        messages = [
            ChatMessage(id: UUID(), text: "你好！我對你的 MacBook 有興趣", isFromCurrentUser: true, timestamp: Date().addingTimeInterval(-7200), senderId: "currentUser"),
            ChatMessage(id: UUID(), text: "你好！歡迎詢問，有什麼想了解的嗎？", isFromCurrentUser: false, timestamp: Date().addingTimeInterval(-7100), senderId: "otherUser"),
            ChatMessage(id: UUID(), text: "請問可以租多久？", isFromCurrentUser: true, timestamp: Date().addingTimeInterval(-7000), senderId: "currentUser"),
            ChatMessage(id: UUID(), text: "短租長租都可以，我們可以討論", isFromCurrentUser: false, timestamp: Date().addingTimeInterval(-6900), senderId: "otherUser")
        ]
    }
    
    private func sendMessage() {
        guard !messageText.isEmpty else { return }
        
        let newMessage = ChatMessage(
            id: UUID(),
            text: messageText,
            isFromCurrentUser: true,
            timestamp: Date(),
            senderId: "currentUser"
        )
        
        messages.append(newMessage)
        messageText = ""
    }
}

// MARK: - 訊息模型
struct ChatMessage: Identifiable {
    let id: UUID
    let text: String
    let isFromCurrentUser: Bool
    let timestamp: Date
    let senderId: String
}

// MARK: - 聊天氣泡
struct ChatBubble: View {
    let message: ChatMessage
    
    var body: some View {
        HStack {
            if message.isFromCurrentUser {
                Spacer()
            }
            
            VStack(alignment: message.isFromCurrentUser ? .trailing : .leading, spacing: 4) {
                Text(message.text)
                    .font(.system(size: 15))
                    .foregroundColor(message.isFromCurrentUser ? .white : .primary)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(
                        message.isFromCurrentUser ? 
                        Color(hex: "#3CAEA3") : 
                        Color(hex: "#F0F0F0")
                    )
                    .cornerRadius(18)
                
                Text(timeString(from: message.timestamp))
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
            }
            
            if !message.isFromCurrentUser {
                Spacer()
            }
        }
    }
    
    private func timeString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }
}

#Preview {
    ChatView()
        .environmentObject(AuthManager())
}
