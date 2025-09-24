//
//  CountdownView.swift
//  const
//
//  Created by Rushabh Gothi on 18/08/25.
//

import SwiftUI

struct CountdownView: View {
    @Binding var timeRemaining: Int  // 5 minutes
    var fontSize: CGFloat = 32
    
    var body: some View {
        HStack(spacing: 4) {
            FlipNumberView(value: timeRemaining / 60, fontSize: fontSize)   // minutes
            Text(":")
                .font(.system(size: fontSize, weight: .bold, design: .rounded))
                .foregroundColor(.gray)
            FlipNumberView(value: timeRemaining % 60, fontSize: fontSize)   // seconds
        }
        .onAppear {
            startCountdown()
        }
    }
    
    func startCountdown() {
        Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { timer in
            if timeRemaining > 0 {
                withAnimation(.easeInOut(duration: 0.6)) {
                    timeRemaining -= 1
                }
            } else {
                timer.invalidate()
            }
        }
    }
}

struct FlipNumberView: View {
    var value: Int
    var fontSize: CGFloat
    var body: some View {
        Text(String(format: "%02d", value))
            .font(.system(size: fontSize, weight: .bold, design: .rounded))
            .foregroundColor(.gray)
            .monospacedDigit()
            .transition(.asymmetric(
                insertion: .move(edge: .bottom).combined(with: .opacity),
                removal: .move(edge: .top).combined(with: .opacity)
            ))
            .id(value) // important: re-render when value changes
    }
}

#Preview {
    @Previewable @State var timeRemaining = 300
    CountdownView(timeRemaining: $timeRemaining, fontSize: 56)
}
