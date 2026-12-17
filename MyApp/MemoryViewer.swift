//
//  MemoryViewer.swift
//  MyApp
//
//  Created by Matt Lau on 12/16/26.
//

import SwiftUI

/// Full-screen, swipeable view of every memory in a cluster.
struct MemoryViewer: View {
    let cluster: MemoryCluster

    var body: some View {
        TabView {
            ForEach(cluster.memories) { memory in
                PolaroidCard(memory: memory, geocodedLocation: "", isFullScreen: true)
            }
        }
        .tabViewStyle(.page)
        .indexViewStyle(.page(backgroundDisplayMode: .always))
    }
}

#Preview {
    ZStack {
        Color.black.opacity(0.6).ignoresSafeArea()
        MemoryViewer(cluster: MemoryCluster(center: Memory.mockData[0].location, memories: Array(Memory.mockData.prefix(3)), latSum: 135.14307, longSum: 7.2901))
    }
}
