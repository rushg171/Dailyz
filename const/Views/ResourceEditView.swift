import SwiftUI
import PhotosUI

struct ResourceEditRow: View {
    @Binding var resource: Resource
    @State private var selectedItemsForThisResource: [PhotosPickerItem] = []
    @Binding var imagesPerResource: [UUID: [UIImage]]

    var body: some View {
        VStack {
            HStack {
                Image(systemName: "t.square.fill")
                    .foregroundColor(.secondary)
                TextField("Resource title", text: Binding(
                    get: { resource.title ?? "" },
                    set: { resource.title = $0.isEmpty ? nil : $0 }
                ))
            }
            .padding(.top)

            HStack {
                Image(systemName: "link")
                    .foregroundColor(.secondary)
                TextField("Any links?", text: Binding(
                    get: { resource.link?.absoluteString ?? "" },
                    set: {
                        if let url = URL(string: $0), !($0.isEmpty) {
                            resource.link = url
                        } else if $0.isEmpty {
                            resource.link = nil
                        }
                    }
                ))
                .keyboardType(.URL)
                .autocapitalization(.none)
                if !isValidURL(link: resource.link) {
                    Image(systemName: "x.circle.fill")
                        .foregroundColor(.red)
                } else {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                }
            }
            .padding(.top, 4)

            PhotosPicker(selection: $selectedItemsForThisResource, matching: .images) {
                Text("Select images to add as resource")
                    .foregroundColor(.blue)
                    .underline()
            }
            // *** MAJOR CHANGE HERE ***
            // Call a simple helper method to handle the onChange logic
            .onChange(of: selectedItemsForThisResource) { oldValue, newValue in
                handlePhotosPickerChange(newItems: newValue)
            }
            .buttonStyle(PlainButtonStyle())
            .padding(.top)

            if let resourceImages = imagesPerResource[resource.id], !resourceImages.isEmpty {
                ScrollView(.horizontal) {
                    HStack {
                        ForEach(resourceImages.indices, id: \.self) { index in
                            Image(uiImage: resourceImages[index])
                                .resizable()
                                .scaledToFit()
                                .frame(width: 100, height: 100)
                                .clipped()
                                .cornerRadius(8)
                        }
                    }
                }
            }

            Divider()
                .padding(.top)
        }
    }

    // --- NEW HELPER METHOD ---
    private func handlePhotosPickerChange(newItems: [PhotosPickerItem]) {
        Task {
            // Clear existing images for this resource before loading new ones
            await MainActor.run {
                imagesPerResource[resource.id] = []
            }
            // Call the async image loading function
            await loadSelectedImages(resource.id, selectedItems: newItems)
        }
    }

    private func isValidURL(link: URL?) -> Bool {
        if let link = link {
            return link.scheme != nil && link.host != nil && UIApplication.shared.canOpenURL(link)
        }
        return false
    }

    func loadSelectedImages(_ id: UUID, selectedItems: [PhotosPickerItem]) async {
        guard !selectedItems.isEmpty else {
            await MainActor.run {
                imagesPerResource[id] = []
            }
            return
        }

        var loadedImagesBuffer: [UIImage] = []

        for item in selectedItems {
            do {
                if let data = try await item.loadTransferable(type: Data.self),
                   let uiImage = UIImage(data: data) {
                    loadedImagesBuffer.append(uiImage)
                    
                    let fileName = "photo_resource_\(UUID().uuidString).jpg"
                    let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
                    let fileUrl = documentsURL.appendingPathComponent(fileName)
                    
                    try data.write(to: fileUrl)
                    print("Saved image to \(fileUrl.path)")
                    
                } else {
                    print("Failed to load image data for item.")
                }
            } catch {
                print("Error loading image: \(error)")
            }
        }

        await MainActor.run {
            self.imagesPerResource[id] = loadedImagesBuffer
        }
    }
}

// DetailEditView remains as in the previous solution, calling ResourceEditRow.
// I'm not including it again to save space, but make sure it uses ResourceEditRow.
