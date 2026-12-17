//
//  PolaroidFan.swift
//  MyApp
//
//  Created by Matt Lau on 12/10/26.
//

import SwiftUI

struct PolaroidFan: View {
    let cluster: MemoryCluster
    
    private var display: [Memory] {
        Array(cluster.memories.prefix(3))
    }
    
    private func angle(for index: Int) -> Double {
        let spread = 10.0
        let middle = Double(display.count - 1) / 2
        return (Double(index) - middle) * spread
    }
    
    var body: some View {
        ZStack(){
            ForEach(Array(display.enumerated()), id: \.element.id) {
                index, memory in PolaroidCard(memory: memory, geocodedLocation: "test").rotationEffect(.degrees(angle(for: index)), anchor: .bottom)
            }
        }
    }
}

#Preview {
    PolaroidFan(cluster: MemoryCluster(center: Memory.mockData[0].location, memories: Array(Memory.mockData.prefix(3)), latSum: 135.14307, longSum: 7.2901))
}
