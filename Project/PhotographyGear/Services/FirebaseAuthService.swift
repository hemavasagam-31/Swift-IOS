import Foundation
import FirebaseAuth

@MainActor
final class FirebaseAuthService {

    func login(
        email: String,
        password: String
    ) async throws -> String {

        let result = try await Auth.auth().signIn(
            withEmail: email,
            password: password
        )

        return result.user.uid
    }

    func register(
        email: String,
        password: String
    ) async throws -> String {

        let result = try await Auth.auth().createUser(
            withEmail: email,
            password: password
        )

        return result.user.uid
    }

    func logout() throws {

        try Auth.auth().signOut()
    }

    func currentUserID() -> String? {

        return Auth.auth().currentUser?.uid
    }

    func resetPassword(email: String) async throws {

        try await Auth.auth().sendPasswordReset(
            withEmail: email
        )
    }
}