//
//  ActivityManager.swift
//  const
//
//  Created by Rushabh Gothi on 18/08/25.
//

import Foundation
import SwiftData

struct UpcomingActivity {
    var activity: DailyActivity
    var nextRunDate: Date
}

public struct ActivityManager {
    static func calculateUpcomingActivities(activities: [DailyActivity], context: ModelContext) -> [UpcomingActivity] {
        
        var upcomingActivites: [UpcomingActivity] = []
        let currentDate = Date.now
        let currentWeekday = Calendar.current.component(.weekday, from: currentDate)
        _ = Calendar.current.dateComponents([.hour, .minute], from: currentDate)
        
        for activity in activities {
            let reminderTime = Calendar.current.dateComponents([.hour, .minute], from: activity.reminderSettings.time)
            var reminderDays: Set<Int> = []
            _ = activity.reminderSettings.time
            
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
            
            var nextReminderWeekday: Int = 0
            var nextReminderDate: Date
            
            if getSec(activity.reminderSettings.time)>getSec(currentDate) {
                nextReminderWeekday = checkWeekday(day: currentWeekday, currentWeekday, reminderDays)
            } else {
                nextReminderWeekday = checkWeekday(day: currentWeekday+1, currentWeekday+1, reminderDays)
            }
            
            var components = DateComponents()
            components.weekday = nextReminderWeekday
            components.hour = reminderTime.hour
            components.minute = reminderTime.minute
            
            nextReminderDate = Calendar.current.nextDate(after: currentDate - activity.activityLengthInDouble - 180, matching: components, matchingPolicy: .nextTimePreservingSmallerComponents)!
            
            upcomingActivites.append(UpcomingActivity(activity: activity, nextRunDate: nextReminderDate))
            
            if (currentDate.timeIntervalSince1970 >= nextReminderDate.timeIntervalSince1970 - 90) && (currentDate.timeIntervalSince1970 <= nextReminderDate.timeIntervalSince1970 + Double(activity.activityLengthInMins*60)) {
                print("Running Activity: \(activity.name)")
            }
            
        }
        upcomingActivites.sort {
            $0.nextRunDate < $1.nextRunDate
        }
        return upcomingActivites
    }
    
    static func checkWeekday(day: Int,_ currentDay: Int,_ list: Set<Int>)->Int {
        var day = day
        var currentDay = currentDay
        if (day == 8) {
            day = 1
            currentDay = 1
        }
        if list.contains(day) {
            return day
        }
        if day == (currentDay - 1) || (currentDay == 1 && day == 7){
            return 0
        }
        if day == 7 {
            return checkWeekday(day: 1, currentDay, list)
        }else {
            return checkWeekday(day: day+1, currentDay, list)
        }
    }

    static func getSec(_ date: Date)-> Int {
        let t = Calendar.current.dateComponents([.hour, .minute], from: date)
        let s = t.hour! * 3600 + t.minute! * 60
        
        return s
    }

}


