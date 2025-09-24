//
//  PhotoPickerForResource.swift
//  const
//
//  Created by Rushabh Gothi on 31/07/25.
//

import SwiftUI
import PhotosUI // Make sure PhotosUI is imported

struct Movie: Transferable {
    let url: URL
    
    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(contentType: .movie) { movie in
            SentTransferredFile(movie.url)
        } importing: { receivedFile in
            let copy = URL.documentsDirectory.appending(path: "video_resource_\(UUID()).mp4")
            try FileManager.default.copyItem(at: receivedFile.file, to: copy)
            return Self.init(url: copy)
        }
    }
}

struct PhotoPickerForResource: View {
    let resourceID: UUID
    @Binding var selectedItemsPerResource: [UUID: [PhotosPickerItem]]
    @Binding var imagesPerResource: [UUID: [ImageResource]]
    @Binding var videosPerResource: [UUID: [VideoResource]]
    @Binding var resource: Resource

    var body: some View {
        PhotosPicker(selection: bindingForResource(resourceID)) {
            Text("Add photos/videos")
                .foregroundColor(.blue)
                .underline()
        }
        // Explicitly use `newValue` only, if `oldValue` isn't strictly needed for logic.
        // This can sometimes simplify compiler's work.
        .onChange(of: selectedItemsPerResource[resourceID]) { _, newValue in
            handlePhotosPickerChange(newItems: newValue ?? [])
        }
        .buttonStyle(PlainButtonStyle())
        .padding(.top)
    }

    // Helper Binding for PhotosPicker selection
    private func bindingForResource(_ id: UUID) -> Binding<[PhotosPickerItem]> {
        Binding(
            get: { selectedItemsPerResource[id] ?? [] },
            set: { selectedItemsPerResource[id] = $0 }
        )
    }

    // Helper method to encapsulate async logic, called by onChange
    private func handlePhotosPickerChange(newItems: [PhotosPickerItem]) {
        Task {
            // Clear existing images for this resource before loading new ones
            await MainActor.run {
                imagesPerResource[resourceID] = []
            }
            await loadSelectedImages(id: resourceID, selectedItems: newItems)
        }
    }

    // This function must be async
    private func loadSelectedImages(id: UUID, selectedItems: [PhotosPickerItem]) async {
        print("Resource ID in loadSelectedImages: \(id)")
        print("Selected Items count in loadSelectedImages: \(selectedItems.count)")

        guard !selectedItems.isEmpty else {
            await MainActor.run {
                imagesPerResource[id] = []
            }
            return
        }

        var loadedImagesBuffer: [ImageResource] = []
        var loadedVideosBuffer: [VideoResource] = []

        for item in selectedItems {
            do {
                let supportedTypes = item.supportedContentTypes
                if supportedTypes.contains(where: {$0.conforms(to: .movie)}) {
                    if let movie = try await item.loadTransferable(type: Movie.self) {
                        loadedVideosBuffer.append(VideoResource(video: movie.url, loadState: .success))
                    }else {
                        print("Failed to transfer video")
                    }
                }else if let data = try await item.loadTransferable(type: Data.self){
                    // Save to disk (your original logic)
                    let fileName = "photo_resource_\(UUID().uuidString).jpg"
                    let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
                    let fileUrl = documentsURL.appendingPathComponent(fileName)
                    try data.write(to: fileUrl)
                    print("Saved image to \(fileUrl.path)")
                    loadedImagesBuffer.append(ImageResource(fileUrl: fileUrl, loadState: .success))
                    
                } else {
                    print("Failed to load image data for item.")
                }
            } catch {
                print("Error loading file: \(error)")
            }
        }

        await MainActor.run {
            self.imagesPerResource[id] = loadedImagesBuffer
            self.videosPerResource[id] = loadedVideosBuffer
            resource.imageFileUrls = loadedImagesBuffer.map(\.self.fileUrl)
            resource.videoFileUrls = loadedVideosBuffer.map(\.self.video)
        }
    }
}
