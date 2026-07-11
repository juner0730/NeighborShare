//
//  DemoApp.swift
//  App
//
//  SwiftUI App 進入點
//

import SwiftUI
import FirebaseCore

@main
struct DemoApp: App {
    @StateObject var dataManager = DataManager()
    @StateObject var authManager = AuthManager()
    
    init() {
        FirebaseApp.configure()
    }
    
    var body: some Scene {
        WindowGroup {
            if authManager.isAuthenticated {
                MainTabView()
                    .environmentObject(dataManager)
                    .environmentObject(authManager)
            } else {
                LoginView()
                    .environmentObject(authManager)
            }
        }
    }
}
