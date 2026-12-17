import SwiftUI
import Playgrounds

struct ContentView: View {
    var body: some View {
        Text("This is Matt Lau!")
            .padding()
    }
}

#Preview {
    ContentView()
}

#Playground {
    var test1 = Memory(
        ownerID: MockUsers.me,
        location: Coordinate(latitude: 10.0, longitude: 20.0),
        caption: "Test",
        media: .photo,
        date: Date()
    )
    var test2 = Memory(
        ownerID: MockUsers.me,
        location: Coordinate(latitude: 10.0, longitude: 20.0),
        caption: "Test",
        media: .photo,
        date: Date()
    )
    
    print(test1 == test2)
}
