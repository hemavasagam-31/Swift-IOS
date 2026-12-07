import Foundation
import Combine
import FirebaseAuth

@MainActor
final class AuthenticationViewModel: ObservableObject {

    @Published private(set) var authenticated = false
    @Published var error = ""
    @Published var busy = false
    @Published private(set) var configured = false
    @Published private(set) var userID: String?

    private let firebase = FirebaseAuthService()
    private let biometric = BiometricAuthService()

    init() {}

    func restoreSession() async {

        let auth = Auth.auth()

        let restoredUID: String? =
            await withCheckedContinuation { continuation in

                var handle: AuthStateDidChangeListenerHandle?

                handle = auth.addStateDidChangeListener {
                    auth, user in

                    if let handle {
                        auth.removeStateDidChangeListener(handle)
                    }

                    continuation.resume(
                        returning: user?.uid
                    )
                }
            }

        userID = restoredUID
        configured = restoredUID != nil
        authenticated = false
    }

    var canUseBiometrics: Bool {

        configured &&
        userID != nil &&
        (
            UserDefaults.standard.object(
                forKey: "biometricsEnabled"
            ) as? Bool ?? true
        ) &&
        biometric.available()
    }

    func login(
        email: String,
        password: String
    ) async -> Bool {

        guard !busy else { return false }

        error = ""

        let address = email.trimmingCharacters(
            in: .whitespacesAndNewlines
        ).lowercased()

        guard address.contains("@"),
              !password.isEmpty else {

            error = "Enter a valid email and password."

            return false
        }

        busy = true

        defer { busy = false }

        do {

            let uid = try await firebase.login(
                email: address,
                password: password
            )

            userID = uid
            configured = true
            authenticated = true

            return true

        } catch {

            self.error = error.localizedDescription

            return false
        }
    }

    func register(
        email: String,
        password: String
    ) async -> Bool {

        guard !busy else { return false }

        error = ""

        let address = email.trimmingCharacters(
            in: .whitespacesAndNewlines
        ).lowercased()

        guard address.contains("@"),
              password.count >= 8 else {

            error = "Enter a valid email and at least 8 password characters."

            return false
        }

        busy = true

        defer { busy = false }

        do {

            let uid = try await firebase.register(
                email: address,
                password: password
            )

            userID = uid
            configured = true
            authenticated = true

            return true

        } catch {

            self.error = error.localizedDescription

            return false
        }
    }

    func unlock() async -> Bool {

        guard canUseBiometrics,
              !busy,
              let uid = userID,
              firebase.currentUserID() == uid else {

            return false
        }

        busy = true
        error = ""

        defer { busy = false }

        do {

            let success = try await biometric.authenticate()

            guard firebase.currentUserID() == uid else {

                authenticated = false

                error = "Session changed. Please log in again."

                return false
            }

            authenticated = success

            return success

        } catch {

            authenticated = false

            self.error = "Biometric authentication failed. Use manual login."

            return false
        }
    }

    func logout() {

        authenticated = false
        error = ""

        do {

            try firebase.logout()

            configured = false
            userID = nil

        } catch {

            self.error = error.localizedDescription
        }
    }
}