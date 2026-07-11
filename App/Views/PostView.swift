//
//  PostView.swift
//  App
//
//  發布新貼文視圖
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
    @State private var category: Int = 0
    @State private var priceText: String = ""
    @State private var depositText: String = ""
    
    // 照片選取
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var selectedImage: UIImage?
    
    // UI 狀態
    @State private var showSuccessAlert = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // 照片選取區塊
                    photoPickerSection
                    
                    // 表單輸入區塊
                    VStack(spacing: 16) {
                        // 標題
                        VStack(alignment: .leading, spacing: 8) {
                            Text("標題")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.secondary)
                            TextField("請輸入標題", text: $title)
                                .textFieldStyle(CustomTextFieldStyle())
                        }
                        
                        // 描述
                        VStack(alignment: .leading, spacing: 8) {
                            Text("描述")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.secondary)
                            TextEditor(text: $description)
                                .frame(height: 120)
                                .padding(12)
                                .background(Color(hex: "#F8F9FA"))
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                                )
                        }
                        
                        // 作者名稱
                        VStack(alignment: .leading, spacing: 8) {
                            Text("您的名稱")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.secondary)
                            TextField("請輸入您的名稱", text: $authorName)
                                .textFieldStyle(CustomTextFieldStyle())
                        }
                        
                        // 分類選擇
                        VStack(alignment: .leading, spacing: 8) {
                            Text("分類")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.secondary)
                            Picker("分類", selection: $category) {
                                Text("租借").tag(0)
                                Text("幫手").tag(1)
                                Text("物物交換").tag(2)
                            }
                            .pickerStyle(.segmented)
                        }
                        
                        // 價格（物物交換時隱藏）
                        if category != 2 {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("價格 (NT$)")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.secondary)
                                TextField("請輸入價格", text: $priceText)
                                    .keyboardType(.numberPad)
                                    .textFieldStyle(CustomTextFieldStyle())
                            }
                            
                            // 押金（可選）
                            VStack(alignment: .leading, spacing: 8) {
                                Text("押金 (NT$) - 可選")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.secondary)
                                TextField("請輸入押金（可不填）", text: $depositText)
                                    .keyboardType(.numberPad)
                                    .textFieldStyle(CustomTextFieldStyle())
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    
                    // 發布按鈕
                    Button(action: publishPost) {
                        Text("確認發布")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(
                                isFormValid ? Color(hex: "#3CAEA3") : Color.gray.opacity(0.3)
                            )
                            .cornerRadius(16)
                    }
                    .disabled(!isFormValid)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 20)
                }
                .padding(.top, 20)
            }
            .background(Color(hex: "#F8F9FA"))
            .navigationTitle("發布新貼文")
            .navigationBarTitleDisplayMode(.inline)
            .alert("發布成功！", isPresented: $showSuccessAlert) {
                Button("確定", role: .cancel) { }
            } message: {
                Text("您的貼文已成功發布到首頁")
            }
        }
    }
    
    // MARK: - 照片選取區塊
    private var photoPickerSection: some View {
        VStack(spacing: 12) {
            if let selectedImage = selectedImage {
                // 顯示已選取的照片
                Image(uiImage: selectedImage)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 250)
                    .frame(maxWidth: .infinity)
                    .clipped()
                    .cornerRadius(16)
                    .padding(.horizontal, 16)
                
                // 重新選擇按鈕
                PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                    HStack {
                        Image(systemName: "photo.on.rectangle.angled")
                        Text("重新選擇照片")
                    }
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(hex: "#3CAEA3"))
                }
            } else {
                // 照片選取按鈕
                PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                    VStack(spacing: 12) {
                        Image(systemName: "photo.on.rectangle.angled")
                            .font(.system(size: 50))
                            .foregroundColor(Color(hex: "#85D1A0"))
                        
                        Text("點擊選擇照片")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.primary)
                        
                        Text("從相簿中選取一張照片")
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 200)
                    .background(Color(hex: "#85D1A0").opacity(0.1))
                    .cornerRadius(16)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color(hex: "#85D1A0").opacity(0.3), lineWidth: 2)
                            .strokeBorder(style: StrokeStyle(lineWidth: 2, dash: [8]))
                    )
                }
                .padding(.horizontal, 16)
            }
        }
        .onChange(of: selectedPhotoItem) { newItem in
            Task {
                if let data = try? await newItem?.loadTransferable(type: Data.self),
                   let uiImage = UIImage(data: data) {
                    selectedImage = uiImage
                }
            }
        }
    }
    
    // MARK: - 表單驗證
    private var isFormValid: Bool {
        !title.isEmpty &&
        !description.isEmpty &&
        !authorName.isEmpty &&
        (category == 2 || !priceText.isEmpty) // 物物交換不需要價格
    }
    
    // MARK: - 發布貼文
    private func publishPost() {
        let price = Int(priceText) ?? 0
        let deposit = depositText.isEmpty ? nil : Int(depositText)
        
        let newItem = ListingItem(
            title: title,
            description: description,
            authorName: authorName,
            category: category,
            price: price,
            deposit: deposit,
            status: .available,
            uiImage: selectedImage
        )
        
        dataManager.addPost(item: newItem)
        
        // 清空表單
        clearForm()
        
        // 顯示成功提示
        showSuccessAlert = true
    }
    
    // MARK: - 清空表單
    private func clearForm() {
        title = ""
        description = ""
        authorName = ""
        category = 0
        priceText = ""
        depositText = ""
        selectedPhotoItem = nil
        selectedImage = nil
    }
}

// MARK: - 自訂 TextField 樣式
struct CustomTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding(12)
            .background(Color(hex: "#F8F9FA"))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.gray.opacity(0.2), lineWidth: 1)
            )
    }
}

#Preview {
    PostView()
        .environmentObject(DataManager())
}
