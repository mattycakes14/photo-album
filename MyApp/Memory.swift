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
        Memory(location: Coordinate(latitude: 10.0, longitude: 20.0), caption: "test1", media: .photo, date: Date()),
        Memory(location: Coordinate(latitude: 10.0, longitude: 20.0), caption: "test2", media: .photo, date: Date()),
        Memory(location: Coordinate(latitude: 20.0, longitude: 30.0), caption: "test3", media: .video, date: Date()),
    ]
}
