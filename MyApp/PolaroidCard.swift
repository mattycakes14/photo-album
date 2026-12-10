//
//  PolaroidCard.swift
//  MyApp
//
//  Created by Matt Lau on 12/6/26.
//

import SwiftUI

struct PolaroidCard: View {
    let memory: Memory
    let geocodedLocation: String
    
    var body: some View {
        
        VStack() {
            Text("Location: \(geocodedLocation)")
            ZStack(){
                Rectangle().fill(.gray).frame(width: 250, height: 250)
                switch memory.media {
                    case .photo:
                        Text("Photo")
                    case .video:
                        Text("Video")
                }
            }
            Text(memory.caption)
            Text(memory.date, format: .dateTime.month().day().year())
        }.padding().background(.white).compositingGroup().shadow(radius:4)
    }
}

#Preview {
    PolaroidCard(memory: Memory.mockData[0], geocodedLocation: "Tokyo, Japan")
}
