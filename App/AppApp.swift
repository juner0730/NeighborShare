//
//  DemoApp.swift
//  App
//
//  SwiftUI App 進入點
//

import SwiftUI

@main
struct DemoApp: App {
    @StateObject var dataManager = DataManager()
    
    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(dataManager)
        }
    }
}
