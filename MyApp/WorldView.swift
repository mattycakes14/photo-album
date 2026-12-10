//
//  WorldView.swift
//  MyApp
//
//  Created by Matt Lau on 12/9/26.
//

import SwiftUI
import MapKit
struct WorldView: View {
    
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
