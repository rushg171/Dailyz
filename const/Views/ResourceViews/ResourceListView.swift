//
//  ResourceListView.swift
//  const
//
//  Created by Rushabh Gothi on 01/08/25.
//

import SwiftUI
import AVKit
import PhotosUI

struct ResourceListView: View {
    var resources: [Resource] = []
    
    var body: some View {
        ForEach(resources) { resource in
            VStack(alignment: .leading, spacing: 8) {
                if let title = resource.title {
                    Text(title)
                        .font(.title)
                        .foregroundColor(.primary)
                }
                if let url = resource.link {
                    Link(destination: url) {
                        HStack {
                            Image(systemName: "link")
                            Text(resource.title ?? url.absoluteString)
                        }
                    }
                }
                if !resource.imageFileUrls.isEmpty {
                        VStack {
                            ForEach(resource.imageFileUrls.indices, id: \.self) { index in
                                if let uiImage = UIImage(contentsOfFile: resource.imageFileUrls[index].path) {
                                    Image(uiImage: uiImage)
                                        .resizable()
                                        .scaledToFit()
                                        .cornerRadius(8)
                                } else {
                                    Image(systemName: "exclamationmark.square")
                                        .foregroundColor(.red)
                                        
                                }
                            }
                        }
                }
                if !resource.videoFileUrls.isEmpty {
                    VideoListView(videoFileUrls: resource.videoFileUrls)
                }
                if let body = resource.body {
                    Text(body)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .foregroundColor(.primary)
                }
                
            }
        }
    }
}

#Preview {
    ResourceListView(resources: DailyActivity.sampleData[1].resources)
}
