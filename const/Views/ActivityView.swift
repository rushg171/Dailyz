//
//  ActivityView.swift
//  const
//
//  Created by Rushabh Gothi on 25/07/25.
//

import SwiftUI
import SwiftData
import CoreData

struct ActivityView: View {
    @Query var activities: [DailyActivity]
    @Environment(\.modelContext) private var context
    @EnvironmentObject var appData: AppData
    
    @State private var isPresentingEditView = false
    @State private var newActivity = DailyActivity.emptyActivity
    var body: some View {
        let totalTime = activities.reduce(0) { $0 + $1.activityLengthInMins }
        NavigationStack {
            List {
                ForEach(activities) { activity in
                    NavigationLink(destination: DetailView(activity: activity)) {
                        CardView(activity: activity)
                    }
                }
                .onDelete(perform: deleteActivity(at:))
            }
            .navigationTitle("Your Dailyz")
            
            .toolbar{
                ToolbarItem(placement: .cancellationAction){
                    Text("Total Time: \(totalTime) mins")
                        .fontWeight(.semibold)
                        .foregroundColor(.gray)
                    
                }
                ToolbarItem(placement: .confirmationAction){
                    Button(action: {
                        isPresentingEditView = true
                        newActivity = DailyActivity.emptyActivity
                    }){
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $isPresentingEditView) {
                NavigationStack {
                    DetailEditView(activity: $newActivity)
                        .navigationTitle(Text("New Activity"))
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button("Cancel") {
                                    isPresentingEditView = false
                                }
                            }
                            ToolbarItem(placement: .confirmationAction) {
                                Button("Done") {
                                    isPresentingEditView = false
                                    context.insert(newActivity)
                                    Task {
                                        await NotificationManager.createReminderNotifications(activity: newActivity, context: context)
                                        newActivity = .emptyActivity
                                    }
                                }
                            }
                        }
                }
            }
            .task {
//                wipeAllData()
                if activities.isEmpty {
                    for activity in DailyActivity.sampleData {
                        context.insert(activity)
                    }
                    try? context.save()
                }
                let notificationAuthorized = await NotificationManager.requestAuthorization()
                if notificationAuthorized {
                    appData.notificationAuthorized = true
                } else {
                    print("Notification authorization denied")
                    appData.notificationAuthorized = false
                }
            }
        }
    }
    
    private func deleteActivity(at indexes: IndexSet) {
        for index in indexes {
            context.delete(activities[index])
        }
    }
    
    func wipeAllData() {
        let fetchDescriptor = FetchDescriptor<DailyActivity>() // Replace with your model
        if let results = try? context.fetch(fetchDescriptor) {
                for item in results {
                    context.delete(item)
                }
                try? context.save()
            }
    }
    func deletePersistentStore() {
        let persistentContainer = PersistenceController.shared.container
        let coordinator = persistentContainer.persistentStoreCoordinator
        print("aayein")
        for store in coordinator.persistentStores {
            print("aayein \(store.url?.path ?? "nul")")
            if let url = store.url {
                print("yelogaya \(url)")
                try? coordinator.destroyPersistentStore(at: url, ofType: NSSQLiteStoreType, options: nil)
            }
        }
    }

}

#Preview {
    ActivityView()
        .modelContainer(SampleData.shared.modelContainer)
        .environmentObject(AppData())
}
