//
//  StackedCards.swift
//  const
//
//  Created by Rushabh Gothi on 18/08/25.
//

import SwiftUI

struct Card: Identifiable {
    let id = UUID()
    let color: Color
    let title: String
}

struct StackedCards: View {
    @Binding var upcomingActivities : [UpcomingActivity]
    
    @State private var dragOffset: CGSize = .zero
    
    var body: some View {
        ZStack {
            ForEach(Array(upcomingActivities.enumerated()), id: \.self.element.activity.id) { index, upcomingActivity in
                RunningActivityOverview(activity: upcomingActivity.activity)
                    .scaleEffect(index == 0 ? 1.0 : 0.9) // top card is largest
                    .offset(y: index == 0 ? dragOffset.height : -20) // move dragged card
                    .zIndex(Double(upcomingActivities.count - index)) // top card highest zIndex
                    .rotationEffect(.degrees(index == 0 ? Double(dragOffset.width / 10) : 0))
                    .gesture(
                        index == 0 ? dragGesture(for: upcomingActivity) : nil
                    )
                    .animation(.spring(), value: dragOffset)
                    
            }
        }
        .frame(maxWidth: .infinity, maxHeight: 200)
    }
    
    private func dragGesture(for card: UpcomingActivity) -> some Gesture {
        DragGesture()
            .onChanged { value in
                dragOffset = value.translation
            }
            .onEnded { value in
                if abs(value.translation.height) > 100 { // swipe threshold
                    moveCardToBack(card)
                }
                dragOffset = .zero
            }
    }
    
    private func moveCardToBack(_ card: UpcomingActivity) {
        // move top card to back of stack
        withAnimation(.spring()) {
            upcomingActivities.append(upcomingActivities.removeFirst())
        }
    }
}


#Preview {
    @Previewable @State var upcoming = [UpcomingActivity(activity: DailyActivity.sampleData[0], nextRunDate: Date.now), UpcomingActivity(activity: DailyActivity.sampleData[1], nextRunDate: Date.now),UpcomingActivity(activity: DailyActivity.sampleData[3], nextRunDate: Date.now),UpcomingActivity(activity: DailyActivity.sampleData[2], nextRunDate: Date.now)]
    StackedCards(upcomingActivities: $upcoming)
}
