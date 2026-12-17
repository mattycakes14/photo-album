import SwiftUI

// Picks which screen to show based on where the user is in the sign-in flow
struct RootView: View {
    @Environment(AuthStore.self) private var auth

    var body: some View {
        Group {
            switch auth.state {
            case .loading:
                ProgressView()
            case .signedOut:
                Text("Sign in screen goes here")       // replace with SignInView()
            case .needsProfile:
                Text("Pick a username screen goes here") // replace with CreateProfileView()
            case .signedIn:
                WorldView()
            }
        }
        // Starts listening for auth events once, for as long as RootView is on screen
        .task { await auth.start() }
    }
}

#Preview {
    RootView()
        .environment(AuthStore())
}
