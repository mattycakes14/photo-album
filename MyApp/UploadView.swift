import SwiftUI
import PhotosUI
import MapKit

struct UploadView: View {
    @Environment(\.dismiss) private var dismiss

    // The photo
    @State private var pickerItem: PhotosPickerItem?
    @State private var preview: Image?
    @State private var jpeg: Data?

    // Metadata (filled from the photo, or by the user if missing)
    @State private var coordinate: CLLocationCoordinate2D?
    @State private var locationFound = false
    @State private var takenAt = Date.now
    @State private var dateFound = false
    @State private var caption = ""

    // Place search (only used when the photo has no location)
    @State private var placeQuery = ""
    @State private var placeResults: [MKMapItem] = []
    @State private var placeName: String?

    @State private var isPosting = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            Form {
                // Dashed box = the photo picker; shows the photo once chosen
                Section {
                    PhotosPicker(selection: $pickerItem, matching: .images) {
                        if let preview {
                            preview
                                .resizable()
                                .scaledToFit()
                                .frame(maxHeight: 250)
                        } else {
                            RoundedRectangle(cornerRadius: 12)
                                .strokeBorder(style: StrokeStyle(lineWidth: 2, dash: [8]))
                                .frame(height: 200)
                                .overlay { Label("Choose a photo", systemImage: "plus") }
                        }
                    }
                }

                // Only if the photo had no GPS
                if jpeg != nil && !locationFound {
                    Section("Location") {
                        if let placeName {
                            Label(placeName, systemImage: "mappin")
                        }
                        TextField("Search a place", text: $placeQuery)
                            .onSubmit { Task { await searchPlaces() } }
                        ForEach(placeResults, id: \.self) { item in
                            Button(item.name ?? "Unknown") {
                                coordinate = item.location.coordinate
                                placeName = item.name
                                placeResults = []
                            }
                        }
                    }
                }

                // Only if the photo had no date
                if jpeg != nil && !dateFound {
                    Section("Date") {
                        DatePicker("Taken", selection: $takenAt, displayedComponents: .date)
                    }
                }

                if jpeg != nil {
                    Section("Caption") {
                        TextField("Write a caption", text: $caption)
                    }
                }

                if let errorMessage {
                    Text(errorMessage).foregroundStyle(.red)
                }
            }
            .navigationTitle("New Memory")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Post") { Task { await post() } }
                        .disabled(jpeg == nil || coordinate == nil || isPosting)
                }
            }
            // Re-runs every time a new photo is picked
            .task(id: pickerItem) { await loadPhoto() }
        }
    }

    private func loadPhoto() async {
        guard let pickerItem,
              let data = try? await pickerItem.loadTransferable(type: Data.self) else { return }

        let metadata = MediaUpload.readMetadata(from: data)
        coordinate = metadata.coordinate
        locationFound = metadata.coordinate != nil
        takenAt = metadata.takenAt ?? .now
        dateFound = metadata.takenAt != nil

        if let image = MediaUpload.resized(from: data) {
            preview = Image(decorative: image, scale: 1)
            jpeg = MediaUpload.jpegData(from: image)
        }
    }

    // Forward geocoding: "Sagrada Familia" -> list of places with coordinates
    private func searchPlaces() async {
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = placeQuery
        let response = try? await MKLocalSearch(request: request).start()
        placeResults = response?.mapItems ?? []
    }

    private func post() async {
        guard let jpeg, let coordinate else { return }
        isPosting = true
        defer { isPosting = false }
        do {
            try await MediaUpload.upload(jpeg: jpeg, coordinate: coordinate, takenAt: takenAt, caption: caption)
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

#Preview {
    UploadView()
}
