//
//  DetailView.swift
//  const
//
//  Created by Rushabh Gothi on 25/07/25.
//

import SwiftUI

struct DetailView: View {
    @Environment(\.modelContext) private var context
    @EnvironmentObject private var appData: AppData
    @Bindable var activity: DailyActivity
    
    @State private var isPresentingEditView = false
    @State private var editingActivity = DailyActivity.emptyActivity
    
    var body: some View {
        List() {
            if !appData.notificationAuthorized {
                VStack {
                    Label("Notifications are not authorized", systemImage: "bell.slash.fill")
                        .font(.headline)
                        .foregroundColor(.red)
                    Text("Please go to settings and authorize notifications")
                        .font(.caption)
                        .padding(.leading, 48)
                }
            }
            Section(header: Text("Activity info")) {
                NavigationLink(destination: CameraView()) {
                    Label("Mark Completed", systemImage: "checkmark.circle")
                        .font(.headline)
                        .foregroundColor(.accentColor)
                }
                HStack {
                    Label("Length", systemImage: "watchface.applewatch.case")
                    Spacer()
                    Text("\(activity.activityLengthInMins) minutes")
                }
                .accessibilityElement(children: .combine)
                HStack {
                    Label("Theme", systemImage: "paintpalette")
                    Spacer()
                    Text(activity.theme.name)
                        .padding(4)
                        .foregroundColor(activity.theme.accentColor)
                        .background(activity.theme.mainColor)
                        .cornerRadius(4)
                }
                .accessibilityElement(children: .combine)
            }
            Section(header: Text("Resources")) {
                ResourceListView(resources: activity.resources)
            }
            Section(header: Text("Progress")) {
                ProgressView(activity: activity)
            }
        }
        .navigationTitle(activity.name)
        .toolbar {
            Button("Edit") {
                isPresentingEditView = true
                editingActivity = activity
            }
        }
        .sheet(isPresented: $isPresentingEditView){
            NavigationStack {
                DetailEditView(activity: $editingActivity)
                    .navigationTitle(Text(activity.name))
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Cancel") {
                                isPresentingEditView = false
                            }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Done") {
                                isPresentingEditView = false
                                activity.name = editingActivity.name
                                activity.text = editingActivity.text
                                activity.activityLengthInMins = editingActivity.activityLengthInMins
                                
                                activity.theme = editingActivity.theme
                                
                                Task {
                                    await NotificationManager.createReminderNotifications(activity: activity, context: context)
                                }
                            }
                        }
                    }
            }
        }
    }
        
    
    
    
//    private func resourcesSection() -> some View {
//        Section(header: Text("Resources")) {
//                    ForEach(activity.resources) { resource in
//                        if resource.resourceType == .url {
//                            if let url = resource.link {
//                                Link(destination: url) {
//                                    Label( resource.name ?? url.absolu, systemImage: "link")
//                                }
//                            } else {
//                                Text("Invalid URL")
//                                    .foregroundColor(.red)
//                            }
//                        }
//                    }
//                }
//    }
}

#Preview {
    NavigationStack {
        DetailView(activity: DailyActivity.sampleData[0])
            .environmentObject(AppData())
    }
}
