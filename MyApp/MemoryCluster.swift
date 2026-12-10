//
//  MemoryCluster.swift
//  MyApp
//
//  Created by Matt Lau on 12/10/26.
//

// A MemoryCluster groups memories taken near the same place (roughly a city)
// so the world map can show one Polaroid fan per place instead of one pin per memory.
//
// Membership rule:
//   A memory belongs to a cluster if it is within 50 km of the cluster's `center`.
//   `center` is the location of the cluster's first memory (its "leader") and never moves,
//   so every member is guaranteed to be within 50 km of it.
//   Distance is great-circle distance (CLLocation.distance(from:))
//
// Algorithm: single-pass leader clustering
//   1. Sort memories by date so results are consistent.
//   2. For each memory, join the first cluster whose center is within 50 km.
//   3. If none is close enough, start a new cluster with this memory as the leader.
//   4. Pin placement uses the average of the members' coordinates (display center),
//      while membership checks keep using the fixed leader center to avoid drift.

import Foundation
import CoreLocation

struct MemoryCluster: Identifiable {
    let id = UUID()
    let center: Coordinate
    var memories: [Memory]
    
    var latSum: Double
    var longSum: Double
    
    var displayCenter: Coordinate {
        let n = Double(memories.count)
        return Coordinate(latitude: latSum / n, longitude: longSum / n)
    }
}
