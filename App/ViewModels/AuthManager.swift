//
//  AuthManager.swift
//  App
//
//  認證管理器 - 管理用戶登入狀態
//

import Foundation
import SwiftUI
import Combine
import FirebaseAuth

class AuthManager: ObservableObject {
    @Published var isAuthenticated: Bool = false
    @Published var currentUserEmail: String = ""
    
    // MARK: - Public Methods
    
    /// 登入（目前為測試版本，直接設定為已登入）
    func login() {
        // 為了測試方便，目前先不串接真實 API
        // 直接將 isAuthenticated 設為 true
        self.isAuthenticated = true
    }
    
    /// 登入（帶參數版本，保留供未來使用）
    func login(email: String, password: String) {
        // 這裡可以加入實際的 FirebaseAuth 驗證邏輯
        // 目前為示範，直接設定為已登入
        self.currentUserEmail = email
        self.isAuthenticated = true
    }
    
    /// 登出
    func logout() {
        self.isAuthenticated = false
        self.currentUserEmail = ""
    }
}
