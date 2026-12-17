import Foundation
import Supabase

enum AuthState {
    case loading
    case signedOut
    case needsProfile(UUID)   // signed in, but no username yet
    case signedIn(UUID)
}

@Observable
final class AuthStore {
    var state: AuthState = .loading

    // Runs for the whole app lifetime, reacting to sign in / sign out / refresh
    func start() async {
        for await (_, session) in supabase.auth.authStateChanges {
            guard let session else {
                state = .signedOut
                continue
            }
            // Stored session is stale: the SDK is refreshing it, so a new event will arrive
            if session.isExpired { continue }
            await resolveProfile(for: session.user.id)
        }
    }

    // Signed in: check whether this user has a profile row yet
    private func resolveProfile(for userID: UUID) async {
        struct Row: Decodable { let id: UUID }
        do {
            let rows: [Row] = try await supabase
                .from("profiles")
                .select("id")
                .eq("id", value: userID)
                .execute()
                .value
            state = rows.isEmpty ? .needsProfile(userID) : .signedIn(userID)
        } catch {
            state = .needsProfile(userID)
        }
    }

    func sendCode(to email: String) async throws {
        try await supabase.auth.signInWithOTP(email: email)
    }

    func verify(email: String, code: String) async throws {
        try await supabase.auth.verifyOTP(email: email, token: code, type: .email)
        // No state change needed here: authStateChanges fires .signedIn
    }

    func createProfile(username: String) async throws {
        guard case .needsProfile(let userID) = state else { return }
        struct NewProfile: Encodable { let id: UUID; let username: String }
        try await supabase
            .from("profiles")
            .insert(NewProfile(id: userID, username: username))
            .execute()
        state = .signedIn(userID)
    }

    func signOut() async throws {
        try await supabase.auth.signOut()
    }
}
