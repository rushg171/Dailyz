//
//  DailyActivity.swift
//  const
//
//  Created by Rushabh Gothi on 25/07/25.
//

import Foundation
import ThemeKit
import SwiftData

@Model
class DailyActivity: Identifiable {
    var id: UUID
    var name: String
    var text: String
    var activityLengthInMins: Int
    var activityLengthInDouble: Double{
        get { Double(activityLengthInMins) }
        set {activityLengthInMins = Int(newValue)}
    }
    var reminderSettings: ReminderSettings
    var resources: [Resource]
    var captures: [Capture]
    var theme: Theme
    var running: Bool
    var startTime: Date?
    
    init(id: UUID = UUID(), name: String, text: String, activityLengthInMins: Int, resources: [Resource] = [], reminderSettings: ReminderSettings = ReminderSettings.defaultSettings, theme: Theme, captures: [Capture], running: Bool = false) {
        self.id = id
        self.name = name
        self.text = text
        self.activityLengthInMins = activityLengthInMins
        self.reminderSettings = reminderSettings
        self.resources = resources
        self.captures = captures
        self.theme = theme
        self.running = running
    }
    
    static let sampleData: [DailyActivity] = [
        DailyActivity(name: "Workout", text: "Morning exercise routine with streching", activityLengthInMins: 30, resources: [Resource(resourceType:.url, link: URL(string: "https://via.placeholder.com/150")!, title: "Jumping Jacks")], reminderSettings: ReminderSettings.defaultSettings, theme: .bubblegum, captures: Capture.sampleData, running: false),
        DailyActivity(name: "Teeth Cleaning",  text: "I need to brush my teeth and floss", activityLengthInMins: 5, resources: [Resource(resourceType:.url, link: URL(string: "https://via.placeholder.com/150")!, title: "Brush Technique", body: "The brush techniques involdkj sifjso sflsijd slikfjoi sfljwe0 fwe0"), Resource(resourceType:.url, link: URL(string: "https://via.placeholder.com/150")!, title: "Brush Technique"), Resource(resourceType:.url, link: URL(string: "https://via.placeholder.com/150")!, title: "Brush Technique")], theme: .yellow, captures: Capture.sampleData),
        DailyActivity(name: "Bedtime Meditation", text: "Meditate with deep breathing for 10 minutes", activityLengthInMins: 10, resources: [Resource(resourceType:.url, link: URL(string: "https://via.placeholder.com/150")!, title: "Breathing Deep")], theme: .teal, captures: Capture.sampleData),
        DailyActivity(name: "Read", text: "Read a novel", activityLengthInMins: 15, resources: [Resource(resourceType:.url, link: URL(string: "https://via.placeholder.com/150")!, title: "Big book")], theme: .oxblood, captures: Capture.sampleData),
    ]

}

extension DailyActivity {
    static var emptyActivity: DailyActivity {
        DailyActivity(name: "", text: "", activityLengthInMins: 5, resources: [], theme: .sky, captures: [], running: false)
    }
}
