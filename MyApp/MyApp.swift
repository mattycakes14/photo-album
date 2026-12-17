import SwiftUI

@main struct MyApp: App {
    // One AuthStore for the whole app; @State keeps it alive
    @State private var auth = AuthStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(auth)
        }
    }
}
