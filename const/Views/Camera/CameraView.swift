//
//  CameraView.swift
//  const
//
//  Created by Rushabh Gothi on 11/08/25.
//

import SwiftUI

struct CameraView: View {
    @StateObject private var model = CameraModel()
    
    var body: some View {
        ZStack {
            if let _ = model.photoToken {
                SaveImageView()
            } else if let _ = model.movieFileUrl {
                SaveVideoView()
            } else {
                PreviewView()
                    .onAppear {
                        model.camera.isPreviewPaused = false
                    }
                    .onDisappear {
                        model.camera.isPreviewPaused = true
                    }
            }
        }
        .task {
            await model.camera.start()
        }
        .ignoresSafeArea(.all)
        .environmentObject(model)
    }
}

#Preview {
    CameraView()
}
