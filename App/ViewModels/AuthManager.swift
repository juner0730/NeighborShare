//
//  AuthManager.swift
//  App
//
//  認證管理器 - 管理用戶登入狀態
//

import Foundation
import SwiftUI
import Combine

class AuthManager: ObservableObject {
    @Published var isAuthenticated: Bool = false
    @Published var currentUserEmail: String = ""
    
    // MARK: - Public Methods
    
    /// 登入
    func login(email: String, password: String) {
        // 這裡可以加入實際的 API 驗證邏輯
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
