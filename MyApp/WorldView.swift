//
//  WorldView.swift
//  MyApp
//
//  Created by Matt Lau on 12/9/26.
//

import SwiftUI
import MapKit
import Supabase
/// Which memories the map shows.
enum MapMode: Hashable {
    case individual   // only my memories
    case community    // mine plus my friends'
}

struct WorldView: View {
    @Environment(AuthStore.self) private var auth
    /// Every memory RLS lets us see: mine + my friends'
    @State private var memories: [Memory] = []
    @State private var mode: MapMode = .individual
    /// The cluster shown in the full-screen viewer; nil means the viewer is closed.
    @State private var selectedCluster: MemoryCluster?
    /// Whether the profile sheet (friends + sign out) is showing.
    @State private var showProfile = false
    /// Whether the upload sheet (pick photo, location, caption) is showing.
    @State private var showUpload = false

    private func cluster(memories: [Memory], radius: Double = 50_000) -> [MemoryCluster]{
        var clusters: [MemoryCluster] = []
        
        for memory in memories {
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
    
    /// The memories for the current mode; the map and clustering don't care which mode produced them.
    private var visibleMemories: [Memory] {
        switch mode {
        case .individual:
            memories.filter { $0.ownerID == myID }
        case .community:
            memories                       // RLS already limited it to me + friends
        }
    }

    private var myID: UUID? {
        if case .signedIn(let id) = auth.state { return id }
        return nil
    }

    private func loadMemories() async {
        do {
            memories = try await supabase
                .from("memories")
                .select()
                .execute()
                .value
        } catch {
            print("Failed to load memories:", error)
        }
    }
    
    private var clusters: [MemoryCluster] {
        cluster(memories: visibleMemories)
    }
    
    var body: some View {
        ZStack {
            Map {
                ForEach(clusters) { cluster in
                    Annotation("", coordinate: CLLocationCoordinate2D(latitude: cluster.displayCenter.latitude,
                                                                      longitude: cluster.displayCenter.longitude), anchor: .bottom) {
                        PolaroidFan(cluster: cluster)
                            .scaleEffect(0.3, anchor: .bottom)
                            .onTapGesture { selectedCluster = cluster }
                    }
                }
            }
            .overlay(alignment: .top) {
                // Picker and profile button side by side so they don't overlap
                HStack {
                    Picker("View", selection: $mode) {
                        Text("Me").tag(MapMode.individual)
                        Text("Community").tag(MapMode.community)
                    }
                    .pickerStyle(.segmented)

                    Button("Profile", systemImage: "person.crop.circle.fill") {
                        showProfile = true
                    }
                    .labelStyle(.iconOnly)
                    .font(.largeTitle)
                }
                .padding(.horizontal)
            }
            .overlay(alignment: .bottom) {
                Button("Upload", systemImage: "plus") {
                    showUpload = true
                }
                .buttonStyle(.borderedProminent)
                .padding()
            }

            // checks if our state for selectedCluster isn't nil
            if let cluster = selectedCluster {
                Color.black.opacity(0.6)
                    .ignoresSafeArea()
                    .onTapGesture { selectedCluster = nil }
                    .transition(.opacity)
                
                MemoryViewer(cluster: cluster)
                    .overlay(alignment: .topTrailing) {
                        Button("Close", systemImage: "xmark.circle.fill") {
                            selectedCluster = nil
                        }
                        .labelStyle(.iconOnly)
                        .font(.largeTitle)
                        .foregroundStyle(.white)
                        .padding()
                    }
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut, value: selectedCluster?.id)
        // Half-height panel over the map; drag up for full screen
        .sheet(isPresented: $showProfile) {
            ProfileView()
                .presentationDetents([.medium, .large])
        }
        .sheet(isPresented: $showUpload, onDismiss: { Task { await loadMemories() } }) {
            UploadView()
        }
        // A cluster from the old mode shouldn't stay open after switching
        .task { await loadMemories() }
        .onChange(of: mode) {
            selectedCluster = nil
        }
    }
}

#Preview {
    WorldView()
        .environment(AuthStore())
}
