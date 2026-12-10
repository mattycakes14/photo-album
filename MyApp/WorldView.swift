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
                    clusters[i].latSum += memory.location.latitude
                    clusters[i].longSum += memory.location.longitude
                    memoryPlaced = true
                    break
                }
            }
            if !memoryPlaced {
                clusters.append(MemoryCluster(center: memory.location, memories: [memory], latSum: memory.location.latitude, longSum: memory.location.longitude))
            }
        }
        return clusters
    }
    
    private var clusters: [MemoryCluster] {
        cluster(memories: Memory.mockData)
    }
    
    var body: some View {
        Map {
            ForEach(clusters) { cluster in
                Annotation("", coordinate: CLLocationCoordinate2D(latitude: cluster.displayCenter.latitude,
                                                                  longitude: cluster.displayCenter.longitude), anchor: .bottom) {
                    PolaroidFan(cluster: cluster).scaleEffect(0.3, anchor: .bottom)
                }
            }
        }
    }
}

#Preview {
    WorldView()
}
