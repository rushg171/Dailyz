//
//  DetailEditView.swift
//  const
//
//  Created by Rushabh Gothi on 26/07/25.
//

import SwiftUI
import PhotosUI
import AVKit


enum LoadState {
    case unknown, loading, success, failed
}

enum ResType{ case image, video}

struct ImageResource {
    var fileUrl: URL
    var loadState: LoadState = .unknown
}

struct VideoResource {
    var video: URL
    var loadState: LoadState = .unknown
}

struct DetailEditView: View {
    
    enum LoadState {
        case unknown, loading, success, failed
    }
    
    @Binding var activity: DailyActivity
    @State private var nd = Date.now
    @State private var selectedItemsPerResource: [UUID: [PhotosPickerItem]] = [:]
    @State var selectedItems: [PhotosPickerItem] = []
    @State var imagesPerResource: [UUID:[ImageResource]] = [:]
    @State var videosPerResource: [UUID:[VideoResource]] = [:]
    @State var images: [UIImage] = []
    
    var body: some View {
        Form {
            Section(header: Text("Activity Info")) {
                TextField("Title", text: $activity.name)
                    .font(.title)
                    .padding(3)
                TextField("Description", text: $activity.text, axis: .vertical)
                    .lineLimit(3...6)
                HStack {
                    Slider(value: $activity.activityLengthInDouble, in: 1...61, step: 1){
                        Text("Time required")
                    }
                    .frame(maxWidth: 240)
                    Spacer()
                    Text(activity.activityLengthInMins<=60 ? "\(activity.activityLengthInMins) mins" :"1+ hrs")
                }
                ThemePickerView(selection: $activity.theme)
            }
            ReminderSettingsView(activity: $activity)
            
            Section(header: Text("Add your resources")) {
                List {
                    ForEach($activity.resources) { $resource in
                        @Bindable var bindableResource = resource
                        VStack {
                            HStack {
                                Image(systemName: "t.square.fill")
                                    .foregroundColor(.secondary)
                                TextField("Resource title", text: Binding(get: { bindableResource.title ?? ""}, set: { bindableResource.title = $0.isEmpty ? nil : $0}))
                            }
                            .padding(.top)
                            HStack {
                                Image(systemName: "link")
                                    .foregroundColor(.secondary)
                                TextField("Any links?", text: Binding(get: { bindableResource.link?.absoluteString ?? ""}, set: { bindableResource.link = URL(string: $0)}))
                                    .keyboardType(.URL)
                                    .autocapitalization(.none)
                                if !isValidURL(link: resource.link) {
                                    Text("Invalid URL")
                                        .foregroundColor(.red)
                                } else {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.green)
                                }
                            }
                            .padding(.top,4)
                            
                            PhotoPickerForResource(
                                resourceID: resource.id,
                                selectedItemsPerResource: $selectedItemsPerResource,
                                imagesPerResource: $imagesPerResource,
                                videosPerResource: $videosPerResource,
                                resource: $resource
                            )
                            
                            if let resourceImages = imagesPerResource[resource.id], !resourceImages.isEmpty {
                                ScrollView(.horizontal) {
                                    HStack {
                                        ForEach(resourceImages.indices, id: \.self) { index in
                                            if let uiImage = UIImage(contentsOfFile: resourceImages[index].fileUrl.path) {
                                                ZStack {
                                                    Image(uiImage: uiImage)
                                                        .resizable()
                                                        .scaledToFit()
                                                        .frame(height: 100)
                                                        .clipped()
                                                        .cornerRadius(8)
                                                    removeButtonView(resId: resource.id, index: index, type: .image)
                                                }
                                                .padding(4)
                                                
                                            } else {
                                                Image(systemName: "photo.trianglebadge.exclamationmark.fill")
                                                    .foregroundColor(.red)
                                                    
                                            }
                                        }
                                    }

                                }
                            }
                            if let resourceVideos = videosPerResource[resource.id], !resourceVideos.isEmpty {
                                ScrollView(.horizontal) {
                                    HStack {
                                        ForEach(resourceVideos.indices, id: \.self) { index in
                                            ZStack {
                                                VideoPlayer(player: AVPlayer(url: resourceVideos[index].video))
                                                    .scaledToFit()
                                                    .frame(height: 200)
                                                    .cornerRadius(8)
                                                removeButtonView(resId: resource.id, index: index, type: .video)
                                            }
                                        }
                                    }

                                }
                            }
                            HStack (alignment: .top){
                                Image(systemName: "t.square.fill")
                                    .foregroundColor(.secondary)
                                TextField("Add your text content", text: Binding(get: { bindableResource.body ?? ""}, set: { bindableResource.body = $0.isEmpty ? nil : $0}), axis: .vertical)
                                    .lineLimit(3...)
                            }
                            .padding(.top)
                            
                        }
                        
                    }
                    .onDelete(perform: deleteResourceItem)
                    
                }
                Button("Add Resource") {
                    activity.resources.append(Resource.emptyResource)
                                }
            }
            
        }.onAppear(){
            print("hello")
            for r in activity.resources {
                for i in r.imageFileUrls {
                    print("FOund file path")
                    print(i.path)
                }
            }
            let savedResources = loadImageResources()
            imagesPerResource = savedResources.imagePerRes
            videosPerResource = savedResources.videoPerRes
        }
    }
    
    private func removeButtonView(resId: UUID, index: Int, type: ResType)-> some View {
        
        return VStack {
            HStack {
                Spacer()
                Button(action: {
                    switch type {
                    case .image:
                        imagesPerResource[resId]?.remove(at: index)
                    case .video:
                        videosPerResource[resId]?.remove(at: index)
                    }
                    
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .padding(-5)
                        .foregroundColor(.red)
                }
            }
            .padding(.top, 5)
            Spacer()
        }
    }
    
    
    private func loadImageResources()->(imagePerRes: [UUID:[ImageResource]], videoPerRes: [UUID:[VideoResource]] ){
        var imagePerRes:[UUID:[ImageResource]] = [:]
        var videoPerRes:[UUID:[VideoResource]] = [:]
        for r in activity.resources {
            var imageResources:[ImageResource] = []
            var videoResources:[VideoResource] = []
            for i in r.imageFileUrls {
                imageResources.append(ImageResource(fileUrl: i))
            }
            for i in r.videoFileUrls {
                videoResources.append(VideoResource(video: i))
            }
            imagePerRes[r.id] = imageResources
            videoPerRes[r.id] = videoResources
        }
        return (imagePerRes, videoPerRes)
    }
    
    private func deleteResourceItem(at offsets: IndexSet) {
        activity.resources.remove(atOffsets: offsets)
    }
    
    private func isValidURL(link: URL?)-> Bool {
        if let link = link {
            return UIApplication.shared.canOpenURL(link)
        }
        return false
    }
    
}


#Preview {
    @Previewable @State var activity = DailyActivity.sampleData[1]
    DetailEditView(activity: $activity)
}
