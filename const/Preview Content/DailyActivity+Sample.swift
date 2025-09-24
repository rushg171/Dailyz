//
//  DailyActivity+Sample.swift
//  const
//
//  Created by Rushabh Gothi on 25/07/25.
//

import Foundation
import ThemeKit
import SwiftData

@MainActor
class SampleData {
    static let shared = SampleData()
    let modelContainer: ModelContainer
    
    var context: ModelContext {
        modelContainer.mainContext
    }
    
    init() {
        let schema = Schema([
            DailyActivity.self,
            Capture.self
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        
        do {
            modelContainer = try ModelContainer(for: schema, configurations: [modelConfiguration])
            
            insertSampleData()
            try context.save()
        } catch {
            fatalError("Could not initialize ModelContainer: \(error)")
        }
    }
    
    private func insertSampleData() {
        for activity in DailyActivity.sampleData {
            context.insert(activity)
        }
    }
}
