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
                SignInView()
            case .needsProfile:
                CreateProfileView()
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
