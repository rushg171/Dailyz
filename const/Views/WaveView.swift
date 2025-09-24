//
//  WaveView.swift
//  const
//
//  Created by Rushabh Gothi on 16/08/25.
//

import SwiftUI

struct WaveView: View {
    var percent: Float = 0.2
    @State private var phase: Angle = Angle(degrees: 0)
    var body: some View {
        ZStack {
            WaveShape(percent: percent, phase: phase).fill()
            Text(/*@START_MENU_TOKEN@*/"Hello, World!"/*@END_MENU_TOKEN@*/)
        }
        .onAppear {
            withAnimation(.linear(duration: 1.3).repeatForever(autoreverses: false)) {
                self.phase = Angle(degrees: 360)
            }
        }
        .frame(width: .infinity, height: 300)
        .padding(0)
    }
}

struct WaveShape: Shape {
    var percent: Float
    var phase: Angle
    
    var animatableData: Double {
        get { phase.degrees }
        set { phase = Angle(degrees: newValue) }
    }
    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        var yOffset = rect.height*CGFloat(1 - percent)
        path.move(to: CGPoint(x: -50, y: yOffset))
        
        for angle in stride(from: 0.0, through: 390, by: 5) {
            let shifted = angle + phase.degrees
            
            // Convert to radians explicitly
            let radians = Angle(degrees: shifted).radians
            
            // Sine offset (scaled down)
            let waveOffset = 0.02 * sin(radians)
            
            // Base line
            let baseY = rect.height * CGFloat(1 - percent)
            
            // Final y
            let y = baseY + 450 * CGFloat(waveOffset)
            
            let x = rect.width / 360 * CGFloat(angle)
            path.addLine(to: CGPoint(x: x, y: y))
        }

        path.addLine(to: CGPoint(x: rect.width, y: rect.height))
        path.addLine(to: CGPoint(x: 0, y: rect.height))
        
        return path
    }
}

#Preview {
    WaveView()
}
