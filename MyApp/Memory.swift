//
//  Memory.swift
//  MyApp
//
//  Created by Matt Lau on 12/5/26.
//

import Foundation

struct Coordinate: Equatable {
    let latitude: Double
    let longitude: Double
}

struct Memory: Identifiable, Equatable {
    enum Media {
        case photo
        case video
    }
    let id = UUID()
    let location: Coordinate
    var caption: String
    let media: Media
    let date: Date
}

extension Memory {
    static let mockData: [Memory] = [
        Memory(location: Coordinate(latitude: 41.38574, longitude: 2.19706), caption: "Pacha club", media: .photo, date: Date()),
        Memory(location: Coordinate(latitude: 41.38552, longitude: 2.19698), caption: "Shoko club", media: .photo, date: Date()),
        Memory(location: Coordinate(latitude: 52.37181, longitude: 4.89606), caption: "Amsterdam Red Light district", media: .video, date: Date()),
    ]
}
