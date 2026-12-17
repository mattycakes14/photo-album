//
//  PolaroidCard.swift
//  MyApp
//
//  Created by Matt Lau on 12/6/26.
//

import SwiftUI
import Supabase

struct PolaroidCard: View {
    let memory: Memory
    let geocodedLocation: String
    /// Temporary link to the private image; nil until fetched (or for mock data)
    @State private var imageURL: URL?

    var body: some View {

        VStack() {
            Text("Location: \(geocodedLocation)")
            // Downloads + shows the image; grey box while loading or if it fails
            AsyncImage(url: imageURL) { phase in
                if let image = phase.image {
                    image
                        .resizable()
                        .scaledToFill()
                } else {
                    Rectangle().fill(.gray)
                }
            }
            .frame(width: 250, height: 250)
            .clipped()   // scaledToFill overflows the frame; this trims it
            Text(memory.caption)
            Text(memory.date, format: .dateTime.month().day().year())
        }.padding().background(.white).compositingGroup().shadow(radius:4)
        // Runs when the card appears (and again if the path changes)
        .task(id: memory.storagePath) { await loadImageURL() }
    }

    /// storagePath -> signed URL (Supabase checks we're allowed to see the file)
    private func loadImageURL() async {
        guard let path = memory.storagePath else { return }   // mock data has no file
        imageURL = try? await supabase.storage
            .from("memories")
            .createSignedURL(path: path, expiresIn: 3600)
    }
}

#Preview {
    PolaroidCard(memory: Memory.mockData[0], geocodedLocation: "Tokyo, Japan")
}
