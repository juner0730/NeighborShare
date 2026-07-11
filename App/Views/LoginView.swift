//
//  LoginView.swift
//  App
//
//  登入頁面 - Email 與 Password 輸入
//

import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authManager: AuthManager
    
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var showError: Bool = false
    @State private var errorMessage: String = ""
    
    var body: some View {
        ZStack {
            // 背景漸層
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(hex: "#3CAEA3").opacity(0.3),
                    Color(hex: "#85D1A0").opacity(0.2)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 30) {
                Spacer()
                
                // Logo 與標題
                VStack(spacing: 16) {
                    Image(systemName: "house.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(Color(hex: "#3CAEA3"))
                    
                    Text("鄰里互助平台")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.primary)
                    
                    Text("連結社區，分享資源")
                        .font(.system(size: 16))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // 登入表單
                VStack(spacing: 20) {
                    // Email 輸入框
                    VStack(alignment: .leading, spacing: 8) {
                        Text("電子郵件")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.secondary)
                        
                        HStack {
                            Image(systemName: "envelope.fill")
                                .foregroundColor(Color(hex: "#3CAEA3"))
                            
                            TextField("請輸入電子郵件", text: $email)
                                .textInputAutocapitalization(.never)
                                .keyboardType(.emailAddress)
                                .autocorrectionDisabled()
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
                    }
                    
                    // Password 輸入框
                    VStack(alignment: .leading, spacing: 8) {
                        Text("密碼")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.secondary)
                        
                        HStack {
                            Image(systemName: "lock.fill")
                                .foregroundColor(Color(hex: "#3CAEA3"))
                            
                            SecureField("請輸入密碼", text: $password)
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
                    }
                    
                    // 登入按鈕
                    Button(action: handleLogin) {
                        Text("登入")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color(hex: "#3CAEA3"),
                                        Color(hex: "#85D1A0")
                                    ]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(12)
                            .shadow(color: Color(hex: "#3CAEA3").opacity(0.3), radius: 8, x: 0, y: 4)
                    }
                    .disabled(!isFormValid)
                    .opacity(isFormValid ? 1.0 : 0.6)
                    
                    // 註冊提示
                    HStack {
                        Text("還沒有帳號？")
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                        
                        Button(action: {
                            // 註冊功能（待實作）
                        }) {
                            Text("立即註冊")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(Color(hex: "#3CAEA3"))
                        }
                    }
                }
                .padding(.horizontal, 30)
                
                Spacer()
            }
        }
        .alert("登入失敗", isPresented: $showError) {
            Button("確定", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
    }
    
    // MARK: - Private Methods
    
    private var isFormValid: Bool {
        !email.isEmpty && !password.isEmpty && email.contains("@")
    }
    
    private func handleLogin() {
        // 簡單驗證
        guard isFormValid else {
            errorMessage = "請填寫正確的電子郵件和密碼"
            showError = true
            return
        }
        
        // 執行登入
        withAnimation {
            authManager.login(email: email, password: password)
        }
    }
}

#Preview {
    LoginView()
        .environmentObject(AuthManager())
}
