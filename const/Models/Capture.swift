//
//  Capture.swift
//  const
//
//  Created by Rushabh Gothi on 26/07/25.
//

import Foundation
import SwiftData

@Model
class Capture: Identifiable {
    var id: UUID
    var time: Date
    var imageUrl: URL
    
    init(time: Date, imageUrl: URL) {
        self.id = UUID()
        self.time = time
        self.imageUrl = imageUrl
    }
    
    static let sampleData: [Capture] = [
        Capture(time: Date(), imageUrl: URL(string: "https://via.placeholder.com/150")!),
        Capture(time: Date(), imageUrl: URL(string: "https://via.placeholder.com/150")!),
        Capture(time: Date(), imageUrl: URL(string: "https://via.placeholder.com/150")!),
        Capture(time: Date(), imageUrl: URL(string: "https://via.placeholder.com/150")!),
        Capture(time: Date(), imageUrl: URL(string: "https://via.placeholder.com/150")!),
    ]
}
