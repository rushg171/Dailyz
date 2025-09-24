//
//  RootView.swift
//  const
//
//  Created by Rushabh Gothi on 17/08/25.
//

import SwiftUI
import SwiftData
import CoreData

struct RootView: View {
    @Environment(\.modelContext) private var modelContext
    @Query var activities: [DailyActivity]
    @StateObject var appData = AppData()
    let persistenceController = PersistenceController.shared
    @State var upcomingActivities: [UpcomingActivity] = []
    
    private var timer = Timer.publish(every: 30, on: .main, in: .common).autoconnect()
    @State private var runningActivity: DailyActivity? = nil
    
    var body: some View {
        ZStack {
            // your app’s main navigation
            ActivityView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
                .environmentObject(appData)
                .modelContainer(for: [DailyActivity.self, Capture.self, Resource.self, ReminderSettings.self])
        }
        .ignoresSafeArea()
        .onAppear() {
            checkUpcomingActivities()
        }
        .onChange(of: activities.map { $0.reminderSettings.time }) { oldValue, newValue in
            checkUpcomingActivities()
        }
        .onReceive(timer) { _ in
            checkUpcomingActivities()
        }
        .overlay(alignment: .bottom) {
            StackedCards(upcomingActivities: $upcomingActivities)
                .zIndex(1)
        }
    }
    
    func getSec(_ date: Date)-> Int {
        let t = Calendar.current.dateComponents([.hour, .minute], from: date)
        let s = t.hour! * 3600 + t.minute! * 60
        return s
    }
    
    func checkUpcomingActivities() {
        let local = ISO8601DateFormatter()
        local.timeZone = .current
        local.formatOptions = [.withInternetDateTime, .withTimeZone]
        let activitySchedule = ActivityManager.calculateUpcomingActivities(activities: activities, context: modelContext)
        upcomingActivities = []
        for activity in activitySchedule {
            print("Activity: \(activity.activity.name)")
            print("NextRun: \(local.string(from: activity.nextRunDate))")
            if (activity.nextRunDate - 3600) < Date.now {
                upcomingActivities.append(activity)
            }
        }
//        for activity in activities {
//            let time = activity.reminderSettings.time
//            if (getSec(Date.now) <= getSec(time) && getSec(Date.now) >= getSec(time) - 300) {
//                runningActivity = activity
//            }
//        }
    }
}


#Preview {
    RootView()
        .modelContainer(SampleData.shared.modelContainer)
        .environmentObject(AppData())
}
