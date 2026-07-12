//
//  ItemDetailView.swift
//  App
//
//  物品詳情視圖 - 根據分類顯示不同的互動介面
//

import SwiftUI

struct ItemDetailView: View {
    let item: ListingItem
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var dataManager: DataManager
    @State private var selectedDate = Date()
    @State private var showDatePicker = false
    @State private var showExchangeSheet = false
    @State private var showSuccessAlert = false
    @State private var currentImageIndex = 0
    
    var body: some View {
        ZStack(alignment: .bottom) {
            ScrollView {
                VStack(spacing: 0) {
                    // 頂部大圖輪播
                    imageCarousel
                    
                    // 內容區域
                    VStack(alignment: .leading, spacing: 24) {
                        // 狀態標籤
                        StatusBadge(status: item.status)
                        
                        // 標題與分類
                        VStack(alignment: .leading, spacing: 12) {
                            Text(item.title)
                                .font(.system(size: 32, weight: .bold))
                                .foregroundColor(.primary)
                            
                            HStack(spacing: 8) {
                                Image(systemName: categoryIcon)
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(Color(hex: "#3CAEA3"))
                                
                                Text(item.categoryName)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Color(hex: "#3CAEA3"))
                            }
                        }
                        
                        Divider()
                        
                        // 價格資訊（非物物交換）
                        if item.category != 2 {
                            priceSection
                            Divider()
                        }
                        
                        // 發布者資訊
                        publisherSection
                        
                        Divider()
                        
                        // 詳細描述
                        descriptionSection
                        
                        // 根據分類顯示特定內容
                        if item.category == 2 {
                            Divider()
                            exchangeInfoSection
                        }
                    }
                    .padding(24)
                    .padding(.bottom, 120) // 為底部操作列留空間
                }
            }
            .background(Color(UIColor.systemBackground))
            
            // 底部操作列（根據分類顯示不同內容）
            bottomActionBar
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {}) {
                    Image(systemName: "heart")
                        .font(.system(size: 20))
                        .foregroundColor(Color(hex: "#3CAEA3"))
                }
            }
        }
        .sheet(isPresented: $showExchangeSheet) {
            ExchangeSelectionView(targetItem: item, onConfirm: {
                // 更新物件狀態為處理中
                dataManager.updateItemStatus(itemId: item.id.uuidString, newStatus: .processing)
                showSuccessAlert = true
            })
            .environmentObject(dataManager)
        }
        .alert("操作成功！", isPresented: $showSuccessAlert) {
            Button("確定", role: .cancel) {}
        } message: {
            Text(successMessage)
        }
    }
    
    // MARK: - 圖片輪播
    private var imageCarousel: some View {
        ZStack(alignment: .bottom) {
            if let uiImage = item.uiImage {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 400)
                    .clipped()
            } else {
                // 預設漸層背景
                ZStack {
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(hex: "#3CAEA3").opacity(0.3),
                            Color(hex: "#85D1A0").opacity(0.2)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .frame(height: 400)
                    
                    Image(systemName: categoryIcon)
                        .font(.system(size: 100, weight: .ultraLight))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color(hex: "#3CAEA3"), Color(hex: "#85D1A0")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
            }
            
            // 漸層遮罩
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.black.opacity(0),
                    Color.black.opacity(0.3)
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 150)
        }
    }
    
    // MARK: - 價格區塊
    private var priceSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("價格資訊")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.primary)
            
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text("NT$")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(Color(hex: "#3CAEA3"))
                
                Text("\(item.price)")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(Color(hex: "#3CAEA3"))
                
                if item.category == 0 {
                    Text("/ 天")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.secondary)
                }
            }
            
            if let deposit = item.deposit {
                HStack(spacing: 8) {
                    Image(systemName: "lock.shield.fill")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                    
                    Text("押金 NT$ \(deposit)")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Color(UIColor.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
        }
    }
    
    // MARK: - 發布者資訊
    private var publisherSection: some View {
        HStack(spacing: 16) {
            // 頭像
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: "#3CAEA3"), Color(hex: "#85D1A0")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 60, height: 60)
                
                Image(systemName: "person.fill")
                    .font(.system(size: 28))
                    .foregroundColor(.white)
            }
            
            VStack(alignment: .leading, spacing: 6) {
                Text(item.authorName)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.primary)
                
                HStack(spacing: 6) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 12))
                        .foregroundColor(.orange)
                    
                    Text("4.8")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.secondary)
                    
                    Text("(32 評價)")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            Button(action: {}) {
                Image(systemName: "message.fill")
                    .font(.system(size: 20))
                    .foregroundColor(Color(hex: "#3CAEA3"))
                    .frame(width: 44, height: 44)
                    .background(Color(hex: "#3CAEA3").opacity(0.1))
                    .clipShape(Circle())
            }
        }
    }
    
    // MARK: - 描述區塊
    private var descriptionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("詳細說明")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.primary)
            
            Text(item.description)
                .font(.system(size: 16))
                .foregroundColor(.secondary)
                .lineSpacing(6)
        }
    }
    
    // MARK: - 物物交換資訊
    private var exchangeInfoSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("交換條件")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.primary)
            
            VStack(spacing: 12) {
                InfoRow(icon: "arrow.left.arrow.right.circle.fill", text: "願意交換同等價值物品")
                InfoRow(icon: "checkmark.circle.fill", text: "物品狀況良好")
                InfoRow(icon: "location.circle.fill", text: "可面交或郵寄")
            }
        }
    }
    
    // MARK: - 底部操作列
    @ViewBuilder
    private var bottomActionBar: some View {
        VStack(spacing: 0) {
            Divider()
            
            switch item.category {
            case 0: // 租借
                rentalActionBar
            case 1: // 幫手
                helpActionBar
            case 2: // 物物交換
                exchangeActionBar
            default:
                EmptyView()
            }
        }
        .background(
            Color(UIColor.systemBackground)
                .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: -5)
        )
    }
    
    // MARK: - 租借操作列
    private var rentalActionBar: some View {
        VStack(spacing: 12) {
            // 日期選擇器
            Button(action: { showDatePicker.toggle() }) {
                HStack {
                    Image(systemName: "calendar")
                        .font(.system(size: 16, weight: .medium))
                    
                    Text(showDatePicker ? "選擇租借日期" : dateFormatter.string(from: selectedDate))
                        .font(.system(size: 16, weight: .medium))
                    
                    Spacer()
                    
                    Image(systemName: "chevron.down")
                        .font(.system(size: 14, weight: .semibold))
                        .rotationEffect(.degrees(showDatePicker ? 180 : 0))
                }
                .foregroundColor(Color(hex: "#3CAEA3"))
                .padding(16)
                .background(Color(hex: "#3CAEA3").opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .padding(.horizontal, 20)
            
            if showDatePicker {
                DatePicker(
                    "選擇日期",
                    selection: $selectedDate,
                    in: Date()...,
                    displayedComponents: [.date]
                )
                .datePickerStyle(.graphical)
                .padding(.horizontal, 20)
                .transition(.move(edge: .top).combined(with: .opacity))
            }
            
            // 送出預約按鈕
            Button(action: handleRentalBooking) {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 20, weight: .semibold))
                    
                    Text("送出預約")
                        .font(.system(size: 18, weight: .bold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(
                    LinearGradient(
                        colors: [Color(hex: "#3CAEA3"), Color(hex: "#85D1A0")],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .shadow(color: Color(hex: "#3CAEA3").opacity(0.4), radius: 12, x: 0, y: 6)
            }
            .padding(.horizontal, 20)
        }
        .padding(.vertical, 16)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: showDatePicker)
    }
    
    // MARK: - 幫手操作列
    private var helpActionBar: some View {
        VStack(spacing: 12) {
            // 任務條件
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("任務報酬")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.secondary)
                    
                    Text("NT$ \(item.price)")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(Color(hex: "#3CAEA3"))
                }
                
                Divider()
                    .frame(height: 40)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("預估時間")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.secondary)
                    
                    Text("2-3 小時")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                }
                
                Spacer()
            }
            .padding(.horizontal, 20)
            
            // 接受任務按鈕
            Button(action: handleAcceptTask) {
                HStack {
                    Image(systemName: "hand.raised.fill")
                        .font(.system(size: 20, weight: .semibold))
                    
                    Text("接受任務")
                        .font(.system(size: 18, weight: .bold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(
                    LinearGradient(
                        colors: [Color(hex: "#85D1A0"), Color(hex: "#3CAEA3")],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .shadow(color: Color(hex: "#85D1A0").opacity(0.4), radius: 12, x: 0, y: 6)
            }
            .padding(.horizontal, 20)
        }
        .padding(.vertical, 16)
    }
    
    // MARK: - 物物交換操作列
    private var exchangeActionBar: some View {
        VStack(spacing: 16) {
            // 對方物品卡片（精簡版）
            HStack(spacing: 12) {
                // 縮圖
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(hex: "#3CAEA3").opacity(0.2),
                                    Color(hex: "#85D1A0").opacity(0.1)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 70, height: 70)
                    
                    Image(systemName: categoryIcon)
                        .font(.system(size: 30, weight: .light))
                        .foregroundColor(Color(hex: "#3CAEA3"))
                }
                
                VStack(alignment: .leading, spacing: 6) {
                    Text("對方提供")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.secondary)
                    
                    Text(item.title)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.primary)
                        .lineLimit(1)
                }
                
                Spacer()
                
                Image(systemName: "arrow.left.arrow.right")
                    .font(.system(size: 24, weight: .medium))
                    .foregroundColor(Color(hex: "#F48B8B"))
            }
            .padding(16)
            .background(Color(UIColor.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .padding(.horizontal, 20)
            
            // 選擇交換物品按鈕
            Button(action: { showExchangeSheet = true }) {
                HStack {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 20, weight: .semibold))
                    
                    Text("選擇我的物品來交換")
                        .font(.system(size: 18, weight: .bold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(
                    LinearGradient(
                        colors: [Color(hex: "#F48B8B"), Color(hex: "#F48B8B").opacity(0.8)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .shadow(color: Color(hex: "#F48B8B").opacity(0.4), radius: 12, x: 0, y: 6)
            }
            .padding(.horizontal, 20)
        }
        .padding(.vertical, 16)
    }
    
    // MARK: - 輔助屬性
    private var categoryIcon: String {
        switch item.category {
        case 0: return "cube.box.fill"
        case 1: return "hand.raised.fill"
        case 2: return "arrow.left.arrow.right.circle.fill"
        default: return "questionmark.circle.fill"
        }
    }
    
    private var successMessage: String {
        switch item.category {
        case 0: return "您的租借預約已送出，請等待對方確認"
        case 1: return "您已接受此任務，請與發布者聯繫"
        case 2: return "交換邀請已送出，請等待對方回應"
        default: return "操作成功"
        }
    }
    
    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy/MM/dd"
        return formatter
    }
    
    // MARK: - 處理租借預約
    private func handleRentalBooking() {
        // 更新物件狀態為處理中
        dataManager.updateItemStatus(itemId: item.id.uuidString, newStatus: .processing)
        
        // 顯示成功提示
        showSuccessAlert = true
    }
    
    // MARK: - 處理接受任務
    private func handleAcceptTask() {
        // 更新物件狀態為處理中
        dataManager.updateItemStatus(itemId: item.id.uuidString, newStatus: .processing)
        
        // 顯示成功提示
        showSuccessAlert = true
    }
}

// MARK: - 資訊行元件
struct InfoRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Color(hex: "#3CAEA3"))
                .frame(width: 24)
            
            Text(text)
                .font(.system(size: 15))
                .foregroundColor(.secondary)
            
            Spacer()
        }
    }
}

// MARK: - 物物交換選擇視圖
struct ExchangeSelectionView: View {
    let targetItem: ListingItem
    let onConfirm: () -> Void
    @Environment(\.dismiss) var dismiss
    @State private var selectedMyItem: ListingItem?
    
    // 模擬用戶自己的物品列表
    private let myItems: [ListingItem] = [
        ListingItem(
            title: "Nintendo Switch",
            description: "九成新，附原廠配件",
            authorName: "我",
            category: 2,
            price: 0,
            deposit: nil,
            status: .available
        ),
        ListingItem(
            title: "iPhone 13",
            description: "128GB，黑色",
            authorName: "我",
            category: 2,
            price: 0,
            deposit: nil,
            status: .available
        ),
        ListingItem(
            title: "MacBook Air M1",
            description: "2020年款，8GB RAM",
            authorName: "我",
            category: 2,
            price: 0,
            deposit: nil,
            status: .available
        )
    ]
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // 雙視窗對比區域
                HStack(spacing: 16) {
                    // 對方物品
                    VStack(spacing: 12) {
                        Text("對方物品")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.secondary)
                        
                        ExchangeItemCard(item: targetItem, isTarget: true)
                    }
                    
                    // 交換圖標
                    Image(systemName: "arrow.left.arrow.right")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(Color(hex: "#F48B8B"))
                    
                    // 我的物品
                    VStack(spacing: 12) {
                        Text("我的物品")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.secondary)
                        
                        if let selectedMyItem = selectedMyItem {
                            ExchangeItemCard(item: selectedMyItem, isTarget: false)
                        } else {
                            ZStack {
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .strokeBorder(
                                        style: StrokeStyle(lineWidth: 2, dash: [8, 6])
                                    )
                                    .foregroundColor(Color(hex: "#3CAEA3").opacity(0.3))
                                    .frame(height: 180)
                                
                                VStack(spacing: 8) {
                                    Image(systemName: "questionmark.circle")
                                        .font(.system(size: 40, weight: .light))
                                        .foregroundColor(Color(hex: "#3CAEA3").opacity(0.5))
                                    
                                    Text("選擇物品")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                    }
                }
                .padding(20)
                .background(Color(UIColor.secondarySystemGroupedBackground))
                
                // 我的物品列表
                ScrollView {
                    VStack(spacing: 12) {
                        Text("選擇一個物品來交換")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.primary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.top, 20)
                        
                        ForEach(myItems) { item in
                            Button(action: {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    selectedMyItem = item
                                }
                            }) {
                                MyItemRow(
                                    item: item,
                                    isSelected: selectedMyItem?.id == item.id
                                )
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 100)
                }
                
                // 確認按鈕
                VStack(spacing: 0) {
                    Divider()
                    
                    Button(action: {
                        onConfirm()
                        dismiss()
                    }) {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 20, weight: .semibold))
                            
                            Text("送出交換邀請")
                                .font(.system(size: 18, weight: .bold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(
                            selectedMyItem != nil ?
                            LinearGradient(
                                colors: [Color(hex: "#F48B8B"), Color(hex: "#F48B8B").opacity(0.8)],
                                startPoint: .leading,
                                endPoint: .trailing
                            ) :
                            LinearGradient(
                                colors: [Color.gray.opacity(0.3), Color.gray.opacity(0.3)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .shadow(
                            color: selectedMyItem != nil ? Color(hex: "#F48B8B").opacity(0.4) : Color.clear,
                            radius: 12,
                            x: 0,
                            y: 6
                        )
                    }
                    .disabled(selectedMyItem == nil)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                    .background(Color(UIColor.systemBackground))
                }
            }
            .background(Color(UIColor.systemGroupedBackground))
            .navigationTitle("選擇交換物品")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - 交換物品卡片
struct ExchangeItemCard: View {
    let item: ListingItem
    let isTarget: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // 圖片
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(hex: isTarget ? "#F48B8B" : "#3CAEA3").opacity(0.2),
                                Color(hex: isTarget ? "#F48B8B" : "#85D1A0").opacity(0.1)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(height: 100)
                
                Image(systemName: "arrow.left.arrow.right.circle.fill")
                    .font(.system(size: 40, weight: .light))
                    .foregroundColor(Color(hex: isTarget ? "#F48B8B" : "#3CAEA3"))
            }
            
            // 標題
            Text(item.title)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.primary)
                .lineLimit(2)
            
            // 描述
            Text(item.description)
                .font(.system(size: 12))
                .foregroundColor(.secondary)
                .lineLimit(2)
        }
        .padding(12)
        .background(Color(UIColor.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
    }
}

// MARK: - 我的物品行
struct MyItemRow: View {
    let item: ListingItem
    let isSelected: Bool
    
    var body: some View {
        HStack(spacing: 16) {
            // 縮圖
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(hex: "#3CAEA3").opacity(0.2),
                                Color(hex: "#85D1A0").opacity(0.1)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 70, height: 70)
                
                Image(systemName: "arrow.left.arrow.right.circle.fill")
                    .font(.system(size: 30, weight: .light))
                    .foregroundColor(Color(hex: "#3CAEA3"))
            }
            
            // 資訊
            VStack(alignment: .leading, spacing: 6) {
                Text(item.title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.primary)
                
                Text(item.description)
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
            
            Spacer()
            
            // 選中指示器
            Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                .font(.system(size: 24))
                .foregroundColor(isSelected ? Color(hex: "#3CAEA3") : Color.gray.opacity(0.3))
        }
        .padding(16)
        .background(Color(UIColor.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(isSelected ? Color(hex: "#3CAEA3") : Color.clear, lineWidth: 2)
        )
        .shadow(
            color: isSelected ? Color(hex: "#3CAEA3").opacity(0.2) : Color.black.opacity(0.05),
            radius: isSelected ? 10 : 6,
            x: 0,
            y: isSelected ? 4 : 2
        )
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }
}

#Preview {
    NavigationView {
        ItemDetailView(
            item: ListingItem(
                title: "MacBook Pro 14吋",
                description: "2021 M1 Pro 晶片，16GB RAM，512GB SSD。九成新，附原廠充電器和包裝盒。",
                authorName: "科技達人",
                category: 0,
                price: 500,
                deposit: 5000,
                status: .available
            )
        )
    }
}
