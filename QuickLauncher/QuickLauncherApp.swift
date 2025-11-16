//
//  QuickLauncherApp.swift
//  QuickLauncher
//
//  Created by wangxin on 2025/11/16.
//

import SwiftUI

@main
struct QuickLauncherApp: App {
    @StateObject private var store = ShortcutStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
        }
    }
}
