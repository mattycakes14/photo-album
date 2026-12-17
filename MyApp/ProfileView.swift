import SwiftUI

// Slides up over the map from the profile button: friends list + sign out
struct ProfileView: View {
    @Environment(AuthStore.self) private var auth

    var body: some View {
        NavigationStack {
            List {
                Section("Friends") {
                    Text("No friends yet")   // real list comes later
                }
                Section {
                    Button("Sign Out", role: .destructive) {
                        Task { try? await auth.signOut() }
                    }
                }
            }
            .navigationTitle("Profile")
        }
    }
}

#Preview {
    ProfileView()
        .environment(AuthStore())
}
