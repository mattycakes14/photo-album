import SwiftUI

// Step 1: enter email -> get a code. Step 2: enter the code -> signed in.
struct SignInView: View {
    @Environment(AuthStore.self) private var auth

    @State private var email = ""
    @State private var code = ""
    @State private var codeSent = false
    @State private var errorMessage: String?

    var body: some View {
        VStack(spacing: 16) {
            Text("PhotoAlbum")
                .font(.largeTitle.bold())

            if !codeSent {
                TextField("Email", text: $email)
                    .autocorrectionDisabled()
                    .textFieldStyle(.roundedBorder)

                Button("Send code") {
                    Task {
                        do {
                            try await auth.sendCode(to: email)
                            codeSent = true
                            errorMessage = nil
                        } catch {
                            errorMessage = error.localizedDescription
                        }
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(email.isEmpty)
            } else {
                Text("Enter the code sent to \(email)")

                TextField("Code", text: $code)
                    .textFieldStyle(.roundedBorder)

                Button("Verify") {
                    Task {
                        do {
                            try await auth.verify(email: email, code: code)
                        } catch {#imageLiteral(resourceName: "Screenshot 2026-12-16 at 8.03.10 PM.png")
                            errorMessage = error.localizedDescription
                        }
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(code.isEmpty)

                Button("Use a different email") {
                    codeSent = false
                    code = ""
                }
            }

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
    SignInView()
        .environment(AuthStore())
}
