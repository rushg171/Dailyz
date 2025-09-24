//
//  ReminderSettings.swift
//  const
//
//  Created by Rushabh Gothi on 02/08/25.
//

import Foundation
import SwiftData

@Model
class ReminderSettings: Identifiable {
    var id: UUID
    var time: Date
    var frequency: Frequency
    var weekDays: Set<WeekDays>
    var notificationIdentifiers: [String] = []
    
    
    init(id: UUID = UUID(), time: Date = Date(), frequency: Frequency = .daily, weekDays: Set<WeekDays> = [], notificationIdentifiers: [String] = []) {
        self.id = id
        self.time = time
        self.frequency = frequency
        self.weekDays = weekDays
        self.notificationIdentifiers = notificationIdentifiers
    }
}

enum Frequency: String, Codable, CaseIterable, Identifiable {
    case daily
    case weekdays
    case weekends
    case weekly
    
    var id: String { self.rawValue }
}
enum WeekDays: Int, Codable, CaseIterable, Identifiable {
    case sunday = 1
    case monday = 2
    case tuesday = 3
    case wednesday = 4
    case thursday = 5
    case friday = 6
    case saturday = 7

    var id: Int { self.rawValue }

    var displayName: String {
        switch self {
        case .sunday: return "Sunday"
        case .monday: return "Monday"
        case .tuesday: return "Tuesday"
        case .wednesday: return "Wednesday"
        case .thursday: return "Thursday"
        case .friday: return "Friday"
        case .saturday: return "Saturday"
        }
    }
}


extension ReminderSettings {
    static var defaultSettings: ReminderSettings {
        ReminderSettings(time: Date.now, frequency: .daily, weekDays: [])
    }
}
