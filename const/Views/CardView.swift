//
//  CardView.swift
//  const
//
//  Created by Rushabh Gothi on 25/07/25.
//

import SwiftUI

struct CardView: View {
    let activity: DailyActivity
    var body: some View {
        VStack(alignment: .leading){
            Text(activity.name)
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(.gray)
            Text(activity.text)
                .multilineTextAlignment(.leading)
            Spacer()
            HStack {
                Label("\(activity.activityLengthInMins)", systemImage: "clock")
                    .padding(.trailing, 10)
                Label("\(activity.captures.count)", systemImage: "camera")
                Spacer()
                Label("\(activity.resources.count)", systemImage: "document.fill")
                .padding(.trailing, 20)
            }
        }
        .padding()
    }
}

#Preview(traits: .fixedLayout(width: 400, height: 150)) {
    let acitivity = DailyActivity.sampleData[0]
    CardView(activity: acitivity)
}
