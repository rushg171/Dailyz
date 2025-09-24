//
//  VideoListView.swift
//  const
//
//  Created by Rushabh Gothi on 05/08/25.
//

import SwiftUI
import AVKit

struct VideoListView: View {
    @State var videoFileUrls: [URL] = []
    var body: some View {
        VStack {
            ForEach(videoFileUrls.indices, id: \.self) { index in
                VideoPlayer(player: AVPlayer(url: videoFileUrls[index]))
                    .scaledToFit()
                    .frame(height: 200)
                    .cornerRadius(8)
            }
        }

    }
}

#Preview {
    VideoListView()
}
