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
    var id = UUID()   // var so decoded rows can set the database id
    /// The user who uploaded this memory.
    let ownerID: UUID
    let location: Coordinate
    var caption: String
    let media: Media
    let date: Date
    /// Where the image lives in the Storage bucket (nil for mock data)
    var storagePath: String? = nil
}

/// Stand-in users until there is real sign-in.
enum MockUsers {
    static let me = UUID()
    static let alex = UUID()
    static let sam = UUID()
    static let myFriends = [alex, sam]
}

extension Memory {
    static let mockData: [Memory] = [
        // Mine
        Memory(ownerID: MockUsers.me, location: Coordinate(latitude: 41.38574, longitude: 2.19706), caption: "Pacha club", media: .photo, date: Date()),
        Memory(ownerID: MockUsers.me, location: Coordinate(latitude: 41.38552, longitude: 2.19698), caption: "Shoko club", media: .photo, date: Date()),
        Memory(ownerID: MockUsers.me, location: Coordinate(latitude: 52.37181, longitude: 4.89606), caption: "Amsterdam Red Light district", media: .video, date: Date()),
        // Friends'
        Memory(ownerID: MockUsers.alex, location: Coordinate(latitude: 41.40363, longitude: 2.17436), caption: "Sagrada Familia", media: .photo, date: Date()),
        Memory(ownerID: MockUsers.alex, location: Coordinate(latitude: 48.85837, longitude: 2.29448), caption: "Eiffel Tower", media: .photo, date: Date()),
        Memory(ownerID: MockUsers.sam, location: Coordinate(latitude: 35.65952, longitude: 139.70055), caption: "Shibuya crossing", media: .video, date: Date()),
    ]
}

// Turns a row from the memories table into a Memory
extension Memory: Decodable {
    enum CodingKeys: String, CodingKey {
        case id, latitude, longitude, caption
        case ownerID = "owner_id"
        case mediaType = "media_type"
        case storagePath = "storage_path"
        case takenAt = "taken_at"
    }

    init(from decoder: Decoder) throws {
        let row = try decoder.container(keyedBy: CodingKeys.self)
        id = try row.decode(UUID.self, forKey: .id)
        ownerID = try row.decode(UUID.self, forKey: .ownerID)
        // The table has two separate columns; we combine them into our Coordinate
        location = Coordinate(latitude: try row.decode(Double.self, forKey: .latitude),
                              longitude: try row.decode(Double.self, forKey: .longitude))
        caption = try row.decode(String.self, forKey: .caption)
        media = try row.decode(String.self, forKey: .mediaType) == "video" ? .video : .photo
        date = try row.decode(Date.self, forKey: .takenAt)
        storagePath = try row.decode(String.self, forKey: .storagePath)
    }
}
