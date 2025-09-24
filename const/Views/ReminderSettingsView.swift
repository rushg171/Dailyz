//
//  ReminderSettingsView.swift
//  const
//
//  Created by Rushabh Gothi on 02/08/25.
//

import SwiftUI

struct ReminderSettingsView: View {
    let daysOfTheWeek = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
    @Binding var activity: DailyActivity
    @State var selectedRepeat: Int? = 4
    
    @State private var selectedOptions : Set<String> = Set<String>()
    
    var body: some View {
        Section(header: Text("Reminder Settings"), footer: Text("Event will occur every \(repeatDescription(for: selectedRepeat ?? 1))")){
                List {
                    HStack {
                        Image(systemName: "clock.fill")
                            .foregroundColor(.blue)
                        DatePicker("Time", selection: Binding<Date>(
                            get: { activity.reminderSettings.time},
                            set: { activity.reminderSettings.time = $0 }
                        ), displayedComponents: .hourAndMinute)
                    }
                    HStack {
                        Image(systemName: "repeat")
                            .foregroundColor(.blue)
                        
                        Picker("Repeat", selection: $activity.reminderSettings.frequency) {
                            ForEach(Frequency.allCases) { frequency in
                                Text(frequency.rawValue.capitalized).tag(frequency)
                            }
                        }
                        .pickerStyle(.menu)
                    }
                }
            }
        if activity.reminderSettings.frequency == .weekly {
            Section(header: Text("\(activity.reminderSettings.weekDays.count) days selected")) {
                List {
                    ForEach(WeekDays.allCases) { day in
                        HStack {
                            Text(day.displayName)
                            Spacer()
                            if activity.reminderSettings.weekDays.contains(day) {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.blue)
                            }
                        }
                        .contentShape(Rectangle()) // Makes entire row tappable
                        .onTapGesture {
                            if activity.reminderSettings.weekDays.contains(day) {
                                activity.reminderSettings.weekDays.remove(day)
                            } else {
                                activity.reminderSettings.weekDays.insert(day)
                            }
                        }
                    }
                }
            }
        }

    }
    private func repeatDescription(for value: Int) -> String {
        switch value {
        case 1: return "day"
        case 2: return "weekday"
        case 3: return "weekend"
        case 4: return "week"
        default: return "selected interval"
        }
    }

    
    private func defaultReminderTime() -> Date {
        Calendar.current.date(bySettingHour: 9, minute: 0, second: 0, of: Date())!
    }
}

#Preview {
    @Previewable @State var activity = DailyActivity.sampleData[1]
    ReminderSettingsView(activity: $activity)
}
