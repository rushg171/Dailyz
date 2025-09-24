//
//  CountdownClockView.swift
//  const
//
//  Created by Rushabh Gothi on 24/09/25.
//

import SwiftUI

struct CountdownClockView: View {
    @State var timeRemaining: Int  // 5 minutes
    @State var totalTime: Int
    var body: some View {
        ZStack{
            Circle()
                .stroke(lineWidth: 16)
                .foregroundColor(.gray)
                .opacity(0.5)
                .frame(width: 250, height: 250)
            Circle()
                .trim(from: 0, to: CGFloat((Double(totalTime-timeRemaining)/Double(totalTime))))
                .stroke(style: StrokeStyle(lineWidth: 16, lineCap: .round, lineJoin: .round))
                .rotationEffect(Angle(degrees: 270))
                .foregroundColor(.blue)
                .opacity(0.5)
                .frame(width: 250, height: 250)
            CountdownView(timeRemaining: $timeRemaining, fontSize: 56)
                .frame(width: 250, height: 250)
        }
    }
}

#Preview {
    CountdownClockView(timeRemaining: 10, totalTime: 10)
}
