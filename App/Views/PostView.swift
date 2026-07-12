//
//  PostView.swift
//  App
//
//  發布新貼文視圖 - 三階段漸進式體驗
//

import SwiftUI
import PhotosUI

struct PostView: View {
    @EnvironmentObject var dataManager: DataManager
    @Environment(\.dismiss) var dismiss
    
    // 表單輸入狀態
    @State private var title: String = ""
    @State private var description: String = ""
    @State private var authorName: String = ""
    @State private var category: Int? = nil
    @State private var priceText: String = ""
    @State private var depositText: String = ""
    
    // 照片選取
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var selectedImage: UIImage?
    
    // UI 狀態
    @State private var currentStep: Int = 0
    @State private var showSuccessAlert = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // 進度指示器
                ProgressIndicator(currentStep: currentStep)
                    .padding(.top, 16)
                    .padding(.horizontal, 20)
                
                // 三階段內容
                TabView(selection: $currentStep) {
                    // 步驟一：選擇分類
                    Step1CategorySelection(selectedCategory: $category, onNext: {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                            currentStep = 1
                        }
                    })
                    .tag(0)
                    
                    // 步驟二：上傳照片
                    Step2PhotoUpload(
                        selectedPhotoItem: $selectedPhotoItem,
                        selectedImage: $selectedImage,
                        onNext: {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                currentStep = 2
                            }
                        },
                        onBack: {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                currentStep = 0
                            }
                        }
                    )
                    .tag(1)
                    
                    // 步驟三：填寫細節
                    Step3Details(
                        category: category ?? 0,
                        title: $title,
                        description: $description,
                        authorName: $authorName,
                        priceText: $priceText,
                        depositText: $depositText,
                        onPublish: publishPost,
                        onBack: {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                currentStep = 1
                            }
                        }
                    )
                    .tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut, value: currentStep)
            }
            .background(Color(UIColor.systemGroupedBackground))
            .navigationTitle("發布新貼文")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                }
            }
            .alert("發布成功！", isPresented: $showSuccessAlert) {
                Button("確定", role: .cancel) {
                    dismiss()
                }
            } message: {
                Text("您的貼文已成功發布到首頁")
            }
        }
    }
    
    // MARK: - 發布貼文
    private func publishPost() {
        let price = Int(priceText) ?? 0
        let deposit = depositText.isEmpty ? nil : Int(depositText)
        
        let newItem = ListingItem(
            title: title,
            description: description,
            authorName: authorName,
            category: category ?? 0,
            price: price,
            deposit: deposit,
            status: .available
        )
        
        dataManager.addPost(item: newItem)
        
        // 顯示成功提示
        showSuccessAlert = true
    }
}

// MARK: - 進度指示器
struct ProgressIndicator: View {
    let currentStep: Int
    
    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 8) {
                ForEach(0..<3) { step in
                    RoundedRectangle(cornerRadius: 4)
                        .fill(step <= currentStep ? Color(hex: "#3CAEA3") : Color.gray.opacity(0.2))
                        .frame(height: 4)
                        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: currentStep)
                }
            }
            
            Text("步驟 \(currentStep + 1) / 3")
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.secondary)
        }
        .padding(.bottom, 8)
    }
}

// MARK: - 步驟一：選擇分類
struct Step1CategorySelection: View {
    @Binding var selectedCategory: Int?
    let onNext: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 24) {
                    // 標題說明
                    VStack(spacing: 12) {
                        Image(systemName: "square.grid.2x2")
                            .font(.system(size: 50, weight: .light))
                            .foregroundColor(Color(hex: "#3CAEA3"))
                        
                        Text("選擇貼文類型")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.primary)
                        
                        Text("請選擇最符合您需求的類別")
                            .font(.system(size: 16))
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 40)
                    .padding(.bottom, 20)
                    
                    // 分類選項
                    VStack(spacing: 16) {
                        CategoryCard(
                            icon: "cube.box.fill",
                            title: "租借",
                            description: "出租或借用物品",
                            color: Color(hex: "#3CAEA3"),
                            isSelected: selectedCategory == 0,
                            action: { selectedCategory = 0 }
                        )
                        
                        CategoryCard(
                            icon: "hand.raised.fill",
                            title: "幫手",
                            description: "尋求或提供協助",
                            color: Color(hex: "#85D1A0"),
                            isSelected: selectedCategory == 1,
                            action: { selectedCategory = 1 }
                        )
                        
                        CategoryCard(
                            icon: "arrow.left.arrow.right.circle.fill",
                            title: "物物交換",
                            description: "交換物品或服務",
                            color: Color(hex: "#F48B8B"),
                            isSelected: selectedCategory == 2,
                            action: { selectedCategory = 2 }
                        )
                    }
                    .padding(.horizontal, 20)
                }
                .padding(.bottom, 100)
            }
            
            // 下一步按鈕
            VStack(spacing: 0) {
                Divider()
                
                Button(action: onNext) {
                    HStack {
                        Text("下一步")
                            .font(.system(size: 18, weight: .semibold))
                        
                        Image(systemName: "arrow.right")
                            .font(.system(size: 16, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(
                        selectedCategory != nil ? Color(hex: "#3CAEA3") : Color.gray.opacity(0.3)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .disabled(selectedCategory == nil)
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .background(Color(UIColor.systemBackground))
            }
        }
    }
}

// MARK: - 分類卡片
struct CategoryCard: View {
    let icon: String
    let title: String
    let description: String
    let color: Color
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 20) {
                // 圖標
                ZStack {
                    Circle()
                        .fill(color.opacity(0.15))
                        .frame(width: 70, height: 70)
                    
                    Image(systemName: icon)
                        .font(.system(size: 32, weight: .medium))
                        .foregroundColor(color)
                }
                
                // 文字內容
                VStack(alignment: .leading, spacing: 6) {
                    Text(title)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.primary)
                    
                    Text(description)
                        .font(.system(size: 15))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // 選中指示器
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 28))
                    .foregroundColor(isSelected ? color : Color.gray.opacity(0.3))
            }
            .padding(24)
            .background(Color(UIColor.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(isSelected ? color : Color.clear, lineWidth: 2)
            )
            .shadow(
                color: isSelected ? color.opacity(0.3) : Color.black.opacity(0.05),
                radius: isSelected ? 12 : 8,
                x: 0,
                y: isSelected ? 6 : 4
            )
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }
}

// MARK: - 步驟二：上傳照片
struct Step2PhotoUpload: View {
    @Binding var selectedPhotoItem: PhotosPickerItem?
    @Binding var selectedImage: UIImage?
    let onNext: () -> Void
    let onBack: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 24) {
                    // 標題說明
                    VStack(spacing: 12) {
                        Image(systemName: "photo.on.rectangle.angled")
                            .font(.system(size: 50, weight: .light))
                            .foregroundColor(Color(hex: "#3CAEA3"))
                        
                        Text("上傳照片")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.primary)
                        
                        Text("選擇一張最能代表您貼文的照片")
                            .font(.system(size: 16))
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 40)
                    .padding(.bottom, 20)
                    
                    // 照片選取區域
                    if let selectedImage = selectedImage {
                        VStack(spacing: 16) {
                            Image(uiImage: selectedImage)
                                .resizable()
                                .scaledToFill()
                                .frame(height: 300)
                                .frame(maxWidth: .infinity)
                                .clipped()
                                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                                .shadow(color: Color.black.opacity(0.1), radius: 12, x: 0, y: 6)
                            
                            PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                                HStack(spacing: 8) {
                                    Image(systemName: "arrow.triangle.2.circlepath")
                                        .font(.system(size: 16, weight: .medium))
                                    
                                    Text("重新選擇照片")
                                        .font(.system(size: 16, weight: .medium))
                                }
                                .foregroundColor(Color(hex: "#3CAEA3"))
                                .padding(.vertical, 12)
                                .padding(.horizontal, 24)
                                .background(Color(hex: "#3CAEA3").opacity(0.1))
                                .clipShape(Capsule())
                            }
                        }
                        .padding(.horizontal, 20)
                    } else {
                        PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                            VStack(spacing: 20) {
                                ZStack {
                                    Circle()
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
                                        .frame(width: 120, height: 120)
                                    
                                    Image(systemName: "plus")
                                        .font(.system(size: 50, weight: .light))
                                        .foregroundColor(Color(hex: "#3CAEA3"))
                                }
                                
                                VStack(spacing: 8) {
                                    Text("點擊新增照片")
                                        .font(.system(size: 20, weight: .semibold))
                                        .foregroundColor(.primary)
                                    
                                    Text("從相簿中選取一張照片")
                                        .font(.system(size: 15))
                                        .foregroundColor(.secondary)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 350)
                            .background(Color(UIColor.systemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    .strokeBorder(
                                        style: StrokeStyle(lineWidth: 2, dash: [12, 8])
                                    )
                                    .foregroundColor(Color(hex: "#3CAEA3").opacity(0.3))
                            )
                        }
                        .padding(.horizontal, 20)
                    }
                }
                .padding(.bottom, 100)
            }
            
            // 導航按鈕
            VStack(spacing: 0) {
                Divider()
                
                HStack(spacing: 12) {
                    Button(action: onBack) {
                        HStack {
                            Image(systemName: "arrow.left")
                                .font(.system(size: 16, weight: .semibold))
                            
                            Text("上一步")
                                .font(.system(size: 18, weight: .semibold))
                        }
                        .foregroundColor(Color(hex: "#3CAEA3"))
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color(hex: "#3CAEA3").opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    
                    Button(action: onNext) {
                        HStack {
                            Text("下一步")
                                .font(.system(size: 18, weight: .semibold))
                            
                            Image(systemName: "arrow.right")
                                .font(.system(size: 16, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(
                            selectedImage != nil ? Color(hex: "#3CAEA3") : Color.gray.opacity(0.3)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .disabled(selectedImage == nil)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .background(Color(UIColor.systemBackground))
            }
        }
        .onChange(of: selectedPhotoItem) { oldValue, newValue in
            Task {
                if let data = try? await newValue?.loadTransferable(type: Data.self),
                   let uiImage = UIImage(data: data) {
                    selectedImage = uiImage
                }
            }
        }
    }
}

// MARK: - 步驟三：填寫細節
struct Step3Details: View {
    let category: Int
    @Binding var title: String
    @Binding var description: String
    @Binding var authorName: String
    @Binding var priceText: String
    @Binding var depositText: String
    let onPublish: () -> Void
    let onBack: () -> Void
    
    private var categoryName: String {
        switch category {
        case 0: return "租借"
        case 1: return "幫手"
        case 2: return "物物交換"
        default: return "未知"
        }
    }
    
    private var categoryIcon: String {
        switch category {
        case 0: return "cube.box.fill"
        case 1: return "hand.raised.fill"
        case 2: return "arrow.left.arrow.right.circle.fill"
        default: return "questionmark.circle.fill"
        }
    }
    
    private var isFormValid: Bool {
        !title.isEmpty &&
        !description.isEmpty &&
        !authorName.isEmpty &&
        (category == 2 || !priceText.isEmpty)
    }
    
    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 24) {
                    // 標題說明
                    VStack(spacing: 12) {
                        Image(systemName: categoryIcon)
                            .font(.system(size: 50, weight: .light))
                            .foregroundColor(Color(hex: "#3CAEA3"))
                        
                        Text("填寫\(categoryName)資訊")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.primary)
                        
                        Text("請填寫詳細資訊以吸引更多人")
                            .font(.system(size: 16))
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 40)
                    .padding(.bottom, 20)
                    
                    // 表單欄位
                    VStack(spacing: 20) {
                        // 標題
                        FormField(
                            label: "標題",
                            icon: "text.alignleft",
                            placeholder: "請輸入標題",
                            text: $title
                        )
                        
                        // 描述
                        VStack(alignment: .leading, spacing: 10) {
                            HStack(spacing: 8) {
                                Image(systemName: "doc.text")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(Color(hex: "#3CAEA3"))
                                
                                Text("描述")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(.primary)
                            }
                            
                            TextEditor(text: $description)
                                .frame(height: 120)
                                .padding(14)
                                .background(Color(UIColor.secondarySystemGroupedBackground))
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .stroke(Color.gray.opacity(0.1), lineWidth: 1)
                                )
                        }
                        
                        // 您的名稱
                        FormField(
                            label: "您的名稱",
                            icon: "person.fill",
                            placeholder: "請輸入您的名稱",
                            text: $authorName
                        )
                        
                        // 價格（物物交換時隱藏）
                        if category != 2 {
                            FormField(
                                label: "價格 (NT$)",
                                icon: "dollarsign.circle",
                                placeholder: "請輸入價格",
                                text: $priceText,
                                keyboardType: .numberPad
                            )
                            
                            FormField(
                                label: "押金 (NT$) - 可選",
                                icon: "lock.shield",
                                placeholder: "請輸入押金（可不填）",
                                text: $depositText,
                                keyboardType: .numberPad
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                }
                .padding(.bottom, 100)
            }
            
            // 導航按鈕
            VStack(spacing: 0) {
                Divider()
                
                HStack(spacing: 12) {
                    Button(action: onBack) {
                        HStack {
                            Image(systemName: "arrow.left")
                                .font(.system(size: 16, weight: .semibold))
                            
                            Text("上一步")
                                .font(.system(size: 18, weight: .semibold))
                        }
                        .foregroundColor(Color(hex: "#3CAEA3"))
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color(hex: "#3CAEA3").opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    
                    Button(action: onPublish) {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 18, weight: .semibold))
                            
                            Text("確認發布")
                                .font(.system(size: 18, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(
                            isFormValid ? Color(hex: "#3CAEA3") : Color.gray.opacity(0.3)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .shadow(
                            color: isFormValid ? Color(hex: "#3CAEA3").opacity(0.4) : Color.clear,
                            radius: 12,
                            x: 0,
                            y: 6
                        )
                    }
                    .disabled(!isFormValid)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .background(Color(UIColor.systemBackground))
            }
        }
    }
}

// MARK: - 表單欄位元件
struct FormField: View {
    let label: String
    let icon: String
    let placeholder: String
    @Binding var text: String
    var keyboardType: UIKeyboardType = .default
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(hex: "#3CAEA3"))
                
                Text(label)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.primary)
            }
            
            TextField(placeholder, text: $text)
                .keyboardType(keyboardType)
                .padding(14)
                .background(Color(UIColor.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(Color.gray.opacity(0.1), lineWidth: 1)
                )
        }
    }
}

#Preview {
    PostView()
        .environmentObject(DataManager())
}
