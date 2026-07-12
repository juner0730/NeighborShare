//
//  SettingsView.swift
//  App
//
//  設定頁面 - 帳號管理、隱私政策等
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var authManager: AuthManager
    @State private var notificationsEnabled = true
    @State private var showPrivacyPolicy = false
    @State private var showTermsOfService = false
    @State private var showDeleteAccountAlert = false
    
    var body: some View {
        NavigationView {
            List {
                // 帳號資訊
                Section(header: Text("帳號資訊")) {
                    HStack {
                        Image(systemName: "person.circle.fill")
                            .font(.system(size: 50))
                            .foregroundColor(Color(hex: "#3CAEA3"))
                        
                        VStack(alignment: .leading, spacing: 6) {
                            Text("王小明")
                                .font(.system(size: 18, weight: .bold))
                            
                            Text("example@email.com")
                                .font(.system(size: 14))
                                .foregroundColor(.secondary)
                        }
                        .padding(.leading, 12)
                    }
                    .padding(.vertical, 8)
                    
                    NavigationLink(destination: EditProfileView()) {
                        HStack {
                            Image(systemName: "pencil.circle.fill")
                                .foregroundColor(Color(hex: "#3CAEA3"))
                            Text("編輯個人資料")
                        }
                    }
                    
                    NavigationLink(destination: ChangePasswordView()) {
                        HStack {
                            Image(systemName: "lock.circle.fill")
                                .foregroundColor(Color(hex: "#3CAEA3"))
                            Text("變更密碼")
                        }
                    }
                }
                
                // 通知設定
                Section(header: Text("通知設定")) {
                    Toggle(isOn: $notificationsEnabled) {
                        HStack {
                            Image(systemName: "bell.circle.fill")
                                .foregroundColor(Color(hex: "#3CAEA3"))
                            Text("推播通知")
                        }
                    }
                    .tint(Color(hex: "#3CAEA3"))
                }
                
                // 隱私與安全
                Section(header: Text("隱私與安全")) {
                    Button(action: { showPrivacyPolicy = true }) {
                        HStack {
                            Image(systemName: "hand.raised.circle.fill")
                                .foregroundColor(Color(hex: "#3CAEA3"))
                            Text("隱私政策")
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.secondary)
                        }
                    }
                    .foregroundColor(.primary)
                    
                    Button(action: { showTermsOfService = true }) {
                        HStack {
                            Image(systemName: "doc.text.circle.fill")
                                .foregroundColor(Color(hex: "#3CAEA3"))
                            Text("服務條款")
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.secondary)
                        }
                    }
                    .foregroundColor(.primary)
                }
                
                // 關於
                Section(header: Text("關於")) {
                    HStack {
                        Image(systemName: "info.circle.fill")
                            .foregroundColor(Color(hex: "#3CAEA3"))
                        Text("版本")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }
                }
                
                // 危險區域
                Section(header: Text("危險區域")) {
                    Button(action: { showDeleteAccountAlert = true }) {
                        HStack {
                            Image(systemName: "trash.circle.fill")
                                .foregroundColor(.red)
                            Text("刪除帳號")
                                .foregroundColor(.red)
                        }
                    }
                }
            }
            .navigationTitle("設定")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成") {
                        dismiss()
                    }
                    .foregroundColor(Color(hex: "#3CAEA3"))
                }
            }
            .sheet(isPresented: $showPrivacyPolicy) {
                PolicyView(title: "隱私政策", content: privacyPolicyContent)
            }
            .sheet(isPresented: $showTermsOfService) {
                PolicyView(title: "服務條款", content: termsOfServiceContent)
            }
            .alert("刪除帳號", isPresented: $showDeleteAccountAlert) {
                Button("取消", role: .cancel) {}
                Button("確認刪除", role: .destructive) {
                    // 執行刪除帳號邏輯
                    authManager.logout()
                    dismiss()
                }
            } message: {
                Text("此操作無法復原，您確定要刪除帳號嗎？")
            }
        }
    }
    
    private var privacyPolicyContent: String {
        """
        隱私政策
        
        最後更新日期：2026年7月12日
        
        1. 資料收集
        我們收集您提供的個人資訊，包括但不限於姓名、電子郵件地址等。
        
        2. 資料使用
        我們使用收集的資訊來提供、維護和改進我們的服務。
        
        3. 資料保護
        我們採取合理的安全措施來保護您的個人資訊。
        
        4. 第三方分享
        我們不會將您的個人資訊出售給第三方。
        
        5. Cookie 使用
        我們使用 Cookie 來改善用戶體驗。
        
        如有任何疑問，請聯繫我們：support@community.app
        """
    }
    
    private var termsOfServiceContent: String {
        """
        服務條款
        
        最後更新日期：2026年7月12日
        
        1. 服務說明
        本平台提供物品租借、任務協助和物物交換服務。
        
        2. 用戶責任
        用戶需對其發布的內容負責，不得發布違法或不當內容。
        
        3. 交易規則
        所有交易應遵循誠信原則，平台不對交易糾紛負責。
        
        4. 帳號安全
        用戶需妥善保管帳號密碼，不得與他人共享。
        
        5. 服務變更
        我們保留隨時修改或終止服務的權利。
        
        6. 免責聲明
        平台僅提供資訊交流服務，不對交易結果負責。
        
        如有任何疑問，請聯繫我們：support@community.app
        """
    }
}

// MARK: - 編輯個人資料視圖
struct EditProfileView: View {
    @Environment(\.dismiss) var dismiss
    @State private var name = "王小明"
    @State private var email = "example@email.com"
    @State private var bio = "熱愛分享的社區成員"
    
    var body: some View {
        Form {
            Section(header: Text("基本資料")) {
                TextField("姓名", text: $name)
                TextField("電子郵件", text: $email)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
            }
            
            Section(header: Text("個人簡介")) {
                TextEditor(text: $bio)
                    .frame(height: 100)
            }
        }
        .navigationTitle("編輯個人資料")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("儲存") {
                    // 儲存邏輯
                    dismiss()
                }
                .foregroundColor(Color(hex: "#3CAEA3"))
            }
        }
    }
}

// MARK: - 變更密碼視圖
struct ChangePasswordView: View {
    @Environment(\.dismiss) var dismiss
    @State private var currentPassword = ""
    @State private var newPassword = ""
    @State private var confirmPassword = ""
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        Form {
            Section(header: Text("密碼變更")) {
                SecureField("目前密碼", text: $currentPassword)
                SecureField("新密碼", text: $newPassword)
                SecureField("確認新密碼", text: $confirmPassword)
            }
            
            Section {
                Button(action: changePassword) {
                    Text("確認變更")
                        .frame(maxWidth: .infinity)
                        .foregroundColor(Color(hex: "#3CAEA3"))
                }
            }
        }
        .navigationTitle("變更密碼")
        .navigationBarTitleDisplayMode(.inline)
        .alert("提示", isPresented: $showAlert) {
            Button("確定", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }
    
    private func changePassword() {
        if newPassword != confirmPassword {
            alertMessage = "新密碼與確認密碼不符"
            showAlert = true
            return
        }
        
        if newPassword.count < 6 {
            alertMessage = "密碼長度至少需要 6 個字元"
            showAlert = true
            return
        }
        
        // 執行密碼變更邏輯
        alertMessage = "密碼變更成功"
        showAlert = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            dismiss()
        }
    }
}

// MARK: - 政策內容視圖
struct PolicyView: View {
    @Environment(\.dismiss) var dismiss
    let title: String
    let content: String
    
    var body: some View {
        NavigationView {
            ScrollView {
                Text(content)
                    .font(.system(size: 15))
                    .foregroundColor(.primary)
                    .padding(20)
                    .lineSpacing(6)
            }
            .background(Color(UIColor.systemGroupedBackground))
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("關閉") {
                        dismiss()
                    }
                    .foregroundColor(Color(hex: "#3CAEA3"))
                }
            }
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(AuthManager())
}
