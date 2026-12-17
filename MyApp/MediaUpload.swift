import Foundation
import CoreLocation
import ImageIO
import UniformTypeIdentifiers
import Supabase

/// What we could pull out of the photo's hidden EXIF data (either may be missing)
struct PhotoMetadata {
    var coordinate: CLLocationCoordinate2D?
    var takenAt: Date?
}

enum MediaUpload {
    /// Reads GPS + "date taken" from the raw photo bytes
    static func readMetadata(from data: Data) -> PhotoMetadata {
        var result = PhotoMetadata()
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let props = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any]
        else { return result }

        // GPS is stored as positive numbers + a direction letter (N/S, E/W)
        if let gps = props[kCGImagePropertyGPSDictionary] as? [CFString: Any],
           var lat = gps[kCGImagePropertyGPSLatitude] as? Double,
           var lon = gps[kCGImagePropertyGPSLongitude] as? Double {
            if gps[kCGImagePropertyGPSLatitudeRef] as? String == "S" { lat = -lat }
            if gps[kCGImagePropertyGPSLongitudeRef] as? String == "W" { lon = -lon }
            result.coordinate = CLLocationCoordinate2D(latitude: lat, longitude: lon)
        }

        // Date is stored as text like "2025:07:14 22:31:05"
        if let exif = props[kCGImagePropertyExifDictionary] as? [CFString: Any],
           let text = exif[kCGImagePropertyExifDateTimeOriginal] as? String {
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.dateFormat = "yyyy:MM:dd HH:mm:ss"
            result.takenAt = formatter.date(from: text)
        }
        return result
    }

    /// Shrinks the photo so its longest side is at most maxPixels
    static func resized(from data: Data, maxPixels: Int = 1600) -> CGImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,   // keeps it rotated correctly
            kCGImageSourceThumbnailMaxPixelSize: maxPixels
        ]
        return CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
    }

    /// Turns an image into compressed JPEG bytes for uploading
    static func jpegData(from image: CGImage, quality: Double = 0.8) -> Data? {
        let output = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(output, UTType.jpeg.identifier as CFString, 1, nil)
        else { return nil }
        CGImageDestinationAddImage(destination, image, [kCGImageDestinationLossyCompressionQuality: quality] as CFDictionary)
        guard CGImageDestinationFinalize(destination) else { return nil }
        return output as Data
    }

    /// The row we insert; CodingKeys map Swift names to the table's snake_case columns
    private struct NewMemory: Encodable {
        let id: UUID
        let ownerID: UUID
        let latitude: Double
        let longitude: Double
        let caption: String
        let mediaType: String
        let storagePath: String
        let takenAt: Date

        enum CodingKeys: String, CodingKey {
            case id, latitude, longitude, caption
            case ownerID = "owner_id"
            case mediaType = "media_type"
            case storagePath = "storage_path"
            case takenAt = "taken_at"
        }
    }

    /// 1. upload the file to Storage, 2. insert the row pointing at it
    static func upload(jpeg: Data, coordinate: CLLocationCoordinate2D, takenAt: Date, caption: String) async throws {
        let ownerID = try await supabase.auth.session.user.id
        let memoryID = UUID()
        // lowercased() matters: the storage policy compares against Postgres's lowercase uuid text
        let path = "\(ownerID.uuidString.lowercased())/\(memoryID.uuidString.lowercased()).jpg"

        try await supabase.storage
            .from("memories")
            .upload(path, data: jpeg, options: FileOptions(contentType: "image/jpeg"))

        try await supabase
            .from("memories")
            .insert(NewMemory(id: memoryID, ownerID: ownerID,
                              latitude: coordinate.latitude, longitude: coordinate.longitude,
                              caption: caption, mediaType: "photo",
                              storagePath: path, takenAt: takenAt))
            .execute()
    }
}
