//
//  WorldView.swift
//  MyApp
//
//  Created by Matt Lau on 12/9/26.
//

import SwiftUI
import MapKit
struct WorldView: View {
    
    private func cluster(memories: [Memory], radius: Double = 50_000) -> [MemoryCluster]{
        var clusters: [MemoryCluster] = []
        
        for memory in memories{
            let memoryLocation = CLLocation(latitude: memory.location.latitude, longitude: memory.location.longitude)
            var memoryPlaced: Bool = false
            
            for (i, memoryCluster) in clusters.enumerated() {
                let memoryClusterLocation = CLLocation(latitude: memoryCluster.center.latitude, longitude: memoryCluster.center.longitude)
                
                if memoryLocation.distance(from: memoryClusterLocation) <= radius {
                    clusters[i].memories.append(memory)
                    memoryPlaced = true
                    break
                }
            }
            if !memoryPlaced {
                clusters.append(MemoryCluster(center: memory.location, memories: [memory]))
            }
        }
        return clusters
    }
    var body: some View {
        Map{
            ForEach(Memory.mockData) {
                mem in Marker(mem.caption, coordinate: CLLocationCoordinate2D(latitude: mem.location.latitude, longitude: mem.location.longitude))
            }
        }
    }
}

#Preview {
    WorldView()
}
