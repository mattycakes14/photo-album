//
//  PolaroidCard.swift
//  MyApp
//
//  Created by Matt Lau on 12/6/26.
//

import SwiftUI
import AVKit
import Supabase

struct PolaroidCard: View {
    let memory: Memory
    let geocodedLocation: String
    /// true in the full-screen viewer (videos play); false on the map fans (thumbnail only)
    var isFullScreen = false

    /// Temporary link to the private file; nil until fetched (or for mock data)
    @State private var mediaURL: URL?
    /// Kept in @State so re-renders don't create a new player and restart the video
    @State private var player: AVPlayer?
    /// First frame of a video, shown on the map fans
    @State private var thumbnail: Image?

    var body: some View {

        VStack() {
            Text("Location: \(geocodedLocation)")
            media
                .frame(width: 250, height: 250)
                .clipped()   // scaledToFill overflows the frame; this trims it
            Text(memory.caption)
            Text(memory.date, format: .dateTime.month().day().year())
        }.padding().background(.white).compositingGroup().shadow(radius:4)
        // Runs when the card appears (and again if the path changes)
        .task(id: memory.storagePath) { await loadMedia() }
        // Stop playback when swiping to another card or closing the viewer
        .onDisappear { player?.pause() }
    }

    /// The square in the middle of the Polaroid: photo, video player, or video thumbnail
    @ViewBuilder
    private var media: some View {
        switch memory.media {
        case .photo:
            // Downloads + shows the image; grey box while loading or if it fails
            AsyncImage(url: mediaURL) { phase in
                if let image = phase.image {
                    image
                        .resizable()
                        .scaledToFill()
                } else {
                    Rectangle().fill(.gray)
                }
            }
        case .video:
            if isFullScreen, let player {
                VideoPlayer(player: player)
            } else {
                // Thumbnail (or grey while loading) with a play icon on top
                ZStack {
                    if let thumbnail {
                        thumbnail
                            .resizable()
                            .scaledToFill()
                    } else {
                        Rectangle().fill(.gray)
                    }
                    Image(systemName: "play.circle.fill")
                        .font(.system(size: 50))
                        .foregroundStyle(.white)
                }
            }
        }
    }

    /// storagePath -> signed URL (Supabase checks we're allowed to see the file),
    /// then sets up a player or thumbnail for videos
    private func loadMedia() async {
        guard let path = memory.storagePath else { return }   // mock data has no file
        guard let url = try? await supabase.storage
            .from("memories")
            .createSignedURL(path: path, expiresIn: 3600) else { return }
        mediaURL = url

        guard memory.media == .video else { return }
        if isFullScreen {
            // Streams the video as it plays
            player = AVPlayer(url: url)
        } else {
            // Grabs just the first frame, without downloading the whole video
            let generator = AVAssetImageGenerator(asset: AVURLAsset(url: url))
            generator.appliesPreferredTrackTransform = true   // keeps portrait videos upright
            generator.maximumSize = CGSize(width: 500, height: 500)
            if let frame = try? await generator.image(at: .zero).image {
                thumbnail = Image(decorative: frame, scale: 1)
            }
        }
    }
}

#Preview {
    PolaroidCard(memory: Memory.mockData[0], geocodedLocation: "Tokyo, Japan")
}
