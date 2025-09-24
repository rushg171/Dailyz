//
//  RunningActivityOverview.swift
//  const
//
//  Created by Rushabh Gothi on 17/08/25.
//

import SwiftUI

struct RunningActivityOverview: View {
    var activity: DailyActivity
    @State var percent: Float = 0.0
    @State var phase = Angle(degrees: 0)
    
    var body: some View {
        ZStack {
            VStack (alignment: .leading) {
                HStack {
                    Image(systemName: "figure.run.square.stack")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .foregroundColor(getForegroundColor())
                        .padding(8)
                    Text(activity.name)
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(getForegroundColor())
                        .frame(alignment: .leading)
                    Spacer()
                    if !activity.running {
                        Button {
                            startActivity()
                        } label: {
                            Image(systemName: "play.circle")
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .padding(8)
                        }
                    }
                    if activity.running {
//                        CountdownView(timeRemaining: activity.activityLengthInMins * 60)
                    }
                    
                }
                .padding()
            }
            .zIndex(1)
            .frame(maxWidth: .infinity, maxHeight: 100, alignment: .leading)
            WaveShape(percent: percent, phase: phase)
        }
        .frame(maxWidth: .infinity, maxHeight: 100, alignment: .leading)
        .background(activity.theme.mainColor.opacity(0.2))
        .background(.ultraThinMaterial)
        .cornerRadius(32)
        .padding(.horizontal, 8)
        .padding(.vertical, 32)
        .onAppear {
            activity.startTime = nil
            activity.running = false
            withAnimation(.linear(duration: 1.3).repeatForever(autoreverses: false)) {
                self.phase = Angle(degrees: 360)
            }
        }
        
    }
    
    func startActivity() {
        print("Starting activity \(activity.name)")
        activity.running = true
        activity.startTime = Date.now
        Timer.scheduledTimer(withTimeInterval: 5, repeats: true) { timer in
            if activity.startTime != nil {
                withAnimation(.easeInOut(duration: 0.6)) {
                        percent = -Float(activity.startTime!.timeIntervalSinceNow / Double(activity.activityLengthInMins * 60))
                }
                if activity.startTime! + activity.activityLengthInDouble * 60 <= Date.now {
                    activity.running = false
                    activity.startTime = nil
                }
            } else {
                timer.invalidate()
            }
            if percent >= 1 {
                timer.invalidate()
            }
        }
            
    }
    
    func getForegroundColor()->Color{
        return (percent >= 0.5) ? .white :  .black
    }
}

#Preview {
    RunningActivityOverview(activity: DailyActivity.sampleData[1])
}
