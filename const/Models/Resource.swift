//
//  Resource.swift
//  const
//
//  Created by Rushabh Gothi on 30/07/25.
//

import Foundation
import SwiftData

@Model
class Resource: Identifiable {
    var id: UUID
    var resourceType: ResourceType?
    var imageFileUrls: [URL]
    var videoFileUrls: [URL]
    var link: URL?
    var title: String?
    var body: String?
    
    
    init(id: UUID = UUID(), resourceType: ResourceType? = nil, imageFileUrls: [URL] = [], videoFileUrls: [URL] = [], link: URL? = nil, title: String? = nil, body: String? = nil) {
        self.id = id
        self.resourceType = resourceType
        self.imageFileUrls = imageFileUrls
        self.videoFileUrls = videoFileUrls
        self.link = link
        self.title = title
        self.body = body
    }
}

enum ResourceType: String, Codable {
    case image
    case video
    case audio
    case document
    case url
}

extension Resource {
    static var emptyResource: Resource {
        Resource(title: "My resource")
    }
}
