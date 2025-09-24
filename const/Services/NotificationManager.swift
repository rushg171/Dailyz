//
//  NotificationManager.swift
//  const
//
//  Created by Rushabh Gothi on 29/07/25.
//

import Foundation
import UserNotifications
import SwiftData

struct NotificationManager {
    static func requestAuthorization() async -> Bool {
        let center = UNUserNotificationCenter.current()
        do {
            try await center.requestAuthorization(options: [.alert, .badge, .sound])
            return true
        } catch {
            print("Error requesting authorization: \(error)")
            return false
        }
    }
    static func createReminderNotifications(activity: DailyActivity, context: ModelContext) async {
        let reminderTime = activity.reminderSettings.time
        var reminderDays: Set<Int> = []
        
        switch activity.reminderSettings.frequency {
        case .daily:
            reminderDays = [1,2,3,4,5,6,7]
        case .weekdays:
            reminderDays = [2,3,4,5,6]
        case .weekends:
            reminderDays = [1,7]
        case .weekly:
            reminderDays = Set(activity.reminderSettings.weekDays.map{$0.rawValue})
        }
        
        let notificationContent = UNMutableNotificationContent()
        notificationContent.title = activity.name
        notificationContent.body = "It's time to \(activity.name)!"
        notificationContent.sound = .default
        
        var dateComponents = DateComponents()
        dateComponents.calendar = Calendar.current
        dateComponents.hour = Calendar.current.component(.hour, from: reminderTime)
        dateComponents.minute = Calendar.current.component(.minute, from: reminderTime)
        
        var notificationRequests: [UNNotificationRequest] = []
        var notificationIdentifiers: [String] = []
        for day in reminderDays {
            dateComponents.weekday = day
            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
            
            let uuidString = UUID().uuidString
            let request = UNNotificationRequest(identifier: uuidString, content: notificationContent, trigger: trigger)
            notificationRequests.append(request)
            notificationIdentifiers.append(uuidString)
            print("Notification Added \(uuidString)")
        }
        
        
        let notificationCenter = UNUserNotificationCenter.current()
        do {
            notificationCenter.removePendingNotificationRequests(withIdentifiers: Array(activity.reminderSettings.notificationIdentifiers))
            for request in notificationRequests {
                try await notificationCenter.add(request)
            }
            activity.reminderSettings.notificationIdentifiers = notificationIdentifiers
        } catch {
            print("Error scheduling notification \(error)")
        }
    }
    
    static func removePendingNotifications(activity: DailyActivity, context: ModelContext) async {
        do {
            let center = UNUserNotificationCenter.current()
            try await center.removeDeliveredNotifications(withIdentifiers: Array(activity.reminderSettings.notificationIdentifiers))
        } catch {
            print("Error removing pending notifications: \(error)")
        }
    }
}
