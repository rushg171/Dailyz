//
//  ProgressView.swift
//  const
//
//  Created by Rushabh Gothi on 11/08/25.
//

import SwiftUI

struct ProgressView: View {
    @Bindable var activity: DailyActivity
    
    @State private var currentMonth = Date.now
    @State private var days: [Date] = []
    @State private var selectedDate = Date.now
    
    
    let daysOfWeek = Date.capitalizedFirstLettersOfWeekdays
    let columns = Array(repeating: GridItem(.flexible()), count: 7)
    
    var body: some View {
        VStack {
            HStack {
                Spacer()
                Text(currentMonth.formatted(.dateTime.year().month()))
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.blue)
                Button {
                    currentMonth = Calendar.current.date(byAdding: .month, value: -1, to: currentMonth)!
                    updateDays()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.title2)
                        .foregroundColor(.blue)
                }
                .contentShape(Rectangle())
                Button {
                    currentMonth = Calendar.current.date(byAdding: .month, value: 1, to: currentMonth)!
                    updateDays()
                } label: {
                    Image(systemName: "chevron.right")
                        .font(.title2)
                        .foregroundColor(.blue)
                }
                .contentShape(Rectangle())
            }
            .padding(.vertical, 8)
            HStack {
                ForEach(daysOfWeek.indices, id:\.self) { index in
                    Text(daysOfWeek[index])
                        .font(.system(size: 14, weight: .medium))
                        .frame(maxWidth: .infinity)
                        .foregroundColor(.gray)
                }
            }
            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(days, id: \.self) { day in
                    Text(day.formatted(.dateTime.day()))
                        .font(.system(size: 14, weight: .medium))
                        .frame(maxWidth: .infinity, minHeight: 40)
                        .background(RoundedRectangle(cornerRadius: 8).foregroundStyle(foregroundStyle(for: day))
                        )
                }
            }
        }
        .buttonStyle(.borderless)
        .onAppear {
            updateDays()
        }
    }
    
    
    private func updateDays() {
        days = currentMonth.calendarDisplayDays
    }
    
    private func foregroundStyle(for day: Date) -> Color {
        let isDifferentMonth = day.monthInt != currentMonth.monthInt
        let isSelectedDate = day.formattedDate == Date.now.formattedDate
        let isPastDate = day < Date.now.startOfDay
        
        if isDifferentMonth {
            return .gray.opacity(0.3)
        } else if isPastDate {
            return .blue.opacity(0.3)
        } else {
            return isSelectedDate ? .green : .blue
        }
    }
    
}

#Preview {
    @Previewable @State var activity = DailyActivity.sampleData[0]
    List{
        Section("Progress") {
            ProgressView(activity: activity)
        }
    }
}
