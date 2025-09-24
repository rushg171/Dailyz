//
//  constApp.swift
//  const
//
//  Created by Rushabh Gothi on 22/07/25.
//

import SwiftUI
import SwiftData

@main
struct constApp: App {
    @StateObject var appData = AppData()
    let persistenceController = PersistenceController.shared
    
    var body: some Scene {
            WindowGroup {
                RootView()
                    .environmentObject(appData)
                    .modelContainer(for: [DailyActivity.self, Capture.self, Resource.self, ReminderSettings.self])
        }
    }
}

