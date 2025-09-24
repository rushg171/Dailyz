//
//  AppPreview.swift
//  const
//
//  Created by Rushabh Gothi on 17/08/25.
//

import SwiftUI
import SwiftData
import CoreData

struct constApp_Preview: View {
    @StateObject var appData = AppData()
    @Query var activities: [DailyActivity]
    
    @State var currentActivities: [DailyActivity] = []
    
    var body: some View {
        ActivityView()
            .environmentObject(appData)
            .modelContainer(for: [DailyActivity.self, Capture.self, Resource.self, ReminderSettings.self])
            .overlay(alignment: .bottom) {
                ZStack {
                    RunningActivityBar(activity: DailyActivity.sampleData[1])
                        .padding(.bottom, 30)
                        .padding(.horizontal, 10)
                    RunningActivityBar(activity: DailyActivity.sampleData[0])
                }
            }
            .onAppear {
                Task {
                    for activity in activities {
                        let hourNminute = Calendar.current.dateComponents([.hour, .minute], from: activity.reminderSettings.time)
                        print("Name: \(activity.name)")
                        print("hours: \(String(describing: hourNminute.hour))")
                        print("minute: \(String(describing: hourNminute.minute))")
                        
                    }
                }
            }
            
    }
        
    
    
}

struct RunningActivityBar: View {
    var activity: DailyActivity
    var body: some View {
        RunningActivityOverview(activity: activity)
            .transition(.asymmetric(
                insertion: .move(edge: .bottom).combined(with: .opacity),
                removal: .move(edge: .top).combined(with: .opacity)
            ))
    }
}

#Preview {
    constApp_Preview()
        .modelContainer(SampleData.shared.modelContainer)
        .environmentObject(AppData())
}
