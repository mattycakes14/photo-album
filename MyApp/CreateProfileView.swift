import SwiftUI

// Shown once, right after first sign-in, to pick a username
struct CreateProfileView: View {
    @Environment(AuthStore.self) private var auth

    @State private var username = ""
    @State private var errorMessage: String?

    var body: some View {
        VStack(spacing: 16) {
            Text("Pick a username")
                .font(.title.bold())

            TextField("Username", text: $username)
                .autocorrectionDisabled()
                .textFieldStyle(.roundedBorder)

            Button("Continue") {
                Task {
                    do {
                        try await auth.createProfile(username: username)
                    } catch {
                        // e.g. username already taken, or not 3–30 characters
                        errorMessage = error.localizedDescription
                    }
                }
            }
            .buttonStyle(.borderedProminent)
            .disabled(username.count < 3)

            if let errorMessage {
                Text(errorMessage)
                    .foregroundStyle(.red)
                    .font(.footnote)
            }
        }
        .padding()
    }
}

#Preview {
    CreateProfileView()
        .environment(AuthStore())
}
