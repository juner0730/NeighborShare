//
//  NotificationView.swift
//  App
//
//  通知列表視圖 - 顯示系統通知、新訊息、交換邀請等
//

import SwiftUI

struct NotificationView: View {
    @Environment(\.dismiss) var dismiss
    @State private var notifications: [NotificationItem] = []
    
    var body: some View {
        NavigationView {
            Group {
                if notifications.isEmpty {
                    // 空狀態
                    VStack(spacing: 20) {
                        Image(systemName: "bell.slash.circle.fill")
                            .font(.system(size: 80, weight: .light))
                            .foregroundColor(Color(hex: "#3CAEA3").opacity(0.3))
                        
                        Text("目前沒有通知")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.primary)
                        
                        Text("當有新的訊息或活動時，會顯示在這裡")
                            .font(.system(size: 15))
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color(UIColor.systemGroupedBackground))
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(notifications) { notification in
                                NotificationRow(notification: notification)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 16)
                    }
                    .background(Color(UIColor.systemGroupedBackground))
                }
            }
            .navigationTitle("通知")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("關閉") {
                        dismiss()
                    }
                    .foregroundColor(Color(hex: "#3CAEA3"))
                }
                
                if !notifications.isEmpty {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("全部已讀") {
                            markAllAsRead()
                        }
                        .foregroundColor(Color(hex: "#3CAEA3"))
                    }
                }
            }
            .onAppear {
                loadNotifications()
            }
        }
    }
    
    private func loadNotifications() {
        // 載入模擬通知資料
        notifications = [
            NotificationItem(
                id: UUID(),
                type: .message,
                title: "新訊息",
                message: "科技阿宅 向您發送了一則訊息",
                timestamp: Date().addingTimeInterval(-300),
                isRead: false
            ),
            NotificationItem(
                id: UUID(),
                type: .exchange,
                title: "交換邀請",
                message: "小明 想用 iPhone 13 交換您的 MacBook Air",
                timestamp: Date().addingTimeInterval(-3600),
                isRead: false
            ),
            NotificationItem(
                id: UUID(),
                type: .rental,
                title: "租借確認",
                message: "您的 MacBook Pro 租借申請已被接受",
                timestamp: Date().addingTimeInterval(-7200),
                isRead: true
            ),
            NotificationItem(
                id: UUID(),
                type: .task,
                title: "任務提醒",
                message: "您接受的「搬家幫手」任務即將開始",
                timestamp: Date().addingTimeInterval(-86400),
                isRead: true
            ),
            NotificationItem(
                id: UUID(),
                type: .system,
                title: "系統通知",
                message: "歡迎使用社區共享平台！",
                timestamp: Date().addingTimeInterval(-172800),
                isRead: true
            )
        ]
    }
    
    private func markAllAsRead() {
        withAnimation {
            for index in notifications.indices {
                notifications[index].isRead = true
            }
        }
    }
}

// MARK: - 通知項目模型
struct NotificationItem: Identifiable {
    let id: UUID
    let type: NotificationType
    let title: String
    let message: String
    let timestamp: Date
    var isRead: Bool
}

enum NotificationType {
    case message
    case exchange
    case rental
    case task
    case system
    
    var icon: String {
        switch self {
        case .message: return "message.fill"
        case .exchange: return "arrow.left.arrow.right.circle.fill"
        case .rental: return "cube.box.fill"
        case .task: return "hand.raised.fill"
        case .system: return "bell.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .message: return Color(hex: "#3CAEA3")
        case .exchange: return Color(hex: "#F48B8B")
        case .rental: return Color(hex: "#85D1A0")
        case .task: return Color.orange
        case .system: return Color.blue
        }
    }
}

// MARK: - 通知行視圖
struct NotificationRow: View {
    let notification: NotificationItem
    
    var body: some View {
        HStack(spacing: 16) {
            // 圖標
            ZStack {
                Circle()
                    .fill(notification.type.color.opacity(0.15))
                    .frame(width: 50, height: 50)
                
                Image(systemName: notification.type.icon)
                    .font(.system(size: 22, weight: .medium))
                    .foregroundColor(notification.type.color)
            }
            
            // 內容
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(notification.title)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.primary)
                    
                    Spacer()
                    
                    if !notification.isRead {
                        Circle()
                            .fill(Color(hex: "#3CAEA3"))
                            .frame(width: 8, height: 8)
                    }
                }
                
                Text(notification.message)
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
                    .lineLimit(2)
                
                Text(timeAgoString(from: notification.timestamp))
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }
        }
        .padding(16)
        .background(
            notification.isRead ?
            Color(UIColor.systemBackground) :
            Color(hex: "#3CAEA3").opacity(0.05)
        )
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
    }
    
    private func timeAgoString(from date: Date) -> String {
        let interval = Date().timeIntervalSince(date)
        
        if interval < 60 {
            return "剛剛"
        } else if interval < 3600 {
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

#Preview {
    NotificationView()
}
